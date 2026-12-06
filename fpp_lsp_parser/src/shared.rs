//! The lossless tree of a text as the shared parser (`fpp_parser`) reads it:
//! the parser records where the nodes begin and end among its tokens, and the
//! tokens and trivia of the text are filled in around them.

use crate::{
    GreenNode, LexedStr, Output, SyntaxError, SyntaxKind, TextRange, TextSize, TopEntryPoint,
    build_tree,
};
use fpp_core::{CompilerContext, DiagnosticData, DiagnosticEmitter, SourceFile};
use fpp_lexer::TokenKind;
use fpp_parser::{GrammarToken, Syntax, SyntaxEvent};
use std::cell::RefCell;
use std::ops::Range;
use std::rc::Rc;

/// Collects the errors of the parse
struct Errors(Rc<RefCell<Vec<SyntaxError>>>);

impl DiagnosticEmitter for Errors {
    fn emit(&mut self, diagnostic: DiagnosticData) {
        let mut message = diagnostic.message;
        for child in diagnostic.children {
            message.push_str("\nnote: ");
            message.push_str(&child.message);
        }
        let start = TextSize::new(diagnostic.span.start);
        let range = TextRange::at(start, TextSize::new(diagnostic.span.length));
        self.0.borrow_mut().push(SyntaxError::new(message, range));
    }
}

/// The tokens of `lexed` that each token of the grammar is, as the shared
/// parser read them. The blanks before an end of line belong to it.
fn text_tokens(lexed: &LexedStr, tokens: &[GrammarToken]) -> Vec<Range<usize>> {
    let mut ranges: Vec<Range<usize>> = Vec::with_capacity(tokens.len());
    for token in tokens {
        let first = match (token.kind, ranges.last()) {
            (TokenKind::Eol, Some(previous)) => previous.end,
            (TokenKind::Eol, None) => 0,
            _ => lexed.token_at(token.first as usize),
        };
        ranges.push(first..lexed.token_at(token.end as usize));
    }
    ranges
}

/// The events of the shared parser for `text`
fn events(
    text: &str,
    entry: TopEntryPoint,
) -> (Vec<GrammarToken>, Vec<SyntaxEvent>, Vec<SyntaxError>) {
    let (syntax, mut errors) = shared_parse(text, entry);
    let Syntax {
        tokens,
        events,
        expected,
    } = syntax;
    // What the parser expected where it reported an error
    let mut seen = std::collections::HashSet::new();
    for (at, kind) in expected {
        if !seen.insert((at, kind)) {
            continue;
        }
        let Some(index) = errors
            .iter()
            .position(|e| u32::from(e.range().start()) == at)
        else {
            continue;
        };
        let error = &errors[index];
        let with_expected = SyntaxError::new_with_expected(error.to_string(), error.range(), kind);
        if error.expected().is_none() {
            errors[index] = with_expected;
        } else {
            errors.push(with_expected);
        }
    }
    (tokens, events, errors)
}

/// What the shared parser recorded for `text`, and its errors
fn shared_parse(text: &str, entry: TopEntryPoint) -> (Syntax, Vec<SyntaxError>) {
    let errors = Rc::new(RefCell::new(Vec::new()));
    let syntax = fpp_core::run_apart(&mut CompilerContext::new(Errors(errors.clone())), || {
        let file = SourceFile::new("", text.to_string());
        match entry {
            TopEntryPoint::Module => fpp_parser::parse_syntax(file, |p| p.module_members().len()),
            TopEntryPoint::Component => {
                fpp_parser::parse_syntax(file, |p| p.component_members().len())
            }
            TopEntryPoint::Topology => {
                fpp_parser::parse_syntax(file, |p| p.topology_members().len())
            }
            TopEntryPoint::TlmPacket => {
                fpp_parser::parse_syntax(file, |p| p.tlm_packet_members().len())
            }
            TopEntryPoint::TlmPacketSet => {
                fpp_parser::parse_syntax(file, |p| p.tlm_packet_set_members().len())
            }
            TopEntryPoint::StateMachine => {
                fpp_parser::parse_syntax(file, |p| p.state_machine_members().len())
            }
            TopEntryPoint::State => fpp_parser::parse_syntax(file, |p| p.state_members().len()),
        }
    });
    (syntax, errors.take())
}

/// `events` with each node that wraps earlier events as a node that opens
/// before them and closes after them
fn flatten(events: Vec<SyntaxEvent>) -> Vec<SyntaxEvent> {
    // The nodes that open before each event, the outermost one last
    let mut opens: Vec<Vec<SyntaxEvent>> = vec![Vec::new(); events.len() + 1];
    for (at, event) in events.iter().enumerate() {
        if let SyntaxEvent::Wrap(kind, count, start, _) = *event {
            opens[at - count].push(SyntaxEvent::Open(kind, start));
        }
    }
    let mut flat = Vec::with_capacity(events.len());
    for (at, event) in events.into_iter().enumerate() {
        flat.extend(opens[at].drain(..).rev());
        flat.push(match event {
            SyntaxEvent::Wrap(_, _, _, end) => SyntaxEvent::Close(end),
            event => event,
        });
    }
    flat
}

/// Parse `text` with the shared parser.
pub(crate) fn parse_text(text: &str, entry: TopEntryPoint) -> (GreenNode, Vec<SyntaxError>) {
    let lexed = LexedStr::new(text);
    let (tokens, events, errors) = events(text, entry);
    let text_tokens = text_tokens(&lexed, &tokens);
    let events = flatten(events);
    let mut events = events.iter().peekable();
    let mut output = Output::default();
    output.enter_node(SyntaxKind::ROOT);
    for token in &tokens {
        // The nodes that begin or have ended before this token
        while let Some(event) = events.peek() {
            match **event {
                SyntaxEvent::Open(kind, at) if at <= token.start => output.enter_node(kind),
                SyntaxEvent::Close(at) if at <= token.start => output.leave_node(),
                SyntaxEvent::Cut(at) if at <= token.start => output.cut_node(),
                SyntaxEvent::Open(..) | SyntaxEvent::Close(_) | SyntaxEvent::Cut(_) => break,
                SyntaxEvent::Wrap(..) => unreachable!("the events are flat"),
            }
            events.next();
        }
        output.token(token.kind.into(), 1);
    }
    for event in events {
        match *event {
            SyntaxEvent::Open(kind, _) => output.enter_node(kind),
            SyntaxEvent::Close(_) => output.leave_node(),
            SyntaxEvent::Cut(_) => output.cut_node(),
            SyntaxEvent::Wrap(..) => unreachable!("the events are flat"),
        }
    }
    output.leave_node();
    (build_tree(lexed, output, &text_tokens), errors)
}
