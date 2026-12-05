//! The productions of the grammar, in the order of `syntax/Parser.scala`.
//!
//! Each production is a method named after its Scala production; a local
//! definition of a Scala production is a nested function. The Scala
//! production is quoted where its structure is not obvious from the code.
//! `p ~! q` commits to `q`, so every `.commit(self)` here stands for a `!`
//! in the Scala production.

use super::{Commit, MAX_DEFINITION_NESTING, MAX_EXPRESSION_NESTING, ParseResult, Parser, alt};
use crate::SyntaxKind::{self, *};
use crate::token::Token;
use fpp_ast::*;
use fpp_core::{BytePos, Span};
use fpp_lexer::KeywordKind::{self, *};
use fpp_lexer::TokenKind::{self, *};

type P<'a> = Parser<'a>;

impl<'a> Parser<'a> {
    fn component_kind(&mut self) -> ParseResult<ComponentKind> {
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

    fn component_member_node(&mut self) -> ParseResult<ComponentMember> {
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

    pub(super) fn component_members_production(&mut self) -> ParseResult<Vec<ComponentMember>> {
        self.scope(|p| p.annotated_element_sequence(P::component_member_node, Semi))
    }

    /// `opt(unmatched) ~ connectionPort ~! (rarrow ~>! connectionPort)`
    fn connection(&mut self) -> ParseResult<Connection> {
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

    /// `opt(dictionary) ~ (typeToken ~> ident) ~ (equals ~> node(typeName))`
    fn def_alias_type(&mut self) -> ParseResult<DefAliasType> {
        self.syntax_scope(DEF_ALIAS_TYPE, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            p.keyword(Type)?;
            let name = p.name()?;
            p.accept(Equals)?;
            let type_name = p.type_name()?;
            Ok(DefAliasType {
                node_id: p.node(start),
                name,
                type_name,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    fn def_abs_type(&mut self) -> ParseResult<DefAbsType> {
        self.syntax_scope(DEF_ABSTRACT_TYPE, |p| {
            let start = p.pos;
            p.keyword(Type)?;
            let name = p.name()?;
            Ok(DefAbsType {
                node_id: p.node(start),
                name,
            })
        })
    }

    /// `(keyword ~> ident) ~! opt(colon ~>! node(typeName))`: the name and
    /// the optional type of an action, a guard or a signal
    fn name_and_opt_type(&mut self, keyword: KeywordKind) -> ParseResult<(Name, Option<TypeName>)> {
        self.scope(|p| {
            p.keyword(keyword)?;
            let name = p.name()?;
            let type_name = p.opt_after(Colon, P::type_name).commit(p)?;
            Ok((name, type_name))
        })
    }

    fn def_action(&mut self) -> ParseResult<DefAction> {
        self.syntax_scope(DEF_ACTION, |p| {
            let start = p.pos;
            let (name, type_name) = p.name_and_opt_type(Action)?;
            Ok(DefAction {
                node_id: p.node(start),
                name,
                type_name,
            })
        })
    }

    /// ```text
    /// opt(dictionary) ~ (array ~>! ident <~! equals) ~! index ~! node(typeName) ~!
    ///   opt(default ~>! exprNode) ~! opt(format ~>! node(literalString))
    /// ```
    fn def_array(&mut self) -> ParseResult<DefArray> {
        self.syntax_scope(DEF_ARRAY, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            p.keyword(Array)?;
            let name = p.name().commit(p)?;
            p.accept(Equals).commit(p)?;
            let size = p.index().commit(p)?;
            let elt_type = p.type_name().commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node).commit(p)?;
            let format = p.opt_clause(FORMAT, Format, P::literal_string).commit(p)?;
            Ok(DefArray {
                node_id: p.node(start),
                name,
                size,
                elt_type,
                default,
                format,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    /// ```text
    /// (choice ~> ident) ~! (lbrace ~> ifToken ~> node(ident)) ~! node(transitionExpr) ~!
    ///   (elseToken ~> node(transitionExpr)) <~! rbrace
    /// ```
    fn def_choice(&mut self) -> ParseResult<DefChoice> {
        self.syntax_scope(DEF_CHOICE, |p| {
            let start = p.pos;
            p.keyword(Choice)?;
            let name = p.name()?;
            let guard = p
                .group(|p| {
                    p.accept(LeftCurly)?;
                    p.keyword(If)?;
                    p.syntax(NAME_REF, P::ident)
                })
                .commit(p)?;
            let if_transition = p.syntax(THEN_CLAUSE, P::transition_expr).commit(p)?;
            let else_transition = p
                .group(|p| {
                    p.keyword(Else)?;
                    p.syntax(ELSE_CLAUSE, P::transition_expr)
                })
                .commit(p)?;
            p.accept(RightCurly).commit(p)?;
            Ok(DefChoice {
                node_id: p.node(start),
                name,
                guard,
                if_transition,
                else_transition,
            })
        })
    }

    /// `componentKind ~! (component ~>! ident) ~! (lbrace ~>! componentMembers <~! rbrace)`
    fn def_component(&mut self) -> ParseResult<DefComponent> {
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

    /// ```text
    /// (instance ~>! ident) ~! (colon ~>! node(qualIdent)) ~! (base ~! id ~>! exprNode) ~!
    ///   opt(typeToken ~>! node(literalString)) ~! opt(at ~>! node(literalString)) ~!
    ///   opt(queue ~! size ~>! exprNode) ~! opt(stack ~! size ~>! exprNode) ~!
    ///   opt(priority ~>! exprNode) ~! opt(cpu ~>! exprNode) ~! initSpecSequence
    /// ```
    fn def_component_instance(&mut self) -> ParseResult<DefComponentInstance> {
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

    fn interface_member_node(&mut self) -> ParseResult<InterfaceMember> {
        self.scope(|p| {
            alt!(
                p,
                p.spec_port_instance()
                    .map(InterfaceMember::SpecPortInstance),
                p.spec_import().map(InterfaceMember::SpecInterfaceImport),
                p.failure("component member expected"),
            )
        })
    }

    fn interface_members(&mut self) -> ParseResult<Vec<InterfaceMember>> {
        self.scope(|p| p.annotated_element_sequence(P::interface_member_node, Semi))
    }

    /// `(interface ~>! ident) ~! (lbrace ~>! interfaceMembers <~! rbrace)`
    fn def_interface(&mut self) -> ParseResult<DefInterface> {
        self.syntax_scope(DEF_INTERFACE, |p| {
            let start = p.pos;
            let name = p.name_after(Interface)?;
            let members = p
                .list(
                    INTERFACE_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::interface_members,
                )
                .commit(p)?;
            Ok(DefInterface {
                node_id: p.node(start),
                name,
                members,
            })
        })
    }

    /// `opt(dictionary) ~ (constant ~>! ident) ~! (equals ~>! exprNode)`
    fn def_constant(&mut self) -> ParseResult<DefConstant> {
        self.syntax_scope(DEF_CONSTANT, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            let name = p.name_after(Constant)?;
            let value = p.after(Equals, P::expr_node).commit(p)?;
            Ok(DefConstant {
                node_id: p.node(start),
                name,
                value,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    /// ```text
    /// opt(dictionary) ~ (enumeration ~>! ident) ~! opt(colon ~>! node(typeName)) ~!
    ///   (lbrace ~>! constants <~! rbrace) ~! opt(default ~>! exprNode)
    /// ```
    fn def_enum(&mut self) -> ParseResult<DefEnum> {
        self.syntax_scope(DEF_ENUM, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            let name = p.name_after(Enum)?;
            let type_name = p.opt_after(Colon, P::type_name).commit(p)?;
            let constants = p
                .list(ENUM_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                    p.annotated_element_sequence(P::def_enum_constant, Comma)
                })
                .commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node).commit(p)?;
            Ok(DefEnum {
                node_id: p.node(start),
                name,
                type_name,
                constants,
                default,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    /// `ident ~! opt(equals ~>! exprNode)`
    fn def_enum_constant(&mut self) -> ParseResult<DefEnumConstant> {
        self.syntax_scope(DEF_ENUM_CONSTANT, |p| {
            let start = p.pos;
            let name = p.name()?;
            let value = p.opt_after(Equals, P::expr_node).commit(p)?;
            Ok(DefEnumConstant {
                node_id: p.node(start),
                name,
                value,
            })
        })
    }

    fn def_guard(&mut self) -> ParseResult<DefGuard> {
        self.syntax_scope(DEF_GUARD, |p| {
            let start = p.pos;
            let (name, type_name) = p.name_and_opt_type(Guard)?;
            Ok(DefGuard {
                node_id: p.node(start),
                name,
                type_name,
            })
        })
    }

    /// `(module ~>! ident) ~! (lbrace ~>! moduleMembers <~! rbrace)`
    fn def_module(&mut self) -> ParseResult<DefModule> {
        self.syntax_scope(DEF_MODULE, |p| {
            let start = p.pos;
            let name = p.name_after(Module)?;
            let members = p
                .list(
                    MODULE_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::module_members_production,
                )
                .commit(p)?;
            Ok(DefModule {
                node_id: p.node(start),
                name,
                members,
            })
        })
    }

    /// `(port ~>! ident) ~! formalParamList ~! opt(rarrow ~>! node(typeName))`
    fn def_port(&mut self) -> ParseResult<DefPort> {
        self.syntax_scope(DEF_PORT, |p| {
            let start = p.pos;
            let name = p.name_after(Port)?;
            let params = p.formal_param_list().commit(p)?;
            let return_type = p.opt_after(RightArrow, P::type_name).commit(p)?;
            Ok(DefPort {
                node_id: p.node(start),
                name,
                params,
                return_type,
            })
        })
    }

    fn def_signal(&mut self) -> ParseResult<DefSignal> {
        self.syntax_scope(DEF_SIGNAL, |p| {
            let start = p.pos;
            let (name, type_name) = p.name_and_opt_type(Signal)?;
            Ok(DefSignal {
                node_id: p.node(start),
                name,
                type_name,
            })
        })
    }

    /// `state ~> ident ~! opt(lbrace ~>! stateMembers <~! rbrace)`
    fn def_state(&mut self) -> ParseResult<DefState> {
        self.syntax_scope(DEF_STATE, |p| {
            let start = p.pos;
            p.keyword(State)?;
            let name = p.name()?;
            let members = p
                .opt(|p| {
                    p.list(
                        STATE_MEMBER_LIST,
                        LeftCurly,
                        RightCurly,
                        P::state_members_production,
                    )
                })
                .commit(p)?;
            Ok(DefState {
                node_id: p.node(start),
                name,
                members: members.unwrap_or_default(),
            })
        })
    }

    /// `state ~> (machine ~> ident) ~! opt(lbrace ~>! stateMachineMembers <~! rbrace)`
    fn def_state_machine(&mut self) -> ParseResult<DefStateMachine> {
        self.syntax_scope(DEF_STATE_MACHINE, |p| {
            let start = p.pos;
            p.keyword(State)?;
            p.keyword(Machine)?;
            let name = p.name()?;
            let members = p
                .opt(|p| {
                    p.list(
                        STATE_MACHINE_MEMBER_LIST,
                        LeftCurly,
                        RightCurly,
                        P::state_machine_members_production,
                    )
                })
                .commit(p)?;
            Ok(DefStateMachine {
                node_id: p.node(start),
                name,
                members,
            })
        })
    }

    /// ```text
    /// opt(dictionary) ~ (struct ~>! ident) ~! (lbrace ~>! members <~! rbrace) ~!
    ///   opt(default ~>! exprNode)
    /// ```
    fn def_struct(&mut self) -> ParseResult<DefStruct> {
        self.syntax_scope(DEF_STRUCT, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            let name = p.name_after(Struct)?;
            let members = p
                .list(STRUCT_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                    p.annotated_element_sequence(P::struct_type_member, Comma)
                })
                .commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node).commit(p)?;
            Ok(DefStruct {
                node_id: p.node(start),
                name,
                members,
                default,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    /// `(telemetry ~> packets) ~>! ident ~! (lbrace ~>! tlmPacketSetMembers <~! rbrace) ~! omitted`
    fn spec_tlm_packet_set(&mut self) -> ParseResult<SpecTlmPacketSet> {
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
    fn def_topology(&mut self) -> ParseResult<DefTopology> {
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
    fn def_system(&mut self) -> ParseResult<DefSystem> {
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

    /// `doToken ~>! lbrace ~>! elementSequence(node(ident), comma) <~! rbrace`
    fn do_expr(&mut self) -> ParseResult<DoExpr> {
        self.syntax_scope(DO_EXPR, |p| {
            let start = p.pos;
            p.keyword(Do)?;
            let actions = p.syntax(DO_EXPR_MEMBER_LIST, |p| {
                p.accept(LeftCurly).commit(p)?;
                let actions = p
                    .element_sequence(|p| p.syntax(NAME_REF, P::ident), Comma)
                    .commit(p)?;
                p.accept(RightCurly).commit(p)?;
                Ok(actions)
            })?;
            Ok(DoExpr {
                node_id: p.plain_node(start),
                actions,
            })
        })
    }

    /// `shiftOperand ~ rep((lshift | rshift) ~! shiftOperand)`
    pub(super) fn expr_node(&mut self) -> ParseResult<Expr> {
        self.syntax_scope(EXPR, |p| {
            /// `addSubOperand ~ rep((plus | minus) ~! addSubOperand)`
            fn shift_operand(p: &mut P) -> ParseResult<Expr> {
                p.left_assoc(add_sub_operand, &[(Plus, Binop::Add), (Minus, Binop::Sub)])
            }

            /// `mulDivOperand ~ rep((star | slash) ~! mulDivOperand)`
            fn add_sub_operand(p: &mut P) -> ParseResult<Expr> {
                p.left_assoc(mul_div_operand, &[(Star, Binop::Mul), (Slash, Binop::Div)])
            }

            /// `unaryMinus | postFixExpr`
            fn mul_div_operand(p: &mut P) -> ParseResult<Expr> {
                alt!(p, unary_minus(p), p.post_fix_expr())
            }

            /// `minus ~>! postFixExpr`
            fn unary_minus(p: &mut P) -> ParseResult<Expr> {
                p.syntax(EXPR_UNARY, |p| {
                    let start = p.pos;
                    p.accept(Minus)?;
                    let e = p.post_fix_expr().commit(p)?;
                    Ok(Expr {
                        node_id: p.node(start),
                        kind: ExprKind::Unop {
                            op: Unop::Minus,
                            e: Box::new(e),
                        },
                    })
                })
            }

            p.nested(MAX_EXPRESSION_NESTING, |p| {
                p.left_assoc(
                    shift_operand,
                    &[(ShiftLeft, Binop::LShift), (ShiftRight, Binop::RShift)],
                )
            })
        })
    }

    /// `operand ~ rep(operator ~! operand)`, combined left-associatively.
    /// Each binary expression is located at its operator.
    fn left_assoc(
        &mut self,
        operand: fn(&mut Self) -> ParseResult<Expr>,
        operators: &[(TokenKind, Binop)],
    ) -> ParseResult<Expr> {
        self.scope(|p| {
            let (mark, start) = (p.syntax_mark(), p.pos);
            let mut left = operand(p)?;
            // The Scala parser creates the nodes of the binary expressions
            // after it parsed all the operands
            let mut binops = vec![];
            loop {
                let operator = p.pos;
                let Some((_, op)) = operators.iter().find(|(kind, _)| *kind == p.peek()) else {
                    binops.iter().for_each(fpp_core::Node::number);
                    return Ok(left);
                };
                p.syntax(BINARY_OP, |p| p.accept(p.peek()))?;
                let right = operand(p).commit(p)?;
                p.syntax_wrap(EXPR_BINARY, mark, start);
                let node_id = p.plain_node(operator);
                binops.push(node_id);
                left = Expr {
                    node_id,
                    kind: ExprKind::Binop {
                        left: Box::new(left),
                        op: op.clone(),
                        right: Box::new(right),
                    },
                };
            }
        })
    }

    fn primary_expr(&mut self) -> ParseResult<Expr> {
        self.scope(|p| {
            /// `lbracket ~>! elementSequence(exprNode, comma) <~! rbracket`
            fn array_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_ARRAY, |p| {
                    p.list(EXPR_ARRAY_MEMBER_LIST, LeftSquare, RightSquare, |p| {
                        p.element_sequence(P::expr_node, Comma)
                    })
                })
                .map(ExprKind::Array)
            }

            /// `opt(dot) ~ ident`
            fn ident_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_IDENT, |p| {
                    let dot = p.opt(|p| p.accept(Dot))?;
                    let value = p.accept(Identifier)?.str().to_string();
                    Ok(ExprKind::Ident {
                        value,
                        is_absolute: dot.is_some(),
                    })
                })
            }

            /// `lparen ~> exprNode <~ rparen`
            fn paren_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR, |p| {
                    p.accept(LeftParen)?;
                    let e = p.expr_node()?;
                    p.accept(RightParen)?;
                    Ok(ExprKind::Paren(Box::new(e)))
                })
            }

            /// `sizeOf ~> lparen ~> node(typeName) <~ rparen`
            fn sizeof_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_SIZEOF, |p| {
                    p.keyword(Sizeof)?;
                    p.accept(LeftParen)?;
                    let type_name = p.type_name()?;
                    p.accept(RightParen)?;
                    Ok(ExprKind::SizeOf(Box::new(type_name)))
                })
            }

            /// `ident ~! (equals ~>! exprNode)`
            fn struct_member(p: &mut P) -> ParseResult<StructExprMember> {
                p.syntax(EXPR_STRUCT_MEMBER, |p| {
                    let start = p.pos;
                    let name = p.name()?;
                    let value = p.after(Equals, P::expr_node).commit(p)?;
                    Ok(StructExprMember {
                        node_id: p.node(start),
                        name,
                        value,
                    })
                })
            }

            /// `lbrace ~>! elementSequence(node(structMember), comma) <~! rbrace`
            fn struct_expr(p: &mut P) -> ParseResult<ExprKind> {
                p.syntax(EXPR_STRUCT, |p| {
                    p.list(EXPR_STRUCT_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                        p.element_sequence(struct_member, Comma)
                    })
                })
                .map(ExprKind::Struct)
            }

            fn literal(p: &mut P, kind: TokenKind) -> ParseResult<String> {
                p.syntax(EXPR_LITERAL, |p| Ok(p.accept(kind)?.str().to_string()))
            }

            let start = p.pos;
            let kind = alt!(
                p,
                array_expr(p),
                p.syntax(EXPR_LITERAL, |p| p.keyword(False))
                    .map(|_| ExprKind::LiteralBool(false)),
                literal(p, LiteralFloat).map(ExprKind::LiteralFloat),
                ident_expr(p),
                literal(p, LiteralInt).map(ExprKind::LiteralInt),
                paren_expr(p),
                sizeof_expr(p),
                p.syntax(EXPR_LITERAL, P::literal_string_token)
                    .map(|token| ExprKind::LiteralString(token.str().to_string())),
                struct_expr(p),
                p.syntax(EXPR_LITERAL, |p| p.keyword(True))
                    .map(|_| ExprKind::LiteralBool(true)),
                p.failure("expression expected"),
            )?;
            Ok(Expr {
                node_id: p.node(start),
                kind,
            })
        })
    }

    /// `primaryExpr ~ rep(dot ~> node(ident) | (lbracket ~> exprNode <~! rbracket))`.
    /// Each member selection and array subscript is located at the primary
    /// expression.
    fn post_fix_expr(&mut self) -> ParseResult<Expr> {
        self.scope(|p| {
            enum Selector {
                Member(Ident),
                Subscript(Expr),
            }

            fn subscript(p: &mut P) -> ParseResult<Expr> {
                p.syntax(INDEX_OR_SIZE, |p| {
                    p.accept(LeftSquare)?;
                    let e = p.expr_node()?;
                    p.accept(RightSquare).commit(p)?;
                    Ok(e)
                })
            }

            let (mark, start) = (p.syntax_mark(), p.pos);
            let mut e = p.primary_expr()?;
            // The Scala parser creates the nodes of the postfix expressions
            // after it parsed all the selectors
            let mut postfixes = vec![];
            loop {
                let selector = p.opt(|p| {
                    alt!(
                        p,
                        p.dot_ident().map(Selector::Member),
                        subscript(p).map(Selector::Subscript),
                    )
                })?;
                let kind = match selector {
                    Some(Selector::Member(id)) => {
                        p.syntax_wrap(EXPR_MEMBER, mark, start);
                        ExprKind::Dot { e: Box::new(e), id }
                    }
                    Some(Selector::Subscript(e2)) => {
                        p.syntax_wrap(EXPR_SUBSCRIPT, mark, start);
                        ExprKind::ArraySubscript {
                            e1: Box::new(e),
                            e2: Box::new(e2),
                        }
                    }
                    None => {
                        // As for a qualified identifier, a dot that no name
                        // follows is part of the lossless syntax tree
                        let dot = p.is_recording_syntax() && p.peek() == Dot;
                        p.dangling_dot();
                        if dot || !postfixes.is_empty() {
                            p.syntax_wrap(EXPR_POSTFIX, mark, start);
                        }
                        postfixes.iter().for_each(fpp_core::Node::number);
                        return Ok(e);
                    }
                };
                let node_id = p.plain_node(start);
                postfixes.push(node_id);
                e = Expr { node_id, kind };
            }
        })
    }

    /// `kind ~ ident ~! (colon ~>! node(typeName))`
    fn formal_param(&mut self) -> ParseResult<FormalParam> {
        self.syntax_scope(FORMAL_PARAM, |p| {
            let start = p.pos;
            let kind = match p.opt(|p| p.keyword(Ref))? {
                Some(_) => FormalParamKind::Ref,
                None => FormalParamKind::Value,
            };
            let name = p.name()?;
            let type_name = p.after(Colon, P::type_name).commit(p)?;
            Ok(FormalParam {
                node_id: p.node(start),
                kind,
                name,
                type_name,
            })
        })
    }

    /// `opt(lparen ~>! annotatedElementSequence(node(param), comma) <~! rparen)`
    fn param_list<T: AstNode>(
        &mut self,
        kind: SyntaxKind,
        param: fn(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Vec<T>> {
        self.scope(|p| {
            let params = p.opt(|p| {
                p.list(kind, LeftParen, RightParen, |p| {
                    p.annotated_element_sequence(param, Comma)
                })
            })?;
            Ok(params.unwrap_or_default())
        })
    }

    fn formal_param_list(&mut self) -> ParseResult<FormalParamList> {
        self.scope(|p| p.param_list(FORMAL_PARAM_LIST, P::formal_param))
    }

    /// `lbracket ~>! exprNode <~! rbracket`
    fn index(&mut self) -> ParseResult<Expr> {
        self.syntax_scope(INDEX_OR_SIZE, |p| {
            p.enclosed(LeftSquare, RightSquare, P::expr_node)
        })
    }

    fn module_member_node(&mut self) -> ParseResult<ModuleMember> {
        self.scope(|p| {
            use ModuleMember::*;
            alt!(
                p,
                p.def_alias_type().map(DefAliasType),
                p.def_abs_type().map(DefAbsType),
                p.def_array().map(DefArray),
                p.def_component().map(DefComponent),
                p.def_interface().map(DefInterface),
                p.def_component_instance().map(DefComponentInstance),
                p.def_constant().map(DefConstant),
                p.def_enum().map(DefEnum),
                p.def_module_template().map(DefModuleTemplate),
                p.def_module().map(DefModule),
                p.def_port().map(DefPort),
                p.def_state_machine().map(DefStateMachine),
                p.def_struct().map(DefStruct),
                p.def_system().map(DefSystem),
                p.def_topology().map(DefTopology),
                p.spec_include().map(SpecInclude),
                p.spec_loc().map(SpecLoc),
                p.spec_template_expand().map(SpecTemplateExpand),
                p.failure("module member expected"),
            )
        })
    }

    pub(super) fn module_members_production(&mut self) -> ParseResult<Vec<ModuleMember>> {
        self.scope(|p| {
            p.nested(MAX_DEFINITION_NESTING, |p| {
                p.annotated_element_sequence(P::module_member_node, Semi)
            })
        })
    }

    /// `opt(dot) ~ node(ident) ~! (dot ~>! qualIdentNodeList)`: a qualified
    /// identifier and the name it qualifies, of a port instance or a
    /// telemetry channel. The node of an absolute identifier starts at its
    /// leading `.`.
    fn qualified_member(&mut self) -> ParseResult<(QualIdent, Ident)> {
        self.scope(|p| {
            let dot = p.opt(|p| p.accept(Dot))?;
            let first = p.ident()?;
            let (second, mut rest) = p.after(Dot, P::qual_ident_node_list).commit(p)?;
            // The last identifier is the member; the ones before it qualify it
            let (qualifier, member) = match rest.pop() {
                Some(member) => {
                    rest.insert(0, second);
                    (rest, member)
                }
                None => (rest, second),
            };
            let interface = QualIdent::from_node_list(first, qualifier, dot.is_some());
            Ok((interface, member))
        })
    }

    fn port_instance_identifier(&mut self) -> ParseResult<PortInstanceIdentifier> {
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

    /// `opt(dot) ~ qualIdentNodeList`. The node of an absolute identifier
    /// starts at its leading `.`.
    fn qual_ident(&mut self) -> ParseResult<QualIdent> {
        self.syntax_scope(QUAL_IDENT, |p| {
            let dot = p.opt(|p| p.accept(Dot))?;
            let (first, rest) = p.qual_ident_node_list()?;
            p.dangling_dot();
            Ok(match dot {
                Some(dot) => QualIdent::from_node_list_at(dot.span, first, rest, true),
                None => QualIdent::from_node_list(first, rest, false),
            })
        })
    }

    /// For the lossless syntax tree, a dot that no name follows is part of
    /// the qualified identifier or expression that it ends: the developer
    /// tools complete the name there. The dot is not consumed, so the error
    /// that follows is the one of the compiler tools.
    fn dangling_dot(&mut self) {
        if self.is_recording_syntax() && self.peek() == Dot {
            self.claim_next();
        }
    }

    /// `rep1sep(node(ident), dot)`: the first identifier and the ones after it
    fn qual_ident_node_list(&mut self) -> ParseResult<(Ident, Vec<Ident>)> {
        self.scope(|p| Ok((p.ident()?, p.rep(P::dot_ident)?)))
    }

    fn queue_full(&mut self) -> ParseResult<QueueFull> {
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
    fn queue_full_node(&mut self) -> ParseResult<QueueFullSpecifier> {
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
    fn input_port_kind(&mut self) -> ParseResult<InputPortKind> {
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
    fn spec_command(&mut self) -> ParseResult<SpecCommand> {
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

    /// `(instance | importToken) ~>! node(qualIdent)`
    fn spec_instance(&mut self) -> ParseResult<SpecInstance> {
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
    fn spec_connection_graph(&mut self) -> ParseResult<TopologyMember> {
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

    /// ```text
    /// ((product ~ container) ~>! ident) ~! opt(id ~>! exprNode) ~!
    ///   opt((default ~ priority) ~>! exprNode)
    /// ```
    fn spec_container(&mut self) -> ParseResult<SpecContainer> {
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
    fn spec_event(&mut self) -> ParseResult<SpecEvent> {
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

    /// `include ~>! node(literalString)`
    fn spec_include(&mut self) -> ParseResult<SpecInclude> {
        self.syntax_scope(SPEC_INCLUDE, |p| {
            let start = p.pos;
            p.keyword(Include)?;
            let file = p.literal_string().commit(p)?;
            Ok(SpecInclude {
                node_id: p.node(start),
                file,
            })
        })
    }

    /// `(phase ~>! exprNode) ~! literalString`
    fn spec_init(&mut self) -> ParseResult<SpecInit> {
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

    /// `initial ~> node(transitionExpr)`
    fn spec_initial_transition(&mut self) -> ParseResult<SpecInitialTransition> {
        self.syntax_scope(SPEC_INITIAL_TRANSITION, |p| {
            let start = p.pos;
            p.keyword(Initial)?;
            let transition = p.transition_expr()?;
            Ok(SpecInitialTransition {
                node_id: p.node(start),
                transition,
            })
        })
    }

    /// `entry ~> doExpr`
    fn spec_state_entry(&mut self) -> ParseResult<SpecStateEntry> {
        self.syntax_scope(SPEC_STATE_ENTRY, |p| {
            let start = p.pos;
            p.keyword(Entry)?;
            let actions = p.do_expr()?;
            Ok(SpecStateEntry {
                node_id: p.node(start),
                actions,
            })
        })
    }

    /// `exit ~> doExpr`
    fn spec_state_exit(&mut self) -> ParseResult<SpecStateExit> {
        self.syntax_scope(SPEC_STATE_EXIT, |p| {
            let start = p.pos;
            p.keyword(Exit)?;
            let actions = p.do_expr()?;
            Ok(SpecStateExit {
                node_id: p.node(start),
                actions,
            })
        })
    }

    /// ```text
    /// (internal ~! port ~>! ident) ~! formalParamList ~! opt(priority ~>! exprNode) ~!
    ///   opt(queueFull)
    /// ```
    fn spec_internal_port(&mut self) -> ParseResult<SpecInternalPort> {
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

    /// `(locate ~>! isDictAndKind) ~! node(qualIdent) ~! (at ~>! node(literalString))`
    fn spec_loc(&mut self) -> ParseResult<SpecLoc> {
        self.syntax_scope(SPEC_LOC, |p| {
            fn maybe_dict_kind(p: &mut P) -> ParseResult<SpecLocKind> {
                alt!(
                    p,
                    p.keyword(Constant).map(|_| SpecLocKind::Constant),
                    p.keyword(Type).map(|_| SpecLocKind::Type),
                )
            }

            fn non_dict_kind(p: &mut P) -> ParseResult<SpecLocKind> {
                alt!(
                    p,
                    p.keyword(Component).map(|_| SpecLocKind::Component),
                    p.keyword(Instance).map(|_| SpecLocKind::Instance),
                    p.keyword(Port).map(|_| SpecLocKind::Port),
                    p.group(|p| {
                        p.keyword(State)?;
                        p.keyword(Machine).commit(p)
                    })
                    .map(|_| SpecLocKind::StateMachine),
                    p.keyword(Template).map(|_| SpecLocKind::Template),
                    p.keyword(System).map(|_| SpecLocKind::System),
                    p.keyword(Interface).map(|_| SpecLocKind::Interface),
                )
            }

            /// `opt(dictionary) ~ maybeDictKind`
            fn maybe_dict_pair(p: &mut P) -> ParseResult<(bool, SpecLocKind)> {
                let dictionary = p.opt(|p| p.keyword(Dictionary))?;
                Ok((dictionary.is_some(), maybe_dict_kind(p)?))
            }

            fn is_dict_and_kind(p: &mut P) -> ParseResult<(bool, SpecLocKind)> {
                alt!(
                    p,
                    maybe_dict_pair(p),
                    non_dict_kind(p).map(|kind| (false, kind)),
                    p.failure("dictionary specifier or location kind expected"),
                )
            }

            let start = p.pos;
            p.keyword(Locate)?;
            let (is_dictionary_def, kind) = is_dict_and_kind(p).commit(p)?;
            let symbol = p.qual_ident().commit(p)?;
            let file = p
                .group(|p| {
                    p.keyword(At)?;
                    p.literal_string().commit(p)
                })
                .commit(p)?;
            Ok(SpecLoc {
                node_id: p.node(start),
                kind,
                symbol,
                file,
                is_dictionary_def,
            })
        })
    }

    /// ```text
    /// opt(external) ~ (param ~>! ident) ~ (colon ~>! node(typeName)) ~!
    ///   opt(default ~>! exprNode) ~! opt(id ~>! exprNode) ~!
    ///   opt(set ~! opcode ~>! exprNode) ~! opt(save ~! opcode ~>! exprNode)
    /// ```
    fn spec_param(&mut self) -> ParseResult<SpecParam> {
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
    fn spec_port_instance(&mut self) -> ParseResult<SpecPortInstance> {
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
    fn spec_port_matching(&mut self) -> ParseResult<SpecPortMatching> {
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
    fn spec_record(&mut self) -> ParseResult<SpecRecord> {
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
    fn spec_state_machine_instance(&mut self) -> ParseResult<SpecStateMachineInstance> {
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
    fn spec_tlm_channel(&mut self) -> ParseResult<SpecTlmChannel> {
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

    /// ```text
    /// packet ~>! ident ~! opt(id ~>! exprNode) ~! (group ~>! exprNode) ~!
    ///   (lbrace ~>! tlmPacketMembers <~! rbrace)
    /// ```
    fn spec_tlm_packet(&mut self) -> ParseResult<SpecTlmPacket> {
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
    fn spec_top_port(&mut self) -> ParseResult<SpecTopPort> {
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

    /// `importToken ~>! node(qualIdent)`
    fn spec_import(&mut self) -> ParseResult<SpecInterfaceImport> {
        self.syntax_scope(SPEC_INTERFACE_IMPORT, |p| {
            let start = p.pos;
            p.keyword(Import)?;
            let interface = p.qual_ident().commit(p)?;
            Ok(SpecInterfaceImport {
                node_id: p.node(start),
                interface,
            })
        })
    }

    /// `(on ~> node(ident)) ~! opt(ifToken ~> node(ident)) ~ transitionOrDo`
    fn spec_state_transition(&mut self) -> ParseResult<SpecStateTransition> {
        self.syntax_scope(SPEC_STATE_TRANSITION, |p| {
            let start = p.pos;
            p.keyword(On)?;
            let signal = p.ident()?;
            let guard = p
                .opt(|p| {
                    p.keyword(If)?;
                    p.syntax(NAME_REF, P::ident)
                })
                .commit(p)?;
            // The `~` after a `~!` commits too
            let transition_or_do = p.transition_or_do().commit(p)?;
            Ok(SpecStateTransition {
                node_id: p.node(start),
                signal,
                guard,
                transition_or_do,
            })
        })
    }

    fn state_machine_member_node(&mut self) -> ParseResult<StateMachineMember> {
        self.scope(|p| {
            use StateMachineMember::*;
            alt!(
                p,
                p.def_alias_type().map(DefAliasType),
                p.def_abs_type().map(DefAbsType),
                p.def_action().map(DefAction),
                p.def_array().map(DefArray),
                p.def_choice().map(DefChoice),
                p.def_constant().map(DefConstant),
                p.def_enum().map(DefEnum),
                p.def_guard().map(DefGuard),
                p.def_signal().map(DefSignal),
                p.def_state().map(DefState),
                p.def_struct().map(DefStruct),
                p.spec_include().map(SpecInclude),
                p.spec_initial_transition().map(SpecInitialTransition),
                p.failure("state machine member expected"),
            )
        })
    }

    pub(super) fn state_machine_members_production(
        &mut self,
    ) -> ParseResult<Vec<StateMachineMember>> {
        self.scope(|p| p.annotated_element_sequence(P::state_machine_member_node, Semi))
    }

    fn state_member_node(&mut self) -> ParseResult<StateMember> {
        self.scope(|p| {
            use StateMember::*;
            alt!(
                p,
                p.def_choice().map(DefChoice),
                p.def_state().map(DefState),
                p.spec_initial_transition().map(SpecInitialTransition),
                p.spec_state_entry().map(SpecStateEntry),
                p.spec_state_exit().map(SpecStateExit),
                p.spec_include().map(SpecInclude),
                p.spec_state_transition().map(SpecStateTransition),
                p.failure("state member expected"),
            )
        })
    }

    pub(super) fn state_members_production(&mut self) -> ParseResult<Vec<StateMember>> {
        self.scope(|p| {
            p.nested(MAX_DEFINITION_NESTING, |p| {
                p.annotated_element_sequence(P::state_member_node, Semi)
            })
        })
    }

    /// ```text
    /// ident ~! (colon ~>! opt(index)) ~! node(typeName) ~!
    ///   opt(format ~>! node(literalString))
    /// ```
    fn struct_type_member(&mut self) -> ParseResult<StructTypeMember> {
        self.syntax_scope(STRUCT_MEMBER, |p| {
            let start = p.pos;
            let name = p.name()?;
            let size = p.after(Colon, |p| p.opt(P::index)).commit(p)?;
            let type_name = p.type_name().commit(p)?;
            let format = p.opt_clause(FORMAT, Format, P::literal_string).commit(p)?;
            Ok(StructTypeMember {
                node_id: p.node(start),
                name,
                size,
                type_name,
                format,
            })
        })
    }

    fn tlm_channel_identifier(&mut self) -> ParseResult<TlmChannelIdentifier> {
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

    fn tlm_packet_set_member_node(&mut self) -> ParseResult<TlmPacketSetMember> {
        self.scope(|p| {
            alt!(
                p,
                p.spec_include().map(TlmPacketSetMember::SpecInclude),
                p.spec_tlm_packet().map(TlmPacketSetMember::SpecTlmPacket),
                p.failure("telemetry packet set member expected"),
            )
        })
    }

    pub(super) fn tlm_packet_set_members_production(
        &mut self,
    ) -> ParseResult<Vec<TlmPacketSetMember>> {
        self.scope(|p| p.annotated_element_sequence(P::tlm_packet_set_member_node, Comma))
    }

    fn tlm_packet_member(&mut self) -> ParseResult<TlmPacketMember> {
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

    pub(super) fn tlm_packet_members_production(&mut self) -> ParseResult<Vec<TlmPacketMember>> {
        self.scope(|p| p.element_sequence(P::tlm_packet_member, Comma))
    }

    fn topology_member_node(&mut self) -> ParseResult<TopologyMember> {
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

    pub(super) fn topology_members_production(&mut self) -> ParseResult<Vec<TopologyMember>> {
        self.scope(|p| p.annotated_element_sequence(P::topology_member_node, Semi))
    }

    /// `opt(doExpr) ~ (enter ~> node(qualIdent))`
    fn transition_expr(&mut self) -> ParseResult<TransitionExpr> {
        self.syntax_scope(TRANSITION_EXPR, |p| {
            let start = p.pos;
            let actions = p.opt(P::do_expr)?;
            p.keyword(Enter)?;
            let target = p.qual_ident()?;
            Ok(TransitionExpr {
                node_id: p.node(start),
                actions,
                target,
            })
        })
    }

    /// `transitionParser | doParser`
    fn transition_or_do(&mut self) -> ParseResult<TransitionOrDo> {
        self.scope(|p| {
            alt!(
                p,
                p.transition_expr().map(TransitionOrDo::Transition),
                p.do_expr().map(TransitionOrDo::Do),
            )
        })
    }

    fn type_name(&mut self) -> ParseResult<TypeName> {
        self.syntax_scope(TYPE_NAME, |p| {
            /// `string ~> opt(size ~>! exprNode)`
            fn string(p: &mut P) -> ParseResult<TypeNameKind> {
                p.keyword(String_)?;
                let size = p.opt_after_keyword(Size, P::expr_node)?;
                Ok(TypeNameKind::String(size))
            }

            fn float(
                p: &mut P,
                keyword: KeywordKind,
                kind: FloatKind,
            ) -> ParseResult<TypeNameKind> {
                p.keyword(keyword).map(|_| TypeNameKind::Floating(kind))
            }

            fn int(
                p: &mut P,
                keyword: KeywordKind,
                kind: IntegerKind,
            ) -> ParseResult<TypeNameKind> {
                p.keyword(keyword).map(|_| TypeNameKind::Integer(kind))
            }

            /// `typeNameFloat`
            fn type_name_float(p: &mut P) -> ParseResult<TypeNameKind> {
                p.scope(|p| {
                    alt!(
                        p,
                        float(p, F32, FloatKind::F32),
                        float(p, F64, FloatKind::F64),
                    )
                })
            }

            /// `typeNameInt`
            fn type_name_int(p: &mut P) -> ParseResult<TypeNameKind> {
                p.scope(|p| {
                    alt!(
                        p,
                        int(p, I8, IntegerKind::I8),
                        int(p, I16, IntegerKind::I16),
                        int(p, I32, IntegerKind::I32),
                        int(p, I64, IntegerKind::I64),
                        int(p, U8, IntegerKind::U8),
                        int(p, U16, IntegerKind::U16),
                        int(p, U32, IntegerKind::U32),
                        int(p, U64, IntegerKind::U64),
                    )
                })
            }

            let start = p.pos;
            let kind = alt!(
                p,
                p.keyword(Bool).map(|_| TypeNameKind::Bool),
                string(p),
                type_name_float(p),
                type_name_int(p),
                p.qual_ident().map(TypeNameKind::QualIdent),
                p.failure("type name expected"),
            )?;
            Ok(TypeName {
                node_id: p.node(start),
                kind,
            })
        })
    }

    fn template_param(&mut self) -> ParseResult<TemplateParam> {
        self.syntax_scope(TEMPLATE_PARAM, |p| {
            /// `(constant ~>! ident) ~! (colon ~>! node(typeName))`
            fn param_constant(p: &mut P) -> ParseResult<TemplateParamConstant> {
                let start = p.pos;
                let name = p.name_after(Constant)?;
                let type_name = p.after(Colon, P::type_name).commit(p)?;
                Ok(TemplateParamConstant {
                    node_id: p.node(start),
                    name,
                    type_name,
                })
            }

            /// `typeToken ~>! ident`
            fn param_type(p: &mut P) -> ParseResult<TemplateParamType> {
                let start = p.pos;
                let name = p.name_after(Type)?;
                Ok(TemplateParamType {
                    node_id: p.node(start),
                    name,
                })
            }

            /// `(instance ~>! ident) ~! (colon ~>! node(qualIdent))`
            fn param_interface(p: &mut P) -> ParseResult<TemplateParamInterface> {
                let start = p.pos;
                let name = p.name_after(Instance)?;
                let interface = p.after(Colon, P::qual_ident).commit(p)?;
                Ok(TemplateParamInterface {
                    node_id: p.node(start),
                    name,
                    interface,
                })
            }

            alt!(
                p,
                param_constant(p).map(TemplateParam::Constant),
                param_type(p).map(TemplateParam::Type),
                param_interface(p).map(TemplateParam::Interface),
                p.failure("template parameter expected"),
            )
        })
    }

    /// ```text
    /// (module ~> template ~>! ident) ~! templateParamList ~!
    ///   (lbrace ~>! moduleMembers <~! rbrace)
    /// ```
    fn def_module_template(&mut self) -> ParseResult<DefModuleTemplate> {
        self.syntax_scope(DEF_MODULE_TEMPLATE, |p| {
            let start = p.pos;
            p.keywords(Module, Template)?;
            let name = p.name().commit(p)?;
            let params = p
                .param_list(TEMPLATE_PARAM_LIST, P::template_param)
                .commit(p)?;
            let members = p
                .list(
                    MODULE_MEMBER_LIST,
                    LeftCurly,
                    RightCurly,
                    P::module_members_production,
                )
                .commit(p)?;
            Ok(DefModuleTemplate {
                node_id: p.node(start),
                name,
                params,
                members,
            })
        })
    }

    fn template_arg(&mut self) -> ParseResult<TemplateArg> {
        self.syntax_scope(TEMPLATE_ARG, |p| {
            let start = p.pos;
            let kind = alt!(
                p,
                p.after_keyword(Constant, P::expr_node)
                    .map(TemplateArgKind::Constant),
                p.after_keyword(Type, P::type_name)
                    .map(TemplateArgKind::Type),
                p.after_keyword(Instance, P::qual_ident)
                    .map(TemplateArgKind::Interface),
                p.failure("template argument expected"),
            )?;
            Ok(TemplateArg {
                node_id: p.node(start),
                kind,
            })
        })
    }

    /// `opt(lparen ~>! elementSequence(node(arg), comma) <~! rparen)`
    fn template_arg_list(&mut self) -> ParseResult<TemplateArgList> {
        self.scope(|p| {
            let args = p.opt(|p| {
                p.list(TEMPLATE_ARG_LIST, LeftParen, RightParen, |p| {
                    p.element_sequence(P::template_arg, Comma)
                })
            })?;
            Ok(args.unwrap_or_default())
        })
    }

    /// ```text
    /// (expand ~>! node(qualIdent)) ~! templateArgList ~!
    ///   opt(lbrace ~>! moduleMembers <~! rbrace)
    /// ```
    fn spec_template_expand(&mut self) -> ParseResult<SpecTemplateExpand> {
        self.syntax_scope(SPEC_TEMPLATE_EXPAND, |p| {
            let start = p.pos;
            p.keyword(Expand)?;
            let template = p.qual_ident().commit(p)?;
            let args = p.template_arg_list().commit(p)?;
            let members = p
                .opt(|p| {
                    p.list(
                        MODULE_MEMBER_LIST,
                        LeftCurly,
                        RightCurly,
                        P::module_members_production,
                    )
                })
                .commit(p)?;
            Ok(SpecTemplateExpand {
                node_id: p.node(start),
                template,
                args,
                members,
            })
        })
    }

    /// `first ~> second`
    fn keywords(&mut self, first: KeywordKind, second: KeywordKind) -> ParseResult<&'a Token> {
        self.scope(|p| {
            p.keyword(first)?;
            p.keyword(second)
        })
    }

    /// `first ~>! p`
    fn after<T>(
        &mut self,
        first: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.accept(first)?;
        self.scope(p).commit(self)
    }

    /// `first ~>! p`, for a keyword
    fn after_keyword<T>(
        &mut self,
        first: KeywordKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.after(Keyword(first), p)
    }

    /// `opt(first ~>! p)`
    fn opt_after<T>(
        &mut self,
        first: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Option<T>> {
        self.opt(|parser| parser.after(first, p))
    }

    /// `opt(first ~>! p)`, for a keyword
    fn opt_after_keyword<T>(
        &mut self,
        first: KeywordKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Option<T>> {
        self.opt_after(Keyword(first), p)
    }

    /// `opt(first ~>! p)`, for a keyword: a node of the lossless syntax tree
    fn opt_clause<T>(
        &mut self,
        kind: SyntaxKind,
        first: KeywordKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<Option<T>> {
        self.opt(|parser| parser.syntax(kind, |parser| parser.after(Keyword(first), p)))
    }

    /// [`Parser::enclosed`]: a node of the lossless syntax tree
    fn list<T>(
        &mut self,
        kind: SyntaxKind,
        open: TokenKind,
        close: TokenKind,
        p: impl FnOnce(&mut Self) -> ParseResult<T>,
    ) -> ParseResult<T> {
        self.syntax(kind, |parser| parser.enclosed(open, close, p))
    }

    /// `first ~>! ident`: the name of a definition after its keyword
    fn name_after(&mut self, first: KeywordKind) -> ParseResult<Name> {
        self.scope(|p| p.after_keyword(first, P::name))
    }

    /// `dot ~> node(ident)`
    fn dot_ident(&mut self) -> ParseResult<Ident> {
        self.scope(|p| {
            p.accept(Dot)?;
            p.ident()
        })
    }

    /// `node(ident)`
    fn ident(&mut self) -> ParseResult<Ident> {
        self.scope(|p| {
            let start = p.pos;
            let data = p.accept(Identifier)?.str().to_string();
            Ok(Ident {
                node_id: p.node(start),
                data,
            })
        })
    }

    /// `ident`, as the name of a definition
    fn name(&mut self) -> ParseResult<Name> {
        self.syntax_scope(NAME, |p| {
            let start = p.pos;
            let data = p.accept(Identifier)?.str().to_string();
            Ok(Name {
                node_id: p.plain_node(start),
                data,
            })
        })
    }

    /// Accept a string literal, on one line or several
    fn literal_string_token(&mut self) -> ParseResult<&'a Token> {
        self.scope(|p| match p.peek() {
            kind @ LiteralMultilineString { .. } => p.accept(kind),
            _ => p.accept(LiteralString),
        })
    }

    /// `node(literalString)`. The `inner_span` of the literal covers the
    /// source text between the quotes, before any escape or indent is removed
    /// from it.
    fn literal_string(&mut self) -> ParseResult<LitString> {
        self.scope(|p| {
            let literal = p.literal_string_plain()?;
            fpp_core::Node::number(&literal.node_id);
            Ok(literal)
        })
    }

    /// `literalString`: a string that is not a node in the Scala parser
    fn literal_string_plain(&mut self) -> ParseResult<LitString> {
        self.scope(|p| {
            let start = p.pos;
            let token = p.literal_string_token()?;
            let quote: BytePos = match token.kind {
                LiteralMultilineString { .. } => 3,
                _ => 1,
            };
            let inner_span = Span::new(
                token.span.file(),
                token.start + quote,
                (token.span.len() as BytePos).saturating_sub(2 * quote),
                token.span.including_span(),
            );
            Ok(LitString {
                node_id: p.plain_node(start),
                inner_span,
                data: token.str().to_string(),
            })
        })
    }
}

#[cfg(test)]
mod parser_spec;
