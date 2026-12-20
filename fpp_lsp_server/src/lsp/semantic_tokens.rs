use std::ops::ControlFlow;
use std::sync::Arc;
use std::sync::atomic::{AtomicU32, Ordering};

use crate::global_state::GlobalState;
use crate::lsp::{capabilities::PositionEncoding, utils};
use fpp_analysis::Analysis;
use fpp_analysis::semantics::Symbol;
use fpp_analysis::semantics::state_machine::StateMachineSymbol;
use fpp_ast::{
    DefStateMachine, Expr, ExprKind, Ident, MoveWalkable, Node, PortInstanceIdentifier,
    SpecPortMatching, TlmChannelIdentifier, Visitor, Walkable,
};
use fpp_core::{LineCol, LineIndex, SourceFile, SourceFileData};
use fpp_lsp_parser::{SyntaxKind, SyntaxNode, SyntaxToken, TextRange, TextSize, VisitorResult};
use lsp_types::{SemanticToken, SemanticTokenModifier, SemanticTokenType, SemanticTokens};

#[derive(Debug, Copy, Clone, PartialEq, Eq)]
#[repr(u32)]
pub enum SemanticTokenKind {
    Module,
    Topology,
    System,
    Component,
    Interface,
    Template,
    ComponentInstance,
    InstanceTemplateArg,
    Constant,
    EnumConstant,
    StructMember,
    GraphGroup,
    PortInstance,
    Port,
    AbstractType,
    AliasType,
    ArrayType,
    EnumType,
    StructType,
    PrimitiveType,
    TypeTemplateArg,
    FormalParameter,
    Command,
    Event,
    Telemetry,
    Parameter,
    DataProduct,

    StateMachine,
    StateMachineInstance,
    TelemetryPacketSet,
    TelemetryPacket,

    Action,
    Guard,
    Signal,
    State,
    Choice,

    Annotation,
    Comment,
    Number,
    #[allow(dead_code)]
    String,
    #[allow(dead_code)]
    Keyword,
}

impl SemanticTokenKind {
    pub const TOKEN_TYPES: [SemanticTokenType; 41] = [
        SemanticTokenType::new("module"),
        SemanticTokenType::new("topology"),
        SemanticTokenType::new("system"),
        SemanticTokenType::new("component"),
        SemanticTokenType::new("interface"),
        SemanticTokenType::new("template"),
        SemanticTokenType::new("componentInstance"),
        SemanticTokenType::new("instanceTemplateArg"),
        SemanticTokenType::new("constant"),
        SemanticTokenType::new("enumConstant"),
        SemanticTokenType::new("structMember"),
        SemanticTokenType::new("graphGroup"),
        SemanticTokenType::new("portInstance"),
        SemanticTokenType::new("port"),
        SemanticTokenType::new("abstractType"),
        SemanticTokenType::new("aliasType"),
        SemanticTokenType::new("arrayType"),
        SemanticTokenType::new("enumType"),
        SemanticTokenType::new("structType"),
        SemanticTokenType::new("primitiveType"),
        SemanticTokenType::new("typeTemplateArg"),
        SemanticTokenType::new("formalParameter"),
        SemanticTokenType::new("command"),
        SemanticTokenType::new("event"),
        SemanticTokenType::new("telemetry"),
        SemanticTokenType::new("parameter"),
        SemanticTokenType::new("dataProduct"),
        SemanticTokenType::new("stateMachine"),
        SemanticTokenType::new("stateMachineInstance"),
        SemanticTokenType::new("telemetryPacketSet"),
        SemanticTokenType::new("telemetryPacket"),
        SemanticTokenType::new("action"),
        SemanticTokenType::new("guard"),
        SemanticTokenType::new("signal"),
        SemanticTokenType::new("state"),
        SemanticTokenType::new("choice"),
        SemanticTokenType::new("annotation"),
        SemanticTokenType::new("comment"),
        SemanticTokenType::new("number"),
        SemanticTokenType::new("string"),
        SemanticTokenType::new("keyword"),
    ];

    pub const TOKEN_MODIFIERS: [SemanticTokenModifier; 0] = [];

    pub fn type_and_modifier(self) -> (u32, u32) {
        (self as u32, 0)
    }
}

pub(crate) struct SemanticTokensState {
    analysis: Arc<Analysis>,
    lines: LineIndex,
    encoding: PositionEncoding,
    text: String,
    raw: Vec<(TextRange, SemanticTokenKind)>,
}

static TOKEN_RESULT_COUNTER: AtomicU32 = AtomicU32::new(1);

impl SemanticTokensState {
    fn new(analysis: Arc<Analysis>, encoding: PositionEncoding, text: &str) -> SemanticTokensState {
        SemanticTokensState {
            analysis,
            lines: utils::client_lines(text),
            encoding,
            text: text.to_string(),
            raw: Default::default(),
        }
    }

    /// The byte range of the `range` of a request for these tokens.
    pub(crate) fn text_range(&self, range: lsp_types::Range) -> anyhow::Result<TextRange> {
        utils::text_range(&self.lines, self.encoding, range)
    }

    pub(crate) fn finish(mut self, filter_range: Option<TextRange>) -> SemanticTokens {
        let id = TOKEN_RESULT_COUNTER
            .fetch_add(1, Ordering::SeqCst)
            .to_string();

        let mut tokens = SemanticTokens {
            result_id: Some(id),
            data: vec![],
        };

        // The semantic token stream forbids overlapping ranges.
        self.raw
            .sort_by(|(a, _), (b, _)| a.start().cmp(&b.start()).then(b.end().cmp(&a.end())));
        let mut deduped: Vec<(TextRange, SemanticTokenKind)> = Vec::with_capacity(self.raw.len());
        let mut last_end = TextRange::default().end();
        for (range, kind) in self.raw {
            if range.start() < last_end {
                continue;
            }
            last_end = range.end();
            deduped.push((range, kind));
        }
        self.raw = deduped;

        let mut last = LineCol { line: 0, col: 0 };

        for (range, kind) in self.raw {
            // The tokens of a range are those that have a character in it:
            // a token that only ends where the range starts, or starts where
            // it ends, is not one, and an empty range has no token
            if let Some(filter_range) = filter_range
                && filter_range
                    .intersect(range)
                    .is_none_or(|common| common.is_empty())
            {
                continue;
            }

            let (Some(start), Some(end)) = (
                self.lines.try_line_col(range.start()),
                self.lines.try_line_col(range.end()),
            ) else {
                continue;
            };

            let (token_type, token_modifiers_bitset) = kind.type_and_modifier();
            // Columns as the client counts them
            let column = |line_col| utils::column(&self.lines, self.encoding, line_col);

            // LSP semantic tokens cannot span multiple lines (the client
            // advertises multilineTokenSupport: false). A range that crosses a
            // line boundary is emitted as one token per line it covers.
            for line in start.line..=end.line {
                let start_col = if line == start.line { column(start) } else { 0 };
                let end_col = if line == end.line {
                    column(end)
                } else {
                    // The column at the end of this line, excluding the newline.
                    match self.lines.line(line) {
                        Some(line_range) => column(self.lines.line_col(line_range.end())),
                        None => start_col,
                    }
                };

                // Of a token on several lines, the lines in the range
                if let (Some(filter_range), Some(line_range)) =
                    (filter_range, self.lines.line(line))
                    && (range.intersect(line_range))
                        .and_then(|piece| piece.intersect(filter_range))
                        .is_none_or(|common| common.is_empty())
                {
                    continue;
                }

                if start_col >= end_col {
                    // Empty segment (e.g. a range that ends exactly at a line
                    // break has a zero-width piece on the following line).
                    continue;
                }

                let delta_line = line - last.line;
                let delta_start = if delta_line == 0 {
                    // Same line, offset the start position. The dedup above
                    // guarantees non-overlapping, start-ordered ranges, so this
                    // invariant should always hold
                    if !(start_col > last.col || tokens.data.is_empty()) {
                        debug_assert!(
                            false,
                            "semantic tokens overlap: {}:{} (last) | {}:{}..{}:{} ({:?})",
                            last.line, last.col, line, start_col, line, end_col, kind
                        );
                        continue;
                    }

                    start_col - last.col
                } else {
                    // Token is on a different line, don't alter the column
                    start_col
                };

                last = LineCol {
                    line,
                    col: start_col,
                };
                tokens.data.push(SemanticToken {
                    delta_line,
                    delta_start,
                    length: end_col - start_col,
                    token_type,
                    token_modifiers_bitset,
                });
            }
        }

        tokens
    }

    /// The last name in `range`, which is the range of a use: a use of a
    /// qualified name covers its qualifier (`S.C`, where `S` is a use of
    /// its own) and the dot of a name that starts at the top (`.a`), and
    /// the symbol that it resolves to is the one of its last name.
    fn name_range(&self, range: TextRange) -> TextRange {
        let Some(text) = self
            .text
            .get(usize::from(range.start())..usize::from(range.end()))
        else {
            return range;
        };
        let Some(dot) = text.rfind('.') else {
            return range;
        };
        let name = &text[dot + 1..];
        let skipped = text.len() - name.trim_start().len();
        match u32::try_from(skipped) {
            Ok(skipped) => TextRange::new(range.start() + TextSize::from(skipped), range.end()),
            Err(_) => range,
        }
    }

    #[inline]
    fn add_text_range(&mut self, range: TextRange, kind: SemanticTokenKind) {
        self.raw.push((range, kind));
    }

    fn add_token(&mut self, token: &SyntaxToken, kind: SemanticTokenKind) {
        self.add_text_range(token.text_range(), kind);
    }

    fn add_node(&mut self, node: &SyntaxNode, kind: SemanticTokenKind) {
        self.add_text_range(node.text_range(), kind);
    }
}

struct SemanticTokenVisitor {}
impl fpp_lsp_parser::Visitor for SemanticTokenVisitor {
    type State = SemanticTokensState;

    fn visit_node(&self, state: &mut Self::State, node: &SyntaxNode) -> VisitorResult {
        match node.kind() {
            // These are typed by definitions above them
            SyntaxKind::NAME => {
                if let Some(parent_node_kind) = node.parent().map(|f| f.kind()) {
                    let name_kind = match parent_node_kind {
                        SyntaxKind::DEF_ABSTRACT_TYPE => SemanticTokenKind::AbstractType,
                        SyntaxKind::DEF_ALIAS_TYPE => SemanticTokenKind::AliasType,
                        SyntaxKind::DEF_ARRAY => SemanticTokenKind::ArrayType,
                        SyntaxKind::DEF_ENUM => SemanticTokenKind::EnumType,
                        SyntaxKind::DEF_STRUCT => SemanticTokenKind::StructType,
                        SyntaxKind::FORMAL_PARAM => SemanticTokenKind::FormalParameter,
                        SyntaxKind::EXPR_STRUCT_MEMBER => SemanticTokenKind::StructMember,
                        SyntaxKind::DEF_COMPONENT => SemanticTokenKind::Component,
                        SyntaxKind::DEF_COMPONENT_INSTANCE => SemanticTokenKind::ComponentInstance,
                        SyntaxKind::DEF_ENUM_CONSTANT => SemanticTokenKind::EnumConstant,
                        SyntaxKind::DEF_CONSTANT => SemanticTokenKind::Constant,
                        SyntaxKind::DEF_INTERFACE => SemanticTokenKind::Interface,
                        SyntaxKind::DEF_TOPOLOGY => SemanticTokenKind::Topology,
                        SyntaxKind::DEF_SYSTEM => SemanticTokenKind::System,
                        SyntaxKind::STRUCT_MEMBER => SemanticTokenKind::StructMember,
                        SyntaxKind::SPEC_CONNECTION_GRAPH_DIRECT => SemanticTokenKind::GraphGroup,
                        SyntaxKind::SPEC_TOP_PORT => SemanticTokenKind::PortInstance,
                        SyntaxKind::SPEC_PORT_INSTANCE_GENERAL => SemanticTokenKind::PortInstance,
                        SyntaxKind::SPEC_PORT_INSTANCE_SPECIAL => SemanticTokenKind::PortInstance,
                        SyntaxKind::SPEC_PORT_INSTANCE_INTERNAL => SemanticTokenKind::PortInstance,
                        SyntaxKind::SPEC_COMMAND => SemanticTokenKind::Command,
                        SyntaxKind::SPEC_EVENT => SemanticTokenKind::Event,
                        SyntaxKind::SPEC_PARAM => SemanticTokenKind::Parameter,
                        SyntaxKind::SPEC_RECORD => SemanticTokenKind::DataProduct,
                        SyntaxKind::SPEC_CONTAINER => SemanticTokenKind::DataProduct,
                        SyntaxKind::SPEC_TELEMETRY => SemanticTokenKind::Telemetry,
                        SyntaxKind::DEF_MODULE => SemanticTokenKind::Module,
                        SyntaxKind::DEF_PORT => SemanticTokenKind::Port,
                        SyntaxKind::DEF_ACTION => SemanticTokenKind::Action,
                        SyntaxKind::DEF_GUARD => SemanticTokenKind::Guard,
                        SyntaxKind::DEF_SIGNAL => SemanticTokenKind::Signal,
                        SyntaxKind::DEF_STATE => SemanticTokenKind::State,
                        SyntaxKind::DEF_CHOICE => SemanticTokenKind::Choice,
                        SyntaxKind::DEF_STATE_MACHINE => SemanticTokenKind::StateMachine,
                        SyntaxKind::DEF_MODULE_TEMPLATE => SemanticTokenKind::Template,
                        SyntaxKind::TEMPLATE_PARAM => {
                            match node.first_child_or_token_by_kind(&|k| {
                                matches!(
                                    k,
                                    SyntaxKind::CONSTANT_KW
                                        | SyntaxKind::TYPE_KW
                                        | SyntaxKind::INSTANCE_KW
                                )
                            }) {
                                Some(v) => match v.kind() {
                                    SyntaxKind::CONSTANT_KW => SemanticTokenKind::Constant,
                                    SyntaxKind::TYPE_KW => SemanticTokenKind::TypeTemplateArg,
                                    SyntaxKind::INSTANCE_KW => {
                                        SemanticTokenKind::InstanceTemplateArg
                                    }
                                    _ => unreachable!(),
                                },
                                // Fall back to constant
                                None => SemanticTokenKind::Constant,
                            }
                        }
                        SyntaxKind::TLM_PACKET_SET => SemanticTokenKind::TelemetryPacketSet,
                        SyntaxKind::SPEC_TLM_PACKET => SemanticTokenKind::TelemetryPacket,
                        SyntaxKind::SPEC_STATE_MACHINE_INSTANCE => {
                            SemanticTokenKind::StateMachineInstance
                        }
                        // We do not recognize this name's parent rule
                        _ => return VisitorResult::Next,
                    };

                    state.add_node(node, name_kind);
                }

                VisitorResult::Next
            }

            // Keep going deeper to look at children
            _ => VisitorResult::Recurse,
        }
    }

    fn visit_token(&self, state: &mut Self::State, token: &SyntaxToken) {
        let kind = match token.kind() {
            pk if pk.is_type_primitive_keyword() => SemanticTokenKind::PrimitiveType,
            SyntaxKind::POST_ANNOTATION | SyntaxKind::PRE_ANNOTATION => {
                SemanticTokenKind::Annotation
            }
            // Keywords and strings are left to the grammar of the editor
            // (tmLanguage), which colors them without waiting for the server
            SyntaxKind::COMMENT => SemanticTokenKind::Comment,
            SyntaxKind::LITERAL_FLOAT | SyntaxKind::LITERAL_INT => SemanticTokenKind::Number,
            _ => return,
        };

        state.add_token(token, kind);
    }
}

struct SemanticUses<'ast> {
    source_file: &'ast SourceFileData,
    context: &'ast GlobalState,
}

impl<'ast> SemanticUses<'ast> {
    /// The text range of a node, if it lies in the file being tokenized.
    #[inline]
    fn node_range(&self, node: &fpp_core::Node) -> Option<TextRange> {
        let span = self.context.context.node_get_span(node);
        let span_data = self.context.context.span_get(&span);
        let src_file_handle = span_data.file.upgrade()?.handle;

        if src_file_handle == self.source_file.handle {
            Some(TextRange::new(
                span_data.start.into(),
                (span_data.start + span_data.length).into(),
            ))
        } else {
            None
        }
    }

    #[inline]
    fn mark_node(
        &self,
        a: &mut SemanticTokensState,
        node: fpp_core::Node,
        semantic_kind: SemanticTokenKind,
    ) {
        if let Some(range) = self.node_range(&node) {
            a.add_text_range(range, semantic_kind);
        }
    }

    #[inline]
    fn mark_use(
        &self,
        a: &mut SemanticTokensState,
        node: fpp_core::Node,
        use_node: fpp_core::Node,
    ) {
        if let Some(symbol) = a.analysis.use_def_map.get(&use_node) {
            let semantic_kind = match symbol {
                Symbol::AbsType(_) => SemanticTokenKind::AbstractType,
                Symbol::AliasType(_) => SemanticTokenKind::AliasType,
                Symbol::ArrayType(_) => SemanticTokenKind::ArrayType,
                Symbol::Component(_) => SemanticTokenKind::Component,
                Symbol::ComponentInstance(_) => SemanticTokenKind::ComponentInstance,
                Symbol::Constant(_) => SemanticTokenKind::Constant,
                Symbol::EnumType(_) => SemanticTokenKind::EnumType,
                Symbol::EnumConstant(_) => SemanticTokenKind::EnumConstant,
                Symbol::Interface(_) => SemanticTokenKind::Interface,
                Symbol::Module(_) => SemanticTokenKind::Module,
                Symbol::Port(_) => SemanticTokenKind::Port,
                Symbol::StateMachine(_) => SemanticTokenKind::StateMachine,
                Symbol::StructType(_) => SemanticTokenKind::StructType,
                Symbol::System(_) => SemanticTokenKind::System,
                Symbol::Template(_) => SemanticTokenKind::Template,
                Symbol::Topology(_) => SemanticTokenKind::Topology,
                Symbol::TemplateConstantArg { .. } => SemanticTokenKind::Constant,
                Symbol::TemplateTypeArg { .. } => SemanticTokenKind::TypeTemplateArg,
                Symbol::TemplateInterfaceArg { .. } => SemanticTokenKind::InstanceTemplateArg,
            };

            if let Some(range) = self.node_range(&node) {
                a.add_text_range(a.name_range(range), semantic_kind);
            }
        }
    }
}

impl<'ast> Visitor<'ast> for SemanticUses<'ast> {
    type Break = ();
    type State = SemanticTokensState;

    // Walk all nodes deeply and collect up scope where relevant
    fn super_visit(&self, a: &mut Self::State, node: Node<'ast>) -> ControlFlow<Self::Break> {
        node.walk(a, self)
    }

    fn visit_expr(&self, a: &mut Self::State, node: &'ast Expr) -> ControlFlow<Self::Break> {
        match &node.kind {
            ExprKind::Ident { .. } => {
                self.mark_use(a, node.node_id, node.node_id);
                ControlFlow::Continue(())
            }
            ExprKind::Dot { e, id } => {
                self.mark_use(a, id.node_id, node.node_id);
                e.walk(a, self)
            }
            _ => node.walk(a, self),
        }
    }

    fn visit_ident(&self, a: &mut Self::State, node: &'ast Ident) -> ControlFlow<Self::Break> {
        self.mark_use(a, node.node_id, node.node_id);
        ControlFlow::Continue(())
    }

    // The analysis does not record these names in its use-def map, so they are
    // marked here

    fn visit_tlm_channel_identifier(
        &self,
        a: &mut Self::State,
        node: &'ast TlmChannelIdentifier,
    ) -> ControlFlow<Self::Break> {
        // Channel name is not a use, we need to mark it manually
        self.mark_node(a, node.channel_name.node_id, SemanticTokenKind::Telemetry);
        node.component_instance.walk(a, self)
    }

    fn visit_port_instance_identifier(
        &self,
        a: &mut Self::State,
        node: &'ast PortInstanceIdentifier,
    ) -> ControlFlow<Self::Break> {
        // Port instance is not a use, we need to mark it manually
        self.mark_node(a, node.port_name.node_id, SemanticTokenKind::PortInstance);
        node.interface_instance.walk(a, self)
    }

    fn visit_spec_port_matching(
        &self,
        a: &mut Self::State,
        node: &'ast SpecPortMatching,
    ) -> ControlFlow<Self::Break> {
        // The two port names in a match specifier (`match a with b`) are bare
        // identifiers, not uses in the use-def map, so mark them manually as
        // port instances (matching how connection port names are colored).
        self.mark_node(a, node.port1.node_id, SemanticTokenKind::PortInstance);
        self.mark_node(a, node.port2.node_id, SemanticTokenKind::PortInstance);
        ControlFlow::Continue(())
    }

    fn visit_def_state_machine(
        &self,
        a: &mut Self::State,
        node: &'ast DefStateMachine,
    ) -> ControlFlow<Self::Break> {
        // Uses inside a state machine (actions, guards, signals, states,
        // choices) are resolved into the state machine's own use-def map during
        // state machine analysis, not the global one. Color them the same way
        // the outer use-def map is colored: look up each use node's resolved
        // symbol and mark it by kind.
        //
        // Resolve each use node to a (range, kind). A qualified use (`A.B`)
        // is a use on the whole name and one on its qualifier: each is
        // marked at its last name, so `A` has the color of what `A` names
        // and `B` that of what `A.B` names.
        let mut ranges: Vec<(TextRange, SemanticTokenKind)> = a
            .analysis
            .symbol_map
            .get(&node.node_id)
            .and_then(|symbol| a.analysis.state_machine_map.get(symbol))
            .map(|state_machine| {
                state_machine
                    .sma
                    .use_def_map
                    .iter()
                    .filter_map(|(use_node, sm_symbol)| {
                        Some((
                            a.name_range(self.node_range(use_node)?),
                            sm_symbol_kind(sm_symbol),
                        ))
                    })
                    .collect()
            })
            .unwrap_or_default();

        // Sort by start and drop any range that overlaps one already kept
        // (the map of a state machine has no order).
        ranges.sort_by(|(a, _), (b, _)| a.start().cmp(&b.start()).then(b.end().cmp(&a.end())));
        let mut last_end = TextRange::default().end();
        for (range, kind) in ranges {
            if range.start() < last_end {
                continue;
            }
            last_end = range.end();
            a.add_text_range(range, kind);
        }

        // Walk the children so ordinary uses inside the state machine still get
        // colored through the global use-def map — in particular the type names
        // on action/guard/signal definitions (`action a: SomeType`). The state
        // machine's own action/guard/signal/state uses are not in the global
        // map, so this walk does not re-mark (or overlap) the ranges above.
        node.walk(a, self)
    }
}

/// The semantic token color for a state machine symbol.
fn sm_symbol_kind(symbol: &StateMachineSymbol) -> SemanticTokenKind {
    match symbol {
        StateMachineSymbol::Action(_) => SemanticTokenKind::Action,
        StateMachineSymbol::Guard(_) => SemanticTokenKind::Guard,
        StateMachineSymbol::Choice(_) => SemanticTokenKind::Choice,
        StateMachineSymbol::Signal(_) => SemanticTokenKind::Signal,
        StateMachineSymbol::State(_) => SemanticTokenKind::State,
    }
}

pub(crate) fn compute(
    global_state: &GlobalState,
    source_file: Option<SourceFile>,
    text: &str,
    parse: &fpp_lsp_parser::Parse,
) -> SemanticTokensState {
    let mut state = SemanticTokensState::new(
        global_state.analysis.clone(),
        global_state.capabilities.negotiated_encoding(),
        text,
    );
    parse.visit(&mut state, &SemanticTokenVisitor {});

    // A file that has not been analyzed yet has syntactic tokens only
    if let Some(source_file) = source_file
        && let Some(source_file_data) = global_state.context.file_try_get(&source_file)
        && let Some(cache) = global_state
            .parent_file(source_file)
            .and_then(|parent| global_state.cache.get(&parent))
    {
        let uses = SemanticUses {
            source_file: source_file_data,
            context: global_state,
        };
        let _ = uses.visit_trans_unit(&mut state, &cache.ast);
        // The body of a template is analyzed in its expansions only: the
        // uses there are those of its copies, which have the place in the
        // text of what they copy. Where the expansions differ in what an
        // identifier names, the token is that of the first.
        for expansion in global_state.analysis.template_expansion_map.values() {
            if uses.node_range(&expansion.def_node.node_id).is_some() {
                let _ =
                    uses.super_visit(&mut state, Node::SpecTemplateExpand(&expansion.expansion));
            }
        }
    }

    state
}
