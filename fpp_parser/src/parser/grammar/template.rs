//! Module templates and their expansion.

use super::super::{Commit, ParseResult, Parser, alt};
use crate::SyntaxKind::*;
use fpp_ast::*;
use fpp_lexer::KeywordKind::*;
use fpp_lexer::TokenKind::*;

use super::P;

impl<'a> Parser<'a> {
    pub(super) fn template_param(&mut self) -> ParseResult<TemplateParam> {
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
    pub(super) fn def_module_template(&mut self) -> ParseResult<DefModuleTemplate> {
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

    pub(super) fn template_arg(&mut self) -> ParseResult<TemplateArg> {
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
    pub(super) fn template_arg_list(&mut self) -> ParseResult<TemplateArgList> {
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
    pub(super) fn spec_template_expand(&mut self) -> ParseResult<SpecTemplateExpand> {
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
}
