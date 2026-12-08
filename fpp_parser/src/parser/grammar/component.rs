//! The members of a component (`Parser.scala`: `componentKind`,
//! `componentMemberNode`, `defComponent`, `queueFull`, `specCommand` ...
//! `specTlmChannel`).

use super::super::{Commit, ParseResult, Parser, alt};
use crate::SyntaxKind::{self, *};
use fpp_ast::*;
use fpp_lexer::KeywordKind::{self, *};
use fpp_lexer::TokenKind::*;

use super::P;

impl<'a> Parser<'a> {
    pub(super) fn component_kind(&mut self) -> ParseResult<ComponentKind> {
        self.scope(|p| {
            alt!(
                p,
                p.keyword(Active).map(|_| ComponentKind::Active),
                p.keyword(Passive).map(|_| ComponentKind::Passive),
                p.keyword(Queued).map(|_| ComponentKind::Queued),
                p.failure("component kind expected"),
            )
        })
    }

    pub(super) fn component_member_node(&mut self) -> ParseResult<ComponentMember> {
        self.scope(|p| {
            use ComponentMember::*;
            alt!(
                p,
                p.def_alias_type().map(DefAliasType),
                p.def_abs_type().map(DefAbsType),
                p.def_array().map(DefArray),
                p.def_constant().map(DefConstant),
                p.def_enum().map(DefEnum),
                p.def_state_machine().map(DefStateMachine),
                p.def_struct().map(DefStruct),
                p.spec_command().map(SpecCommand),
                p.spec_container().map(SpecContainer),
                p.spec_event().map(SpecEvent),
                p.spec_include().map(SpecInclude),
                p.spec_internal_port().map(SpecInternalPort),
                p.spec_port_instance().map(SpecPortInstance),
                p.spec_port_matching().map(SpecPortMatching),
                p.spec_param().map(SpecParam),
                p.spec_record().map(SpecRecord),
                p.spec_state_machine_instance()
                    .map(SpecStateMachineInstance),
                p.spec_tlm_channel().map(SpecTlmChannel),
                p.spec_import().map(SpecInterfaceImport),
                p.failure("component member expected"),
            )
        })
    }

    pub(in crate::parser) fn component_members_production(
        &mut self,
    ) -> ParseResult<Vec<ComponentMember>> {
        self.scope(|p| p.annotated_element_sequence(P::component_member_node, Semi))
    }

    /// `componentKind ~! (component ~>! ident) ~! (lbrace ~>! componentMembers <~! rbrace)`
    pub(super) fn def_component(&mut self) -> ParseResult<DefComponent> {
        self.syntax_scope(DEF_COMPONENT, |p| {
            let start = p.pos;
            let kind = p.component_kind()?;
            let name = p.name_after(Component).commit(p)?;
            let members = p
                .list(
                    COMPONENT_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::component_members_production,
                )
                .commit(p)?;
            Ok(DefComponent {
                node_id: p.node(start),
                kind,
                name,
                members,
            })
        })
    }

    pub(super) fn queue_full(&mut self) -> ParseResult<QueueFull> {
        self.scope(|p| {
            alt!(
                p,
                p.keyword(Assert).map(|_| QueueFull::Assert),
                p.keyword(Block).map(|_| QueueFull::Block),
                p.keyword(Drop).map(|_| QueueFull::Drop),
                p.keyword(Hook).map(|_| QueueFull::Hook),
                p.failure("queue full expected"),
            )
        })
    }

    /// `node(queueFull)`
    pub(super) fn queue_full_node(&mut self) -> ParseResult<QueueFullSpecifier> {
        self.syntax_scope(QUEUE_FULL, |p| {
            let start = p.pos;
            let kind = p.queue_full()?;
            Ok(QueueFullSpecifier {
                node_id: p.node(start),
                kind,
            })
        })
    }

    /// `async | guarded | sync`
    pub(super) fn input_port_kind(&mut self) -> ParseResult<InputPortKind> {
        self.scope(|p| {
            alt!(
                p,
                p.keyword(Async).map(|_| InputPortKind::Async),
                p.keyword(Guarded).map(|_| InputPortKind::Guarded),
                p.keyword(Sync).map(|_| InputPortKind::Sync),
            )
        })
    }

    /// ```text
    /// kind ~ (command ~> ident) ~! formalParamList ~! opt(opcode ~>! exprNode) ~!
    ///   opt(priority ~>! exprNode) ~! opt(node(queueFull))
    /// ```
    pub(super) fn spec_command(&mut self) -> ParseResult<SpecCommand> {
        self.syntax_scope(SPEC_COMMAND, |p| {
            let start = p.pos;
            let kind = alt!(p, p.input_port_kind(), p.failure("command kind expected"),)?;
            p.keyword(Command)?;
            let name = p.name()?;
            let params = p.formal_param_list().commit(p)?;
            let opcode = p.opt_clause(OPCODE, Opcode, P::expr_node).commit(p)?;
            let priority = p.opt_clause(PRIORITY, Priority, P::expr_node).commit(p)?;
            let queue_full = p.opt(P::queue_full_node).commit(p)?;
            Ok(SpecCommand {
                node_id: p.node(start),
                kind,
                name,
                params,
                opcode,
                priority,
                queue_full,
            })
        })
    }

    /// ```text
    /// ((product ~ container) ~>! ident) ~! opt(id ~>! exprNode) ~!
    ///   opt((default ~ priority) ~>! exprNode)
    /// ```
    pub(super) fn spec_container(&mut self) -> ParseResult<SpecContainer> {
        self.syntax_scope(SPEC_CONTAINER, |p| {
            let start = p.pos;
            p.keywords(Product, Container)?;
            let name = p.name().commit(p)?;
            let id = p.opt_clause(ID, Id, P::expr_node).commit(p)?;
            let default_priority = p
                .opt(|p| {
                    p.keywords(Default, Priority)?;
                    p.syntax(DEFAULT_PRIORITY, P::expr_node).commit(p)
                })
                .commit(p)?;
            Ok(SpecContainer {
                node_id: p.node(start),
                name,
                id,
                default_priority,
            })
        })
    }

    /// ```text
    /// (event ~> ident) ~! formalParamList ~! (severity ~>! severityLevel) ~!
    ///   opt(id ~>! exprNode) ~! (format ~>! node(literalString)) ~! opt(node(throttleClause))
    /// ```
    pub(super) fn spec_event(&mut self) -> ParseResult<SpecEvent> {
        self.syntax_scope(SPEC_EVENT, |p| {
            fn severity_level(p: &mut P) -> ParseResult<EventSeverity> {
                use EventSeverity::*;
                alt!(
                    p,
                    p.keywords(Activity, High).map(|_| ActivityHigh),
                    p.keywords(Activity, Low).map(|_| ActivityLow),
                    p.keyword(KeywordKind::Command).map(|_| Command),
                    p.keyword(KeywordKind::Diagnostic).map(|_| Diagnostic),
                    p.keyword(KeywordKind::Fatal).map(|_| Fatal),
                    p.keywords(Warning, High).map(|_| WarningHigh),
                    p.keywords(Warning, Low).map(|_| WarningLow),
                    p.failure("severity level expected"),
                )
            }

            /// `(throttle ~>! exprNode) ~! opt(every ~>! exprNode)`
            fn throttle_clause(p: &mut P) -> ParseResult<EventThrottle> {
                p.syntax(EVENT_THROTTLE, |p| {
                    let start = p.pos;
                    p.keyword(Throttle)?;
                    let count = p.expr_node().commit(p)?;
                    let every = p.opt_clause(EVERY, Every, P::expr_node).commit(p)?;
                    Ok(EventThrottle {
                        node_id: p.node(start),
                        count,
                        every,
                    })
                })
            }

            let start = p.pos;
            p.keyword(Event)?;
            let name = p.name()?;
            let params = p.formal_param_list().commit(p)?;
            let severity = p
                .syntax_scope(EVENT_SEVERITY, |p| {
                    p.keyword(Severity)?;
                    severity_level(p).commit(p)
                })
                .commit(p)?;
            let id = p.opt_clause(ID, Id, P::expr_node).commit(p)?;
            let format = p
                .syntax_scope(FORMAT, |p| {
                    p.keyword(Format)?;
                    p.literal_string().commit(p)
                })
                .commit(p)?;
            let throttle = p.opt(throttle_clause).commit(p)?;
            Ok(SpecEvent {
                node_id: p.node(start),
                name,
                params,
                severity,
                id,
                format,
                throttle,
            })
        })
    }

    /// ```text
    /// (internal ~! port ~>! ident) ~! formalParamList ~! opt(priority ~>! exprNode) ~!
    ///   opt(queueFull)
    /// ```
    pub(super) fn spec_internal_port(&mut self) -> ParseResult<SpecInternalPort> {
        self.syntax_scope(SPEC_PORT_INSTANCE_INTERNAL, |p| {
            let start = p.pos;
            p.keyword(Internal)?;
            p.keyword(Port).commit(p)?;
            let name = p.name().commit(p)?;
            let params = p.formal_param_list().commit(p)?;
            let priority = p.opt_clause(PRIORITY, Priority, P::expr_node).commit(p)?;
            let queue_full = p.opt(|p| p.syntax(QUEUE_FULL, P::queue_full)).commit(p)?;
            Ok(SpecInternalPort {
                node_id: p.node(start),
                name,
                params,
                priority,
                queue_full,
            })
        })
    }

    /// ```text
    /// opt(external) ~ (param ~>! ident) ~ (colon ~>! node(typeName)) ~!
    ///   opt(default ~>! exprNode) ~! opt(id ~>! exprNode) ~!
    ///   opt(set ~! opcode ~>! exprNode) ~! opt(save ~! opcode ~>! exprNode)
    /// ```
    pub(super) fn spec_param(&mut self) -> ParseResult<SpecParam> {
        self.syntax_scope(SPEC_PARAM, |p| {
            /// `opt(first ~! opcode ~>! exprNode)`
            fn opt_opcode(
                p: &mut P,
                kind: SyntaxKind,
                first: KeywordKind,
            ) -> ParseResult<Option<Expr>> {
                p.opt(|p| {
                    p.keyword(first)?;
                    p.keyword(Opcode).commit(p)?;
                    p.syntax(kind, P::expr_node).commit(p)
                })
            }

            let start = p.pos;
            let external = p.opt(|p| p.keyword(External))?;
            let name = p.name_after(Param)?;
            let type_name = p.after(Colon, P::type_name)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node).commit(p)?;
            let id = p.opt_clause(ID, Id, P::expr_node).commit(p)?;
            let set_opcode = opt_opcode(p, SET_OPCODE, Set).commit(p)?;
            let save_opcode = opt_opcode(p, SAVE_OPCODE, Save).commit(p)?;
            Ok(SpecParam {
                node_id: p.node(start),
                name,
                type_name,
                default,
                id,
                set_opcode,
                save_opcode,
                is_external: external.is_some(),
            })
        })
    }

    /// `general | special`
    pub(super) fn spec_port_instance(&mut self) -> ParseResult<SpecPortInstance> {
        self.scope(|p| {
            fn general_kind(p: &mut P) -> ParseResult<GeneralPortInstanceKind> {
                use GeneralPortInstanceKind as Kind;
                alt!(
                    p,
                    p.keywords(Async, Input)
                        .map(|_| Kind::Input(InputPortKind::Async)),
                    p.keywords(Guarded, Input)
                        .map(|_| Kind::Input(InputPortKind::Guarded)),
                    p.keyword(Output).map(|_| Kind::Output),
                    p.keywords(Sync, Input)
                        .map(|_| Kind::Input(InputPortKind::Sync)),
                )
            }

            fn instance_type(p: &mut P) -> ParseResult<Option<QualIdent>> {
                alt!(
                    p,
                    p.qual_ident().map(Some),
                    p.keyword(Serial).map(|_| None),
                    p.failure("port type expected"),
                )
            }

            fn special_kind(p: &mut P) -> ParseResult<SpecialPortInstanceKind> {
                use SpecialPortInstanceKind::*;
                alt!(
                    p,
                    p.keywords(Command, Recv).map(|_| CommandRecv),
                    p.keywords(Command, Reg).map(|_| CommandReg),
                    p.keywords(Command, Resp).map(|_| CommandResp),
                    p.keyword(KeywordKind::Event).map(|_| Event),
                    p.keywords(Param, Get).map(|_| ParamGet),
                    p.keywords(Param, Set).map(|_| ParamSet),
                    p.keywords(Product, Get).map(|_| ProductGet),
                    p.keywords(Product, Recv).map(|_| ProductRecv),
                    p.keywords(Product, Request).map(|_| ProductRequest),
                    p.keywords(Product, Send).map(|_| ProductSend),
                    p.keyword(KeywordKind::Telemetry).map(|_| Telemetry),
                    p.keywords(Text, KeywordKind::Event).map(|_| TextEvent),
                    p.keywords(Time, Get).map(|_| TimeGet),
                )
            }

            /// ```text
            /// generalKind ~! (port ~>! ident) ~! (colon ~>! opt(index)) ~! instanceType ~!
            ///   opt(priority ~>! exprNode) ~! opt(node(queueFull))
            /// ```
            fn general(p: &mut P) -> ParseResult<SpecGeneralPortInstance> {
                let start = p.pos;
                let kind = general_kind(p)?;
                let name = p.name_after(Port).commit(p)?;
                let size = p.after(Colon, |p| p.opt(P::index)).commit(p)?;
                let port = instance_type(p).commit(p)?;
                let priority = p.opt_clause(PRIORITY, Priority, P::expr_node).commit(p)?;
                let queue_full = p.opt(P::queue_full_node).commit(p)?;
                Ok(SpecGeneralPortInstance {
                    node_id: p.node(start),
                    kind,
                    name,
                    size,
                    port,
                    priority,
                    queue_full,
                })
            }

            /// ```text
            /// opt(specialInputKind) ~ specialKind ~ (port ~>! ident) ~!
            ///   opt(priority ~>! exprNode) ~! opt(node(queueFull))
            /// ```
            fn special(p: &mut P) -> ParseResult<SpecSpecialPortInstance> {
                let start = p.pos;
                let input_kind = p.opt(P::input_port_kind)?;
                let kind = special_kind(p)?;
                let name = p.name_after(Port)?;
                let priority = p.opt_clause(PRIORITY, Priority, P::expr_node).commit(p)?;
                let queue_full = p.opt(P::queue_full_node).commit(p)?;
                Ok(SpecSpecialPortInstance {
                    node_id: p.node(start),
                    input_kind,
                    kind,
                    name,
                    priority,
                    queue_full,
                })
            }

            alt!(
                p,
                p.syntax(SPEC_PORT_INSTANCE_GENERAL, general)
                    .map(SpecPortInstance::General),
                p.syntax(SPEC_PORT_INSTANCE_SPECIAL, special)
                    .map(SpecPortInstance::Special),
            )
        })
    }

    /// `fppMatch ~>! node(ident) ~! (fppWith ~>! node(ident))`
    pub(super) fn spec_port_matching(&mut self) -> ParseResult<SpecPortMatching> {
        self.syntax_scope(MATCH_KW, |p| {
            let start = p.pos;
            p.keyword(Match)?;
            let port1 = p.syntax(NAME_REF, P::ident).commit(p)?;
            let port2 = p
                .group(|p| {
                    p.keyword(With)?;
                    p.syntax(NAME_REF, P::ident).commit(p)
                })
                .commit(p)?;
            Ok(SpecPortMatching {
                node_id: p.node(start),
                port1,
                port2,
            })
        })
    }

    /// ```text
    /// ((product ~ record) ~>! ident) ~! (colon ~>! node(typeName)) ~! opt(array) ~!
    ///   opt(id ~>! exprNode)
    /// ```
    pub(super) fn spec_record(&mut self) -> ParseResult<SpecRecord> {
        self.syntax_scope(SPEC_RECORD, |p| {
            let start = p.pos;
            p.keywords(Product, Record)?;
            let name = p.name().commit(p)?;
            let record_type = p.after(Colon, P::type_name).commit(p)?;
            let array = p.opt(|p| p.keyword(Array)).commit(p)?;
            let id = p.opt_clause(ID, Id, P::expr_node).commit(p)?;
            Ok(SpecRecord {
                node_id: p.node(start),
                name,
                record_type,
                is_array: array.is_some(),
                id,
            })
        })
    }

    /// ```text
    /// state ~> machine ~> (instance ~>! ident) ~! (colon ~>! node(qualIdent)) ~!
    ///   opt(priority ~>! exprNode) ~! opt(queueFull)
    /// ```
    pub(super) fn spec_state_machine_instance(&mut self) -> ParseResult<SpecStateMachineInstance> {
        self.syntax_scope(SPEC_STATE_MACHINE_INSTANCE, |p| {
            let start = p.pos;
            p.keywords(State, Machine)?;
            let name = p.name_after(Instance)?;
            let state_machine = p.after(Colon, P::qual_ident).commit(p)?;
            let priority = p.opt_clause(PRIORITY, Priority, P::expr_node).commit(p)?;
            let queue_full = p.opt(|p| p.syntax(QUEUE_FULL, P::queue_full)).commit(p)?;
            Ok(SpecStateMachineInstance {
                node_id: p.node(start),
                name,
                state_machine,
                priority,
                queue_full,
            })
        })
    }

    /// ```text
    /// (telemetry ~> ident) ~! (colon ~>! node(typeName)) ~! opt(id ~>! exprNode) ~!
    ///   opt(update ~>! updateSetting) ~! opt(format ~>! node(literalString)) ~!
    ///   limitSequence(low) ~! limitSequence(high)
    /// ```
    pub(super) fn spec_tlm_channel(&mut self) -> ParseResult<SpecTlmChannel> {
        self.syntax_scope(SPEC_TELEMETRY, |p| {
            fn update_setting(p: &mut P) -> ParseResult<TlmChannelUpdate> {
                alt!(
                    p,
                    p.keyword(Always).map(|_| TlmChannelUpdate::Always),
                    p.group(|p| {
                        p.keyword(On)?;
                        p.keyword(Change).commit(p)
                    })
                    .map(|_| TlmChannelUpdate::OnChange),
                    p.failure("update kind expected"),
                )
            }

            /// `node(kind) ~! exprNode`
            fn limit(p: &mut P) -> ParseResult<TlmChannelLimit> {
                let start = p.pos;
                let kind = alt!(
                    p,
                    p.keyword(Orange).map(|_| TlmChannelLimitKind::Orange),
                    p.keyword(Red).map(|_| TlmChannelLimitKind::Red),
                    p.keyword(Yellow).map(|_| TlmChannelLimitKind::Yellow),
                )?;
                // The reference creates the node of the kind before it parses
                // the value; the node here stands for the whole limit
                let node_id = p.node(start);
                let value = p.expr_node().commit(p)?;
                fpp_core::Node::relocate(&node_id, p.span_from(start));
                Ok(TlmChannelLimit {
                    node_id,
                    kind,
                    value,
                })
            }

            /// A limit: a node of the lossless syntax tree
            fn limit_node(p: &mut P) -> ParseResult<TlmChannelLimit> {
                p.syntax(LIMIT, limit)
            }

            /// `opt(first ~! lbrace ~>! elementSequence(limit, comma) <~! rbrace)`
            fn limit_sequence(p: &mut P, first: KeywordKind) -> ParseResult<Vec<TlmChannelLimit>> {
                let limits = p.opt(|p| {
                    p.keyword(first)?;
                    p.syntax(LIMIT_SEQUENCE, |p| {
                        p.accept(LeftCurly).commit(p)?;
                        let limits = p.element_sequence(limit_node, Comma).commit(p)?;
                        p.accept(RightCurly).commit(p)?;
                        Ok(limits)
                    })
                })?;
                Ok(limits.unwrap_or_default())
            }

            let start = p.pos;
            p.keyword(Telemetry)?;
            let name = p.name()?;
            let type_name = p.after(Colon, P::type_name).commit(p)?;
            let id = p.opt_clause(ID, Id, P::expr_node).commit(p)?;
            let update = p.opt_after_keyword(Update, update_setting).commit(p)?;
            let format = p.opt_clause(FORMAT, Format, P::literal_string).commit(p)?;
            let low = limit_sequence(p, Low).commit(p)?;
            let high = limit_sequence(p, High).commit(p)?;
            Ok(SpecTlmChannel {
                node_id: p.node(start),
                name,
                type_name,
                id,
                update,
                format,
                low,
                high,
            })
        })
    }
}
