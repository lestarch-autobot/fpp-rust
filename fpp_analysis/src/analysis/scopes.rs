//! Scopes, symbols and template expansions.

use crate::analysis::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{
    NameGroup, NestedScope, Scope, ScopeOwner, Symbol, SymbolInterface, TemplateExpansion, Type,
};
use fpp_ast::Expr;
use fpp_core::{Span, Spanned};
use std::sync::Arc;

// Helpers for symbol lookup in scopes and template expansions, and for the
// passes
impl Analysis {
    /// The shared "unknown" type used when a type use fails to resolve.
    ///
    /// The use has been reported as an error; the unknown type gives its type
    /// name an entry in the type map so the analysis can go on. This is a
    /// synthetic abstract type whose name, `<unknown>`, is not valid FPP
    /// syntax, so it can never collide with a user-defined type. It is created
    /// once and reused, so every unknown type is [`Type::identical`] to every
    /// other, which keeps a single unresolved use from cascading into spurious
    /// type mismatches downstream; a diagnostic that follows the one reporting
    /// the unresolved use may still name it. The `span`, the span of the first
    /// unresolved use, seeds the synthetic definition node the first time the
    /// type is created. A follow-on diagnostic can show that span as the
    /// location where the type is defined: the "type is defined here" note of
    /// a type that is not displayable points at the first unresolved use,
    /// which may be an unrelated type name elsewhere in the model.
    pub fn unknown_type(&mut self, span: Span) -> Arc<Type> {
        if let Some(ty) = &self.unknown_type {
            return ty.clone();
        }
        let node_id = fpp_core::Node::new(span);
        let ty = Arc::new(Type::Abs(Arc::new(crate::semantics::AbsType {
            node: Arc::new(fpp_ast::DefAbsType {
                node_id,
                name: fpp_ast::Name {
                    node_id,
                    data: "<unknown>".to_string(),
                },
            }),
        })));
        self.unknown_type = Some(ty.clone());
        ty
    }

    /// Gets the finalized type of a type-name use node.
    ///
    /// `FinalizeTypeDefs` records the finalized type of a definition at the
    /// definition node and at each type name that it visits. A type name
    /// that it does not visit, such as the operand of a `sizeof`, keeps the
    /// type that `CheckTypeUses` gave it, which may not be finalized (an
    /// array whose size is not known, a struct with no default value).
    /// Resolving the use through its definition node gives the finalized type
    /// in either case.
    pub fn get_finalized_type(&self, node: fpp_core::Node) -> Option<Arc<Type>> {
        let ty = self.type_map.get(&node)?.clone();
        match ty.def_node_id() {
            Some(def_node) => Some(self.type_map.get(&def_node).cloned().unwrap_or(ty)),
            None => Some(ty),
        }
    }

    /// The error for a use at `id` of a symbol of the wrong kind: `msg` says
    /// what the symbol is not, and the note points at its definition
    pub(crate) fn invalid_symbol(symbol: &Symbol, id: fpp_core::Node, msg: &str) -> SemanticError {
        SemanticError::InvalidSymbol {
            name: symbol.name().data.clone(),
            loc: id.span(),
            msg: msg.to_string(),
            def_loc: symbol.node().span(),
        }
    }

    /// Checks that the type of an expression converts to a numeric type, so
    /// that the expression has an integer value to read. `CheckExprTypes`
    /// leaves the expressions of a component instance definition and the port
    /// numbers of a connection unchecked; this check runs where their values
    /// are read. An expression with no type failed to type check, and that
    /// error is already reported.
    pub(crate) fn check_numeric_type(&self, e: &Expr) -> SemanticResult {
        match self.type_map.get(&e.node_id) {
            Some(t) if !t.is_numeric() && Type::convert(t, &Arc::new(Type::Integer)).is_err() => {
                let error = SemanticError::InvalidType {
                    loc: e.span(),
                    msg: format!("cannot convert {} to a numeric type", t),
                    notes: vec![],
                };
                // The reference reads the value with `Analysis.convertValueToType`
                Err(match self.value_map.get(&e.node_id) {
                    Some(v) => error.reference_internal_error(format_args!(
                        "cannot convert value {v} to type Integer"
                    )),
                    None => error,
                })
            }
            _ => Ok(()),
        }
    }

    /// Checks the type of an optional expression with
    /// [`Analysis::check_numeric_type`]
    pub(crate) fn check_numeric_type_opt(&self, e: &Option<Expr>) -> SemanticResult {
        match e {
            Some(e) => self.check_numeric_type(e),
            None => Ok(()),
        }
    }

    /// The symbol that [`crate::passes::EnterSymbols`] entered for a definition
    /// node.
    pub fn get_symbol<N: fpp_ast::AstNode>(&self, node: &N) -> Option<Symbol> {
        self.symbol_map.get(&node.id()).cloned()
    }

    /// The scope of a definition, or the global scope; `None` if the symbol
    /// opens no scope (a component instance, a constant)
    pub fn get_symbol_scope(&self, symbol: &Option<Symbol>) -> Option<&Scope> {
        self.get_scope(&symbol.clone().into())
    }

    /// Gets the scope of a symbol for resolving names, or `None` if the symbol
    /// opens no scope. Includes symbols defined by a template expansion: inside
    /// an expansion, a module the expansion defines has the scope of the
    /// definitions the expansion introduced.
    pub fn lookup_scope(&self, symbol: &Symbol) -> Option<&Scope> {
        self.local_scope(symbol)
            .or_else(|| self.symbol_scope_map.get(symbol))
    }

    /// The scope that `owner` opens, or `None` if it opens none: a symbol
    /// without a scope, or a node that is no template expansion specifier
    pub fn get_scope(&self, owner: &ScopeOwner) -> Option<&Scope> {
        match owner {
            ScopeOwner::Global => Some(&self.global_scope),
            ScopeOwner::Symbol(s) => self.lookup_scope(s),
            ScopeOwner::TemplateParams(node) => {
                Some(&self.template_expansion_map.get(node)?.param_scope)
            }
            ScopeOwner::TemplateExpansion(node) => {
                Some(&self.template_expansion_map.get(node)?.scope)
            }
        }
    }

    /// The scope open at one level of the nested scope stack: the analysis
    /// opens a level only for an owner with a scope
    pub(crate) fn open_scope(&self, owner: &ScopeOwner) -> &Scope {
        self.get_scope(owner)
            .expect("an open level of the nested scope stack has a scope")
    }

    /// The scope open at one level of the nested scope stack, for entering
    /// symbols into it
    pub fn get_scope_mut(&mut self, owner: &ScopeOwner) -> &mut Scope {
        match owner {
            ScopeOwner::Global => &mut self.global_scope,
            ScopeOwner::Symbol(s) => self
                .symbol_scope_map
                .get_mut(s)
                .unwrap_or_else(|| panic!("symbol {} does not have a scope", s.name().data)),
            ScopeOwner::TemplateParams(node) => &mut self.expansion_at_mut(*node).param_scope,
            ScopeOwner::TemplateExpansion(node) => &mut self.expansion_at_mut(*node).scope,
        }
    }

    /// Get a relative or absolute symbol from the nested scope. A relative name
    /// is looked up from the innermost scope outwards; an absolute name only in
    /// the outermost (global) scope.
    pub fn nested_scope_get(
        &self,
        is_absolute: bool,
        name_group: NameGroup,
        name: &str,
    ) -> Option<Symbol> {
        self.nested_scope.get(is_absolute, |owner| {
            self.open_scope(owner).get(name_group, name)
        })
    }

    /// Get a relative symbol from the nested scope
    pub fn symbol_get(&self, name_group: NameGroup, name: &str) -> Option<Symbol> {
        self.nested_scope_get(false, name_group, name)
    }

    /// Put a name and symbol into the innermost scope of the nested scope
    pub fn symbol_put(&mut self, name_group: NameGroup, symbol: Symbol) -> SemanticResult {
        let owner = self.nested_scope.inner_scope().clone();
        self.get_scope_mut(&owner).put(name_group, symbol)
    }

    /// The expansion of the template expansion specifier at `node`: `None`
    /// for a node that is no such specifier, and for a specifier that was
    /// not expanded (its template did not resolve)
    pub fn expansion_at(&self, node: fpp_core::Node) -> Option<&TemplateExpansion> {
        self.template_expansion_map.get(&node)
    }

    /// The expansion of a template expansion specifier that was expanded
    pub(crate) fn expanded(&self, node: fpp_core::Node) -> &TemplateExpansion {
        self.expansion_at(node)
            .expect("template expansion specifier has no expansion")
    }

    fn expansion_at_mut(&mut self, node: fpp_core::Node) -> &mut TemplateExpansion {
        self.template_expansion_map
            .get_mut(&node)
            .expect("template expansion specifier has no expansion")
    }

    /// The scope of a module defined by the expansion we are analyzing inside of.
    ///
    /// A module defined by an expansion is merged with a same-named module at the
    /// expansion site, so the scope in the symbol scope map holds both sets of
    /// members. A use inside the expansion must see only the members that the
    /// expansion introduced: otherwise a definition at the expansion site
    /// captures a use of a bound parameter and the argument is discarded.
    fn local_scope(&self, symbol: &Symbol) -> Option<&Scope> {
        let expansion = self.expanded(self.template_expansion?);
        expansion.local_scope_map.get(symbol)
    }

    /// The nested scope in effect at the point of a definition, built from
    /// scratch: the global scope, with the scope of each enclosing definition
    /// pushed on top
    pub fn nested_scope_at(&self, symbol: &Symbol) -> NestedScope {
        let mut nested_scope = match self.parent_symbol_map.get(symbol) {
            None => self.nested_scope.global_scope(),
            Some(parent) => self.nested_scope_at(parent),
        };
        // A definition without a brace-delimited body opens no scope
        if self.symbol_scope_map.contains_key(symbol) {
            nested_scope.push(ScopeOwner::Symbol(symbol.clone()));
        }
        nested_scope
    }
}
