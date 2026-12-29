use crate::owned::{OwnedDiagnostic, OwnedDiagnosticMessage};
use annotate_snippets::{AnnotationKind, Element, Group, Snippet};
use fpp_core::{DiagnosticDataChainKind, DiagnosticDataSnippet, DiagnosticMessageKind, Level};

fn diagnostic_level<'a>(level: Level) -> annotate_snippets::Level<'a> {
    match level {
        Level::Error => annotate_snippets::Level::ERROR,
        Level::Warning => annotate_snippets::Level::WARNING,
        Level::Note => annotate_snippets::Level::NOTE,
        Level::Help => annotate_snippets::Level::HELP,
        _ => annotate_snippets::Level::INFO,
    }
}

/// The longest source line shown in full, in bytes. Of a longer line, this
/// much is shown around what the diagnostic points at.
pub const MAX_LINE: usize = 240;

/// The most lines of a span that are laid out. Of a span over more lines,
/// its part in the first line is shown: the diagnostics of n nested
/// definitions are otherwise laid out in n^2 lines, of which the renderer
/// shows a few each.
pub const MAX_LINES: usize = 64;

/// How much of a cut line is shown before what the diagnostic points at
const LEAD: usize = 60;

/// What stands for the part of a line that is cut
const CUT: &str = "...";

/// The greatest character boundary of `text` that is at most `at`
fn boundary(text: &str, at: usize) -> usize {
    let mut at = at.min(text.len());
    while !text.is_char_boundary(at) {
        at -= 1;
    }
    at
}

/// The window around the start of `span` of the first line of `source`,
/// which is the line the span starts on, and `span` in the result. The cost
/// is that of the window, whatever the length of the excerpt: there may be
/// as many diagnostics as the excerpt has characters.
fn first_line(
    source: &str,
    span: std::ops::Range<usize>,
) -> (String, std::ops::Range<usize>, bool) {
    let at = boundary(source, span.start);
    let first = match at <= LEAD {
        true => 0,
        false => boundary(source, at - LEAD),
    };
    let limit = boundary(
        source,
        first.max(at).saturating_add(MAX_LINE - (at - first)),
    );
    let last = match source[at..limit].find('\n') {
        Some(end) => at + end,
        None => limit,
    };
    let mut shown = String::new();
    if first > 0 {
        shown.push_str(CUT);
    }
    let start = shown.len() + at - first;
    let end = shown.len() + span.end.clamp(at, last) - first;
    shown.push_str(&source[first..last]);
    if last < source.len() && !source[last..].starts_with('\n') {
        shown.push_str(CUT);
    }
    (shown, start..end, first > 0)
}

/// The lines of `source` with each one longer than [`MAX_LINE`] cut to a
/// window around `span`, and `span` in the result.
///
/// The tools that render a diagnostic this way print one per error, and a
/// line may hold as many errors as it has characters: the lines in full
/// are quadratic in the length of the line, to write and to lay out.
fn windowed(source: &str, span: std::ops::Range<usize>) -> (String, std::ops::Range<usize>, bool) {
    if source.len() > MAX_LINES * MAX_LINE {
        return first_line(source, span);
    }
    let (source, span) = match source.match_indices('\n').nth(MAX_LINES) {
        // The excerpt is the lines of the span
        Some(_) => return first_line(source, span),
        None => (source, span),
    };
    if source.split('\n').all(|line| line.len() <= MAX_LINE) {
        return (source.to_string(), span, false);
    }
    let mut cut = false;
    let mut shown = String::new();
    let (mut start, mut end) = (None, None);
    let mut line_start = 0;
    for line in source.split_inclusive('\n') {
        let text = line.strip_suffix('\n').unwrap_or(line);
        let line_end = line_start + text.len();
        // The part of the span in this line, from the start of the line
        let from = span.start.clamp(line_start, line_end) - line_start;
        let to = span.end.clamp(line_start, line_end) - line_start;
        let touched = span.start <= line_end && span.end >= line_start;
        let window = match text.len() <= MAX_LINE {
            true => 0..text.len(),
            false => {
                let first = match touched {
                    true => boundary(text, from.saturating_sub(LEAD)),
                    false => 0,
                };
                first..boundary(text, first + MAX_LINE)
            }
        };
        if window.start > 0 {
            shown.push_str(CUT);
        }
        let shown_start = shown.len();
        shown.push_str(&text[window.clone()]);
        let place = |at: usize| shown_start + at.clamp(window.start, window.end) - window.start;
        if (line_start..=line_end).contains(&span.start) {
            cut |= start.is_none() && window.start > 0;
            start = Some(place(from));
        }
        if (line_start..=line_end).contains(&span.end) {
            end = Some(place(to));
        }
        if window.end < text.len() {
            shown.push_str(CUT);
        }
        shown.push_str(&line[text.len()..]);
        line_start += line.len();
    }
    let start = start.unwrap_or(shown.len());
    let end = end.unwrap_or(shown.len()).max(start);
    (shown, start..end, cut)
}

/// The annotated source excerpt for one span of a diagnostic, followed by a note
/// per `include` that spliced its source in and per template expansion that
/// copied it here.
fn snippet_elements<'a>(
    message: String,
    kind: AnnotationKind,
    snippet: &DiagnosticDataSnippet,
    places: &mut Places,
) -> Vec<Element<'a>> {
    let (source, span, cut) = windowed(
        &snippet.file_content,
        (snippet.start as usize)..(snippet.end as usize),
    );
    // The renderer states the column in what is shown, which for a line
    // that is cut before the span is not the column in the file
    if cut {
        let line = snippet.line_offset + 1;
        let shown = source[..span.start].chars().count() + 1;
        let column = snippet.file_content.chars_before(snippet.start as usize) + 1;
        places.push((
            format!("{}:{line}:{shown}", snippet.uri),
            format!("{}:{line}:{column}", snippet.uri),
        ));
    }
    let excerpt = Snippet::source(source)
        .line_start(snippet.line_offset + 1)
        .path(snippet.uri.clone())
        .annotation(kind.span(span).label(message));

    std::iter::once(Element::from(excerpt))
        .chain(snippet.includes_expands.iter().map(|chain_loc| {
            let how = match chain_loc.kind {
                DiagnosticDataChainKind::Included => "included from",
                DiagnosticDataChainKind::Expanded => "expanded at",
            };
            Element::Message(annotate_snippets::Level::NOTE.message(format!(
                "{} {}:{}:{}",
                how,
                chain_loc.loc.uri,
                chain_loc.loc.line + 1,
                chain_loc.loc.column + 1
            )))
        }))
        .collect()
}

fn child_elements<'a>(
    level: Level,
    child: &OwnedDiagnosticMessage,
    places: &mut Places,
) -> Vec<Element<'a>> {
    match &child.snippet {
        None => vec![Element::Message(
            (match child.kind {
                DiagnosticMessageKind::Primary => diagnostic_level(level),
                DiagnosticMessageKind::Note
                | DiagnosticMessageKind::EditorNote
                | DiagnosticMessageKind::Cause => diagnostic_level(Level::Note),
                DiagnosticMessageKind::ReferenceLine
                | DiagnosticMessageKind::ReferenceException
                | DiagnosticMessageKind::ReferenceUnreported => return vec![],
            })
            .message(child.message.clone()),
        )],
        Some(snippet) => snippet_elements(
            child.message.clone(),
            match child.kind {
                DiagnosticMessageKind::Primary => AnnotationKind::Primary,
                DiagnosticMessageKind::Note
                | DiagnosticMessageKind::EditorNote
                | DiagnosticMessageKind::Cause => AnnotationKind::Context,
                DiagnosticMessageKind::ReferenceLine
                | DiagnosticMessageKind::ReferenceException
                | DiagnosticMessageKind::ReferenceUnreported => return vec![],
            },
            snippet,
            places,
        ),
    }
}

/// The places that the renderer states for the lines that are cut, each
/// with the place in the file, in the order of the rendered text
pub(crate) type Places = Vec<(String, String)>;

/// `rendered` with each place of `places` stated as it is in the file
pub(crate) fn with_places(rendered: String, places: &Places) -> String {
    if places.is_empty() {
        return rendered;
    }
    let mut out = String::with_capacity(rendered.len() + 8 * places.len());
    let mut rest = rendered.as_str();
    for (shown, real) in places {
        // The place is followed by the end of its line or by styling,
        // never by a digit of a longer column
        let found = rest
            .match_indices(shown.as_str())
            .find(|(at, _)| !rest[at + shown.len()..].starts_with(|c: char| c.is_ascii_digit()));
        if let Some((at, _)) = found {
            out.push_str(&rest[..at]);
            out.push_str(real);
            rest = &rest[at + shown.len()..];
        }
    }
    out.push_str(rest);
    out
}

pub(crate) fn diagnostic_to_snippet_group<'a>(
    diagnostic: &'a OwnedDiagnostic,
    places: &mut Places,
) -> Group<'a> {
    let level = diagnostic_level(diagnostic.level);
    let group = match &diagnostic.snippet {
        None => Group::with_title(level.primary_title(diagnostic.message.clone())),
        Some(snippet) => Group::with_level(level).elements(snippet_elements(
            diagnostic.message.clone(),
            AnnotationKind::Primary,
            snippet,
            places,
        )),
    };

    let children: Vec<Element<'a>> = diagnostic
        .children
        .iter()
        .flat_map(|child| child_elements(diagnostic.level, child, places))
        .collect();
    group.elements(children)
}

#[cfg(test)]
mod tests {
    use super::{CUT, MAX_LINE, MAX_LINES, windowed};

    /// A short excerpt is shown as it is.
    #[test]
    fn short_lines_are_kept() {
        let source = "constant a = b\nconstant c = d\n";
        assert_eq!(
            windowed(source, 13..14),
            (source.to_string(), 13..14, false)
        );
    }

    /// Of a long line, at most the window and the two marks are shown, and
    /// the span still covers the text it covered, wherever it is in the
    /// line and whatever the width of the characters.
    #[test]
    fn long_lines_are_cut_around_the_span() {
        for filler in ["]", "\u{e9}", "\u{4e16}", "\u{1f600}"] {
            let line = format!("{}X{}", filler.repeat(1000), filler.repeat(1000));
            let source = format!("before\n{line}\nafter\n");
            let at = source.find('X').unwrap();
            let (shown, span, cut) = windowed(&source, at..at + 1);
            assert!(cut);
            assert_eq!(&shown[span], "X");
            let lines: Vec<&str> = shown.lines().collect();
            assert_eq!((lines[0], lines[2]), ("before", "after"));
            assert!(
                lines[1].len() <= MAX_LINE + 2 * CUT.len(),
                "{}",
                lines[1].len()
            );
            assert!(lines[1].starts_with(CUT) && lines[1].ends_with(CUT));

            // A span at either end of the line, an empty one, one over the
            // whole line and one over all three
            let line_start = "before\n".len();
            let line_end = line_start + line.len();
            for span in [
                line_start..line_start + filler.len(),
                line_end - filler.len()..line_end,
                line_end..line_end,
                line_start..line_end,
                0..source.len(),
            ] {
                let (shown, place, cut) = windowed(&source, span.clone());
                assert_eq!(cut, span.start > super::LEAD + "before\n".len(), "{span:?}");
                assert!(shown.is_char_boundary(place.start) && shown.is_char_boundary(place.end));
                assert!(place.end <= shown.len());
                assert!(shown.lines().all(|l| l.len() <= MAX_LINE + 2 * CUT.len()));
                assert_eq!(shown.lines().count(), 3);
                if span.len() == filler.len() {
                    assert_eq!(&shown[place], filler);
                }
            }
        }
    }

    /// Of a span over more lines than are laid out, the first line is shown.
    #[test]
    fn many_lines_are_cut_to_the_first() {
        let lines = |n: usize| format!("  state A {{\n{}}}\n", "x\n".repeat(n - 2));
        let source = lines(MAX_LINES);
        assert_eq!(
            windowed(&source, 2..source.len() - 1),
            (source.clone(), 2..source.len() - 1, false)
        );
        let source = lines(MAX_LINES + 1);
        assert_eq!(
            windowed(&source, 2..source.len() - 1),
            ("  state A {".to_string(), 2..11, false)
        );
    }

    /// The output for n errors on one line of n characters grows with n,
    /// not with its square.
    #[test]
    fn many_errors_on_one_line_are_linear() {
        let size = |n: usize| -> usize {
            let source = "]".repeat(n);
            (0..n).map(|at| windowed(&source, at..at + 1).0.len()).sum()
        };
        for n in [4000, 8000] {
            assert!(size(n) <= n * (MAX_LINE + 2 * CUT.len()));
        }
    }

    /// The place stated for a line that is cut is the place in the file,
    /// also where the characters before it are wider than a byte, and the
    /// text that holds the same place is left as it is.
    #[test]
    fn the_column_of_a_cut_line_is_that_of_the_file() {
        use crate::owned::{OwnedDiagnostic, OwnedDiagnosticMessage, renderer};
        use fpp_core::{DiagnosticDataSnippet, DiagnosticMessageKind, Level};
        let snippet = |line: &str, at: usize, len: usize| DiagnosticDataSnippet {
            start: at as _,
            end: (at + len) as _,
            line_offset: 6,
            uri: "m.fpp".to_string(),
            file_content: line.into(),
            include_spans: vec![],
            expand_spans: vec![],
            includes_expands: vec![],
        };
        for filler in ["]", "\u{e9}"] {
            // The text of the line holds the place that the renderer states
            let line = format!("m.fpp:7:61 {}X{}", filler.repeat(1000), filler.repeat(1000));
            let at = line.find('X').unwrap();
            let diagnostic = OwnedDiagnostic {
                level: Level::Error,
                message: "first".to_string(),
                snippet: Some(snippet(&line, at, 1)),
                reference_place: None,
                children: vec![OwnedDiagnosticMessage {
                    kind: DiagnosticMessageKind::Note,
                    message: "second".to_string(),
                    snippet: Some(snippet(&line, at + 1 + filler.len(), filler.len())),
                }],
            };
            for color in [false, true] {
                let text = diagnostic.render(&renderer(color));
                assert_eq!(text.matches("m.fpp:7:1012").count(), 1, "{text}");
                assert_eq!(text.matches("m.fpp:7:1014").count(), 1, "{text}");
                assert!(text.lines().all(|l| l.len() <= 3 * MAX_LINE), "{text}");
            }
        }
    }
}
