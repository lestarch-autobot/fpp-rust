//! What the hpp and cpp writers share (`CppDocWriter.scala`): the writer
//! context and the comment, banner and function-body helpers.

use super::CppDoc;
use fpp_codegen::{Line, indent_in, line, lines};

/// Where a writer is in the document.
#[derive(Clone)]
pub(super) struct Context<'a> {
    /// The default cpp file name.
    pub default_cpp_file_name: &'a str,
    /// The cpp file being written, if not the default one.
    pub output_cpp_file_name: Option<String>,
    /// The names of the enclosing classes, outermost first. A name may
    /// include `::`.
    pub class_names: Vec<&'a str>,
}

impl<'a> Context<'a> {
    /// The context inside the class `name`.
    pub fn enter_class(&self, name: &'a str) -> Context<'a> {
        let mut context = self.clone();
        context.class_names.push(name);
        context
    }

    /// The name of the enclosing class, including any qualifier.
    pub fn enclosing_class_qualified(&self) -> String {
        self.class_names.join("::")
    }

    /// The name of the enclosing class with no qualifier.
    pub fn enclosing_class_unqualified(&self) -> &'a str {
        let name = self
            .class_names
            .last()
            .expect("a constructor or destructor is inside a class");
        last_segment(name, "::")
    }

    /// The name of the cpp file being written.
    pub fn output_cpp_file_name(&self) -> &str {
        self.output_cpp_file_name
            .as_deref()
            .unwrap_or(self.default_cpp_file_name)
    }
}

/// The last element of Scala's `s.split(sep)`, which drops trailing empty
/// strings.
pub(super) fn last_segment<'a>(s: &'a str, sep: &str) -> &'a str {
    s.rsplit(sep)
        .find(|segment| !segment.is_empty())
        .unwrap_or("")
}

const BANNER_COMMENT_RULE: &str =
    "// ----------------------------------------------------------------------";

/// A comment between two rules, after a blank line.
pub fn write_banner_comment(comment: &str) -> Vec<Line> {
    let mut out = vec![Line::blank(), line(BANNER_COMMENT_RULE)];
    out.extend(write_comment_body(comment));
    out.push(line(BANNER_COMMENT_RULE));
    out
}

/// A comment after a blank line.
pub fn write_comment(comment: &str) -> Vec<Line> {
    let mut out = vec![Line::blank()];
    out.extend(write_comment_body(comment));
    out
}

/// An optional Doxygen comment after a blank line; just the blank line for
/// `None`.
pub fn write_doxygen_comment_opt(comment: Option<&str>) -> Vec<Line> {
    match comment {
        Some(comment) => write_doxygen_comment(comment),
        None => vec![Line::blank()],
    }
}

/// An optional Doxygen post comment; a blank line for `None`.
pub fn write_doxygen_post_comment_opt(comment: Option<&str>) -> Vec<Line> {
    match comment {
        Some(comment) => write_doxygen_post_comment(comment),
        None => vec![Line::blank()],
    }
}

/// A Doxygen comment (`//!`) after a blank line.
pub fn write_doxygen_comment(comment: &str) -> Vec<Line> {
    let mut out = vec![Line::blank()];
    out.extend(prefix_comment_lines("//!", comment));
    out
}

/// A Doxygen post comment (`//!<`).
pub fn write_doxygen_post_comment(comment: &str) -> Vec<Line> {
    prefix_comment_lines("//!<", comment)
}

/// The lines of a comment (`//`).
pub fn write_comment_body(comment: &str) -> Vec<Line> {
    prefix_comment_lines("//", comment)
}

fn prefix_comment_lines(prefix: &str, comment: &str) -> Vec<Line> {
    lines(comment)
        .into_iter()
        .map(|l| add_comment_prefix(prefix, l))
        .collect()
}

/// Put a comment prefix before a line; an empty line becomes the bare prefix.
fn add_comment_prefix(prefix: &str, l: Line) -> Line {
    if l.string.is_empty() {
        line(prefix)
    } else {
        Line::join(" ", &line(prefix), &l)
    }
}

/// Remove the indentation of a preprocessor directive.
pub(super) fn left_align_directive(l: Line) -> Line {
    if l.string.starts_with('#') {
        l.with_indent(0)
    } else {
        l
    }
}

/// The banner at the top of the file `file_name`.
pub(super) fn write_banner(cpp_doc: &CppDoc, file_name: &str, generic: &str) -> Vec<Line> {
    const RULE: &str = "// ======================================================================";
    vec![
        line(RULE),
        line(format!("// \\title  {}", cpp_doc.banner_title(file_name))),
        line(format!("// \\author {}", cpp_doc.banner_author(file_name))),
        line(format!(
            "// \\brief  {}",
            cpp_doc.banner_description(file_name, generic)
        )),
        line(RULE),
    ]
    .into_iter()
    // A banner field may span lines, as in the Scala `lines(...)`.
    .flat_map(|l| lines(&l.string))
    .collect()
}

/// A function body in braces. An empty body is a blank line.
pub fn write_function_body(body: &[Line]) -> Vec<Line> {
    let mut out = vec![line("{")];
    if body.is_empty() {
        out.push(Line::blank());
    } else {
        out.extend(body.iter().cloned().map(indent_in));
    }
    out.push(line("}"));
    out
}
