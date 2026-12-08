//! Component instances, topologies and telemetry packets (`Parser.scala`:
//! `connection`, `defComponentInstance`, `defTopology`, `specConnectionGraph`,
//! `specTlmPacketSet` ... `topologyMemberNode`).

use super::super::{Commit, ParseResult, Parser, alt};
use crate::SyntaxKind::{self, *};
use fpp_ast::*;
use fpp_lexer::KeywordKind::{self, *};
use fpp_lexer::TokenKind::*;

use super::P;

impl<'a> Parser<'a> {
    /// `opt(unmatched) ~ connectionPort ~! (rarrow ~>! connectionPort)`
    pub(super) fn connection(&mut self) -> ParseResult<Connection> {
        self.syntax_scope(CONNECTION, |p| {
            /// `node(portInstanceIdentifier) ~! opt(index)`
            fn connection_port(p: &mut P) -> ParseResult<(PortInstanceIdentifier, Option<Expr>)> {
                let port = p.port_instance_identifier()?;
                let index = p.opt(P::index).commit(p)?;
                Ok((port, index))
            }

            let start = p.pos;
            let unmatched = p.opt(|p| p.keyword(Unmatched))?;
            let (from_port, from_index) = p.syntax(CONNECTION_FROM, connection_port)?;
            let (to_port, to_index) = p
                .group(|p| {
                    p.accept(RightArrow)?;
                    p.syntax(CONNECTION_TO, connection_port).commit(p)
                })
                .commit(p)?;
            Ok(Connection {
                node_id: p.plain_node(start),
                is_unmatched: unmatched.is_some(),
                from_port,
                from_index,
                to_port,
                to_index,
            })
        })
    }

    /// ```text
    /// (instance ~>! ident) ~! (colon ~>! node(qualIdent)) ~! (base ~! id ~>! exprNode) ~!
    ///   opt(typeToken ~>! node(literalString)) ~! opt(at ~>! node(literalString)) ~!
    ///   opt(queue ~! size ~>! exprNode) ~! opt(stack ~! size ~>! exprNode) ~!
    ///   opt(priority ~>! exprNode) ~! opt(cpu ~>! exprNode) ~! initSpecSequence
    /// ```
    pub(super) fn def_component_instance(&mut self) -> ParseResult<DefComponentInstance> {
        self.syntax_scope(DEF_COMPONENT_INSTANCE, |p| {
            /// `opt(first ~! size ~>! exprNode)`
            fn opt_size(
                p: &mut P,
                kind: SyntaxKind,
                first: KeywordKind,
            ) -> ParseResult<Option<Expr>> {
                p.opt(|p| {
                    p.syntax(kind, |p| {
                        p.keyword(first)?;
                        p.keyword(Size).commit(p)?;
                        p.expr_node().commit(p)
                    })
                })
            }

            let start = p.pos;
            let name = p.name_after(Instance)?;
            let component = p.after(Colon, P::qual_ident).commit(p)?;
            let base_id = p
                .syntax_scope(BASE_ID, |p| {
                    p.keyword(Base)?;
                    p.keyword(Id).commit(p)?;
                    p.expr_node().commit(p)
                })
                .commit(p)?;
            let impl_type = p
                .opt_clause(COMPONENT_INSTANCE_TYPE, Type, P::literal_string)
                .commit(p)?;
            let file = p
                .opt_clause(COMPONENT_INSTANCE_FILE, At, P::literal_string)
                .commit(p)?;
            let queue_size = opt_size(p, QUEUE_SIZE, Queue).commit(p)?;
            let stack_size = opt_size(p, STACK_SIZE, Stack).commit(p)?;
            let priority = p.opt_clause(PRIORITY, Priority, P::expr_node).commit(p)?;
            let cpu = p.opt_clause(CPU, Cpu, P::expr_node).commit(p)?;
            let init_specs = p
                .opt(|p| {
                    p.list(INIT_SPEC_LIST, LeftCurly, RightCurly, |p| {
                        p.annotated_element_sequence(P::spec_init, Semi)
                    })
                })
                .commit(p)?;
            Ok(DefComponentInstance {
                node_id: p.node(start),
                name,
                component,
                base_id,
                impl_type,
                file,
                queue_size,
                stack_size,
                priority,
                cpu,
                init_specs: init_specs.unwrap_or_default(),
            })
        })
    }

    /// `(telemetry ~> packets) ~>! ident ~! (lbrace ~>! tlmPacketSetMembers <~! rbrace) ~! omitted`
    pub(super) fn spec_tlm_packet_set(&mut self) -> ParseResult<SpecTlmPacketSet> {
        self.syntax_scope(TLM_PACKET_SET, |p| {
            /// `opt(omit ~>! lbrace ~>! elementSequence(node(tlmChannelIdentifier), comma) <~! rbrace)`
            fn omitted(p: &mut P) -> ParseResult<Vec<TlmChannelIdentifier>> {
                let omitted = p.opt(|p| {
                    p.syntax(TLM_PACKET_OMIT, |p| {
                        p.keyword(Omit)?;
                        p.syntax(TLM_PACKET_OMIT_MEMBER_LIST, |p| {
                            p.accept(LeftCurly).commit(p)?;
                            let omitted = p
                                .element_sequence(P::tlm_channel_identifier, Comma)
                                .commit(p)?;
                            p.accept(RightCurly).commit(p)?;
                            Ok(omitted)
                        })
                    })
                })?;
                Ok(omitted.unwrap_or_default())
            }

            let start = p.pos;
            p.keyword(Telemetry)?;
            p.keyword(Packets)?;
            let name = p.name().commit(p)?;
            let members = p
                .list(
                    TLM_PACKET_SET_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::tlm_packet_set_members_production,
                )
                .commit(p)?;
            let omitted = omitted(p).commit(p)?;
            Ok(SpecTlmPacketSet {
                node_id: p.node(start),
                name,
                members,
                omitted,
            })
        })
    }

    /// ```text
    /// opt(deployment) ~ (topology ~>! ident) ~!
    ///   opt(implements ~>! elementSequence(node(qualIdent), comma)) ~!
    ///   (lbrace ~>! topologyMembers <~! rbrace)
    /// ```
    pub(super) fn def_topology(&mut self) -> ParseResult<DefTopology> {
        self.syntax_scope(DEF_TOPOLOGY, |p| {
            let start = p.pos;
            let deployment = p.opt(|p| p.keyword(Deployment))?;
            let name = p.name_after(Topology)?;
            let implements = p
                .opt_clause(IMPLEMENTS_CLAUSE, Implements, |p| {
                    p.element_sequence(P::qual_ident, Comma)
                })
                .commit(p)?;
            let members = p
                .list(
                    TOPOLOGY_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::topology_members_production,
                )
                .commit(p)?;
            Ok(DefTopology {
                node_id: p.node(start),
                is_deployment: deployment.is_some(),
                name,
                members,
                implements: implements.unwrap_or_default(),
            })
        })
    }

    /// `(system ~>! ident) ~! (colon ~>! node(qualIdent))`
    pub(super) fn def_system(&mut self) -> ParseResult<DefSystem> {
        self.syntax_scope(DEF_SYSTEM, |p| {
            let start = p.pos;
            let name = p.name_after(System)?;
            let topology = p.after(Colon, P::qual_ident).commit(p)?;
            Ok(DefSystem {
                node_id: p.node(start),
                name,
                topology,
            })
        })
    }

    pub(super) fn port_instance_identifier(&mut self) -> ParseResult<PortInstanceIdentifier> {
        self.syntax_scope(PORT_INSTANCE_IDENTIFIER, |p| {
            let start = p.pos;
            let (interface_instance, port_name) = p.qualified_member()?;
            Ok(PortInstanceIdentifier {
                node_id: p.node(start),
                interface_instance,
                port_name,
            })
        })
    }

    /// `(instance | importToken) ~>! node(qualIdent)`
    pub(super) fn spec_instance(&mut self) -> ParseResult<SpecInstance> {
        self.syntax_scope(SPEC_INSTANCE, |p| {
            let start = p.pos;
            alt!(p, p.keyword(Instance), p.keyword(Import))?;
            let instance = p.qual_ident().commit(p)?;
            Ok(SpecInstance {
                node_id: p.node(start),
                instance,
            })
        })
    }

    /// `directGraph | patternGraph | failure("connection graph expected")`
    pub(super) fn spec_connection_graph(&mut self) -> ParseResult<TopologyMember> {
        self.scope(|p| {
            /// `(connections ~> ident) ~! (lbrace ~>! elementSequence(connection, comma) <~! rbrace)`
            fn direct_graph(p: &mut P) -> ParseResult<SpecDirectConnectionGraph> {
                let start = p.pos;
                p.keyword(Connections)?;
                let name = p.name()?;
                let connections = p
                    .list(CONNECTION_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                        p.element_sequence(P::connection, Comma)
                    })
                    .commit(p)?;
                Ok(SpecDirectConnectionGraph {
                    node_id: p.node(start),
                    name,
                    connections,
                })
            }

            fn pattern_kind(p: &mut P) -> ParseResult<ConnectionPatternKind> {
                use ConnectionPatternKind as Kind;
                alt!(
                    p,
                    p.keyword(Command).map(|_| Kind::Command),
                    p.keyword(Event).map(|_| Kind::Event),
                    p.keyword(Health).map(|_| Kind::Health),
                    p.keyword(Param).map(|_| Kind::Param),
                    p.keyword(Telemetry).map(|_| Kind::Telemetry),
                    p.keywords(Text, Event).map(|_| Kind::TextEvent),
                    p.keyword(Time).map(|_| Kind::Time),
                )
            }

            /// `patternKind ~ (connections ~! instance ~>! node(qualIdent)) ~! instanceSequence`
            fn pattern_graph(p: &mut P) -> ParseResult<SpecPatternConnectionGraph> {
                let start = p.pos;
                let kind = pattern_kind(p)?;
                p.keyword(Connections)?;
                p.keyword(Instance).commit(p)?;
                let source = p.qual_ident().commit(p)?;
                let targets = p
                    .opt(|p| {
                        p.list(PATTERN_TARGET_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                            p.element_sequence(P::qual_ident, Comma)
                        })
                    })
                    .commit(p)?;
                Ok(SpecPatternConnectionGraph {
                    node_id: p.node(start),
                    kind,
                    source,
                    targets: targets.unwrap_or_default(),
                })
            }

            alt!(
                p,
                p.syntax(SPEC_CONNECTION_GRAPH_DIRECT, direct_graph)
                    .map(TopologyMember::SpecDirectConnectionGraph),
                p.syntax(SPEC_CONNECTION_GRAPH_PATTERN, pattern_graph)
                    .map(TopologyMember::SpecPatternConnectionGraph),
                p.failure("connection graph expected"),
            )
        })
    }

    /// `(phase ~>! exprNode) ~! literalString`
    pub(super) fn spec_init(&mut self) -> ParseResult<SpecInit> {
        self.syntax_scope(SPEC_INIT, |p| {
            let start = p.pos;
            p.keyword(Phase)?;
            let phase = p.expr_node().commit(p)?;
            let code = p.literal_string_plain().commit(p)?;
            Ok(SpecInit {
                node_id: p.node(start),
                phase,
                code,
            })
        })
    }

    /// ```text
    /// packet ~>! ident ~! opt(id ~>! exprNode) ~! (group ~>! exprNode) ~!
    ///   (lbrace ~>! tlmPacketMembers <~! rbrace)
    /// ```
    pub(super) fn spec_tlm_packet(&mut self) -> ParseResult<SpecTlmPacket> {
        self.syntax_scope(SPEC_TLM_PACKET, |p| {
            let start = p.pos;
            let name = p.name_after(Packet)?;
            let id = p.opt_clause(ID, Id, P::expr_node).commit(p)?;
            let group = p
                .syntax_scope(GROUP, |p| {
                    p.keyword(Group)?;
                    p.expr_node().commit(p)
                })
                .commit(p)?;
            let members = p
                .list(
                    TLM_PACKET_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::tlm_packet_members_production,
                )
                .commit(p)?;
            Ok(SpecTlmPacket {
                node_id: p.node(start),
                name,
                id,
                group,
                members,
            })
        })
    }

    /// `port ~>! ident ~! (equals ~>! node(portInstanceIdentifier))`
    pub(super) fn spec_top_port(&mut self) -> ParseResult<SpecTopPort> {
        self.syntax_scope(SPEC_TOP_PORT, |p| {
            let start = p.pos;
            let name = p.name_after(Port)?;
            let underlying_port = p.after(Equals, P::port_instance_identifier).commit(p)?;
            Ok(SpecTopPort {
                node_id: p.node(start),
                name,
                underlying_port,
            })
        })
    }

    pub(super) fn tlm_channel_identifier(&mut self) -> ParseResult<TlmChannelIdentifier> {
        self.syntax_scope(TLM_CHANNEL_IDENTIFIER, |p| {
            let start = p.pos;
            let (component_instance, channel_name) = p.qualified_member()?;
            Ok(TlmChannelIdentifier {
                node_id: p.node(start),
                component_instance,
                channel_name,
            })
        })
    }

    pub(super) fn tlm_packet_set_member_node(&mut self) -> ParseResult<TlmPacketSetMember> {
        self.scope(|p| {
            alt!(
                p,
                p.spec_include().map(TlmPacketSetMember::SpecInclude),
                p.spec_tlm_packet().map(TlmPacketSetMember::SpecTlmPacket),
                p.failure("telemetry packet set member expected"),
            )
        })
    }

    pub(in crate::parser) fn tlm_packet_set_members_production(
        &mut self,
    ) -> ParseResult<Vec<TlmPacketSetMember>> {
        self.scope(|p| p.annotated_element_sequence(P::tlm_packet_set_member_node, Comma))
    }

    pub(super) fn tlm_packet_member(&mut self) -> ParseResult<TlmPacketMember> {
        self.scope(|p| {
            alt!(
                p,
                p.spec_include().map(TlmPacketMember::SpecInclude),
                p.tlm_channel_identifier()
                    .map(TlmPacketMember::TlmChannelIdentifier),
                p.failure("telemetry packet member expected"),
            )
        })
    }

    pub(in crate::parser) fn tlm_packet_members_production(
        &mut self,
    ) -> ParseResult<Vec<TlmPacketMember>> {
        self.scope(|p| p.element_sequence(P::tlm_packet_member, Comma))
    }

    pub(super) fn topology_member_node(&mut self) -> ParseResult<TopologyMember> {
        self.scope(|p| {
            use TopologyMember::*;
            alt!(
                p,
                p.spec_instance().map(SpecInstance),
                p.spec_connection_graph(),
                p.spec_include().map(SpecInclude),
                p.spec_top_port().map(SpecTopPort),
                p.spec_tlm_packet_set().map(SpecTlmPacketSet),
                p.failure("topology member expected"),
            )
        })
    }

    pub(in crate::parser) fn topology_members_production(
        &mut self,
    ) -> ParseResult<Vec<TopologyMember>> {
        self.scope(|p| p.annotated_element_sequence(P::topology_member_node, Semi))
    }
}
