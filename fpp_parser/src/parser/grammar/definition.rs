//! The definitions and specifiers of a module, type names and formal
//! parameters (`Parser.scala`: `defAliasType` ... `defStruct`,
//! `moduleMemberNode`, `specInclude`, `specLoc`, `typeName`).

use super::super::{Commit, ParseResult, Parser, alt};
use crate::SyntaxKind::{self, *};
use fpp_ast::*;
use fpp_lexer::KeywordKind::{self, *};
use fpp_lexer::TokenKind::*;

use super::P;

impl<'a> Parser<'a> {
    /// `opt(dictionary) ~ (typeToken ~> ident) ~ (equals ~> node(typeName))`
    pub(super) fn def_alias_type(&mut self) -> ParseResult<DefAliasType> {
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

    pub(super) fn def_abs_type(&mut self) -> ParseResult<DefAbsType> {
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
    pub(super) fn name_and_opt_type(
        &mut self,
        keyword: KeywordKind,
    ) -> ParseResult<(Name, Option<TypeName>)> {
        self.scope(|p| {
            p.keyword(keyword)?;
            let name = p.name()?;
            let type_name = p.opt_after(Colon, P::type_name)?;
            Ok((name, type_name))
        })
    }

    /// ```text
    /// opt(dictionary) ~ (array ~>! ident <~! equals) ~! index ~! node(typeName) ~!
    ///   opt(default ~>! exprNode) ~! opt(format ~>! node(literalString))
    /// ```
    pub(super) fn def_array(&mut self) -> ParseResult<DefArray> {
        self.syntax_scope(DEF_ARRAY, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            p.keyword(Array)?;
            let name = p.name().commit(p)?;
            p.accept(Equals).commit(p)?;
            let size = p.index().commit(p)?;
            let elt_type = p.type_name().commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node)?;
            let format = p.opt_clause(FORMAT, Format, P::literal_string)?;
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

    /// `opt(dictionary) ~ (vector ~>! ident <~! equals) ~! (langle ~>! exprNode)
    /// ~! opt(colon ~>! node(typeName)) ~! (rangle ~>! node(typeName)) ~!
    /// opt(default ~>! exprNode) ~! opt(format ~>! node(literalString))`
    pub(super) fn def_vector(&mut self) -> ParseResult<DefVector> {
        self.syntax_scope(DEF_VECTOR, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            p.keyword(Vector)?;
            let name = p.name().commit(p)?;
            p.accept(Equals).commit(p)?;
            let (size, length_rep_type) = p
                .syntax_scope(INDEX_OR_SIZE, |p| {
                    p.accept(LeftAngle)?;
                    let size = p.expr_node().commit(p)?;
                    let length_rep_type = p.opt(|p| {
                        p.accept(Colon)?;
                        p.type_name().commit(p)
                    })?;
                    p.accept(RightAngle).commit(p)?;
                    Ok((size, length_rep_type))
                })
                .commit(p)?;
            let elt_type = p.type_name().commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node)?;
            let format = p.opt_clause(FORMAT, Format, P::literal_string)?;
            Ok(DefVector {
                node_id: p.node(start),
                name,
                size,
                length_rep_type,
                elt_type,
                default,
                format,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    pub(super) fn interface_member_node(&mut self) -> ParseResult<InterfaceMember> {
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

    pub(super) fn interface_members(&mut self) -> ParseResult<Vec<InterfaceMember>> {
        self.scope(|p| p.annotated_element_sequence(P::interface_member_node, Semi))
    }

    /// `(interface ~>! ident) ~! (lbrace ~>! interfaceMembers <~! rbrace)`
    pub(super) fn def_interface(&mut self) -> ParseResult<DefInterface> {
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
    pub(super) fn def_constant(&mut self) -> ParseResult<DefConstant> {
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
    pub(super) fn def_enum(&mut self) -> ParseResult<DefEnum> {
        self.syntax_scope(DEF_ENUM, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            let name = p.name_after(Enum)?;
            let type_name = p.opt_after(Colon, P::type_name)?;
            let constants = p
                .list(ENUM_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                    p.annotated_element_sequence(P::def_enum_constant, Comma)
                })
                .commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node)?;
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
    pub(super) fn def_enum_constant(&mut self) -> ParseResult<DefEnumConstant> {
        self.syntax_scope(DEF_ENUM_CONSTANT, |p| {
            let start = p.pos;
            let name = p.name()?;
            let value = p.opt_after(Equals, P::expr_node)?;
            Ok(DefEnumConstant {
                node_id: p.node(start),
                name,
                value,
            })
        })
    }

    /// `(module ~>! ident) ~! (lbrace ~>! moduleMembers <~! rbrace)`
    pub(super) fn def_module(&mut self) -> ParseResult<DefModule> {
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
    pub(super) fn def_port(&mut self) -> ParseResult<DefPort> {
        self.syntax_scope(DEF_PORT, |p| {
            let start = p.pos;
            let name = p.name_after(Port)?;
            let params = p.formal_param_list()?;
            let return_type = p.opt_after(RightArrow, P::type_name)?;
            Ok(DefPort {
                node_id: p.node(start),
                name,
                params,
                return_type,
            })
        })
    }

    /// ```text
    /// opt(dictionary) ~ (struct ~>! ident) ~! (lbrace ~>! members <~! rbrace) ~!
    ///   opt(default ~>! exprNode)
    /// ```
    pub(super) fn def_struct(&mut self) -> ParseResult<DefStruct> {
        self.syntax_scope(DEF_STRUCT, |p| {
            let start = p.pos;
            let dictionary = p.opt(|p| p.keyword(Dictionary))?;
            let name = p.name_after(Struct)?;
            let members = p
                .list(STRUCT_MEMBER_LIST, LeftCurly, RightCurly, |p| {
                    p.annotated_element_sequence(P::struct_type_member, Comma)
                })
                .commit(p)?;
            let default = p.opt_clause(DEFAULT, Default, P::expr_node)?;
            Ok(DefStruct {
                node_id: p.node(start),
                name,
                members,
                default,
                is_dictionary_def: dictionary.is_some(),
            })
        })
    }

    /// `kind ~ ident ~! (colon ~>! node(typeName))`
    pub(super) fn formal_param(&mut self) -> ParseResult<FormalParam> {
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
    pub(super) fn param_list<T: AstNode>(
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

    pub(super) fn formal_param_list(&mut self) -> ParseResult<FormalParamList> {
        self.scope(|p| p.param_list(FORMAL_PARAM_LIST, P::formal_param))
    }

    pub(super) fn module_member_node(&mut self) -> ParseResult<ModuleMember> {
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
                // Before the others that `dictionary` can start: the error names the last
                p.def_vector().map(DefVector),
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

    pub(in crate::parser) fn module_members_production(
        &mut self,
    ) -> ParseResult<Vec<ModuleMember>> {
        self.scope(|p| p.nested(|p| p.annotated_element_sequence(P::module_member_node, Semi)))
    }

    /// `opt(dot) ~ node(ident) ~! (dot ~>! qualIdentNodeList)`: a qualified
    /// identifier and the name it qualifies, of a port instance or a
    /// telemetry channel. The node of an absolute identifier starts at its
    /// leading `.`.
    pub(super) fn qualified_member(&mut self) -> ParseResult<(QualIdent, Ident)> {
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

    /// `include ~>! node(literalString)`
    pub(super) fn spec_include(&mut self) -> ParseResult<SpecInclude> {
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

    /// `(locate ~>! isDictAndKind) ~! node(qualIdent) ~! (at ~>! node(literalString))`
    pub(super) fn spec_loc(&mut self) -> ParseResult<SpecLoc> {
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

    /// `importToken ~>! node(qualIdent)`
    pub(super) fn spec_import(&mut self) -> ParseResult<SpecInterfaceImport> {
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

    /// ```text
    /// ident ~! (colon ~>! opt(index)) ~! node(typeName) ~!
    ///   opt(format ~>! node(literalString))
    /// ```
    pub(super) fn struct_type_member(&mut self) -> ParseResult<StructTypeMember> {
        self.syntax_scope(STRUCT_MEMBER, |p| {
            let start = p.pos;
            let name = p.name()?;
            let size = p.after(Colon, |p| p.opt(P::index)).commit(p)?;
            let type_name = p.type_name().commit(p)?;
            let format = p.opt_clause(FORMAT, Format, P::literal_string)?;
            Ok(StructTypeMember {
                node_id: p.node(start),
                name,
                size,
                type_name,
                format,
            })
        })
    }

    pub(super) fn type_name(&mut self) -> ParseResult<TypeName> {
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

            /// `minusMinus | exprNode`
            fn range_bound(p: &mut P) -> ParseResult<Option<Expr>> {
                p.scope(|p| {
                    alt!(
                        p,
                        p.accept(MinusMinus).map(|_| None),
                        p.expr_node().map(Some)
                    )
                })
            }

            /// `open | closed | failure(expected)`
            fn bound_kind(
                p: &mut P,
                inclusive: fpp_lexer::TokenKind,
                exclusive: fpp_lexer::TokenKind,
                expected: &'static str,
            ) -> ParseResult<RangeBoundKind> {
                p.scope(|p| {
                    alt!(
                        p,
                        p.accept(inclusive).map(|_| RangeBoundKind::Inclusive),
                        p.accept(exclusive).map(|_| RangeBoundKind::Exclusive),
                        p.failure(expected),
                    )
                })
            }

            /// `lowerBoundKind ~! rangeBound ~! (comma ~>! rangeBound) ~! upperBoundKind`
            fn range(p: &mut P) -> ParseResult<Range> {
                let lower_kind = bound_kind(p, LeftSquare, LeftParen, "[ or ( expected")?;
                let lower = range_bound(p).commit(p)?;
                let upper = p
                    .group(|p| {
                        p.accept(Comma)?;
                        range_bound(p).commit(p)
                    })
                    .commit(p)?;
                let upper_kind =
                    bound_kind(p, RightSquare, RightParen, "] or ) expected").commit(p)?;
                Ok(Range {
                    lower_kind,
                    lower,
                    upper,
                    upper_kind,
                })
            }

            struct Range {
                lower_kind: RangeBoundKind,
                lower: Option<Expr>,
                upper: Option<Expr>,
                upper_kind: RangeBoundKind,
            }

            let start = p.pos;
            let mark = p.syntax_mark();
            let kind = alt!(
                p,
                p.keyword(Bool).map(|_| TypeNameKind::Bool),
                string(p),
                type_name_float(p),
                type_name_int(p),
                p.qual_ident().map(TypeNameKind::QualIdent),
                p.failure("type name expected"),
            )?;
            // `rep(inToken ~>! range)`: each range wraps the type name on its
            // left in a node, which the Scala parser creates after it parsed
            // all the ranges
            let mut inner = vec![];
            let ranges = p.rep(|p| {
                let node_id = p.plain_node(start);
                p.keyword(In)?;
                let range = range(p).commit(p)?;
                p.syntax_wrap(TYPE_NAME_RANGE, mark, start);
                inner.push(node_id);
                // The tree is as deep as the chain is long
                fpp_core::stack::chain(inner.len());
                Ok(range)
            })?;
            let kind = ranges
                .into_iter()
                .zip(inner)
                .fold(kind, |kind, (range, node_id)| {
                    fpp_core::Node::number(&node_id);
                    TypeNameKind::Range {
                        type_name: Box::new(TypeName { node_id, kind }),
                        lower_kind: range.lower_kind,
                        lower: range.lower,
                        upper: range.upper,
                        upper_kind: range.upper_kind,
                    }
                });
            Ok(TypeName {
                node_id: p.node(start),
                kind,
            })
        })
    }
}
