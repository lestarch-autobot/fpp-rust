//! State machines (`Parser.scala`: `defAction`, `defChoice`, `defGuard`,
//! `defSignal`, `defState`, `defStateMachine`, `doExpr`,
//! `specInitialTransition` ... `transitionOrDo`).

use super::super::{Commit, ParseResult, Parser, alt};
use crate::SyntaxKind::*;
use fpp_ast::*;
use fpp_lexer::KeywordKind::*;
use fpp_lexer::TokenKind::*;

use super::P;

impl<'a> Parser<'a> {
    pub(super) fn def_action(&mut self) -> ParseResult<DefAction> {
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
    /// (choice ~> ident) ~! (lbrace ~> ifToken ~> node(ident)) ~! node(transitionExpr) ~!
    ///   (elseToken ~> node(transitionExpr)) <~! rbrace
    /// ```
    pub(super) fn def_choice(&mut self) -> ParseResult<DefChoice> {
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

    pub(super) fn def_guard(&mut self) -> ParseResult<DefGuard> {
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

    pub(super) fn def_signal(&mut self) -> ParseResult<DefSignal> {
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
    pub(super) fn def_state(&mut self) -> ParseResult<DefState> {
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
                members: members.unwrap_or_default().into(),
            })
        })
    }

    /// `state ~> (machine ~> ident) ~! opt(lbrace ~>! stateMachineMembers <~! rbrace)`
    pub(super) fn def_state_machine(&mut self) -> ParseResult<DefStateMachine> {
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

    /// `doToken ~>! lbrace ~>! elementSequence(node(ident), comma) <~! rbrace`
    pub(super) fn do_expr(&mut self) -> ParseResult<DoExpr> {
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

    /// `initial ~> node(transitionExpr)`
    pub(super) fn spec_initial_transition(&mut self) -> ParseResult<SpecInitialTransition> {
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
    pub(super) fn spec_state_entry(&mut self) -> ParseResult<SpecStateEntry> {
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
    pub(super) fn spec_state_exit(&mut self) -> ParseResult<SpecStateExit> {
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

    /// `(on ~> node(ident)) ~! opt(ifToken ~> node(ident)) ~ transitionOrDo`
    pub(super) fn spec_state_transition(&mut self) -> ParseResult<SpecStateTransition> {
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

    pub(super) fn state_machine_member_node(&mut self) -> ParseResult<StateMachineMember> {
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

    pub(in crate::parser) fn state_machine_members_production(
        &mut self,
    ) -> ParseResult<Vec<StateMachineMember>> {
        self.scope(|p| p.annotated_element_sequence(P::state_machine_member_node, Semi))
    }

    pub(super) fn state_member_node(&mut self) -> ParseResult<StateMember> {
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

    pub(in crate::parser) fn state_members_production(&mut self) -> ParseResult<Vec<StateMember>> {
        self.scope(|p| p.nested(|p| p.annotated_element_sequence(P::state_member_node, Semi)))
    }

    /// `opt(doExpr) ~ (enter ~> node(qualIdent))`
    pub(super) fn transition_expr(&mut self) -> ParseResult<TransitionExpr> {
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
    pub(super) fn transition_or_do(&mut self) -> ParseResult<TransitionOrDo> {
        self.scope(|p| {
            alt!(
                p,
                p.transition_expr().map(TransitionOrDo::Transition),
                p.do_expr().map(TransitionOrDo::Do),
            )
        })
    }
}
