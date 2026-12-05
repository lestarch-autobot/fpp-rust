//! The lossless tree of a text as the shared parser (`fpp_parser`) reads it:
//! the parser records where the nodes begin and end among its tokens, and the
//! tokens and trivia of the text are filled in around them.

use crate::shortcuts::TriviaRegion;
use crate::{
    GreenNode, LexedStr, Output, SyntaxError, SyntaxKind, TextRange, TextSize, TopEntryPoint,
    build_tree,
};
use fpp_core::{CompilerContext, DiagnosticData, DiagnosticEmitter, SourceFile};
use fpp_parser::SyntaxEvent;
use std::cell::RefCell;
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

/// A token of the grammar: its kind and where it starts
struct GrammarToken {
    kind: SyntaxKind,
    start: usize,
}

/// The tokens of the grammar in `lexed`, without the trivia
fn grammar_tokens(lexed: &LexedStr) -> Vec<GrammarToken> {
    let mut tokens = Vec::new();
    let mut i = 0;
    while i < lexed.len() {
        let start = lexed.text_start(i);
        let (kind, raw) = match lexed.as_trivia(i) {
            TriviaRegion::Keep(kind) => (Some(kind), 1),
            TriviaRegion::Replace(n, kind) => (Some(kind), n),
            TriviaRegion::RemoveAfter(n, kind) => (Some(kind), n + 1),
            TriviaRegion::Remove(n) => (None, n),
        };
        if let Some(kind) = kind {
            tokens.push(GrammarToken { kind, start });
        }
        i += raw;
    }
    tokens
}

/// The events of the shared parser for `text`
fn events(text: &str, entry: TopEntryPoint) -> (Vec<SyntaxEvent>, Vec<SyntaxError>) {
    let (events, mut errors, expected) = shared_parse(text, entry);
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
    (events, errors)
}

/// The events, the errors and the expectations of the shared parser for `text`
#[allow(clippy::type_complexity)]
fn shared_parse(
    text: &str,
    entry: TopEntryPoint,
) -> (Vec<SyntaxEvent>, Vec<SyntaxError>, Vec<(u32, SyntaxKind)>) {
    let errors = Rc::new(RefCell::new(Vec::new()));
    let (events, expected) =
        fpp_core::run_apart(&mut CompilerContext::new(Errors(errors.clone())), || {
            let file = SourceFile::new("", text.to_string());
            match entry {
                TopEntryPoint::Module => {
                    fpp_parser::parse_syntax(file, |p| p.module_members().len())
                }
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
    (events, errors.take(), expected)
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
    let (events, errors) = events(text, entry);
    let events = flatten(events);
    let mut events = events.iter().peekable();
    let mut output = Output::default();
    output.enter_node(SyntaxKind::ROOT);
    for token in grammar_tokens(&lexed) {
        // The nodes that begin or have ended before this token
        while let Some(event) = events.peek() {
            match **event {
                SyntaxEvent::Open(kind, at) if at as usize <= token.start => {
                    output.enter_node(kind)
                }
                SyntaxEvent::Close(at) if at as usize <= token.start => output.leave_node(),
                SyntaxEvent::Cut(at) if at as usize <= token.start => output.cut_node(),
                SyntaxEvent::Open(..) | SyntaxEvent::Close(_) | SyntaxEvent::Cut(_) => break,
                SyntaxEvent::Wrap(..) => unreachable!("the events are flat"),
            }
            events.next();
        }
        output.token(token.kind, 1);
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
    (build_tree(lexed, output), errors)
}
