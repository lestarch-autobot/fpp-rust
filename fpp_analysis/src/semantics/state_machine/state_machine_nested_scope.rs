use crate::errors::SemanticResult;
use crate::semantics::state_machine::{
    StateMachineNameGroup, StateMachineScope, StateMachineSymbol,
};
use rustc_hash::FxHashMap as HashMap;

/// A stack of scopes
#[derive(Debug, Clone)]
pub struct StateMachineNestedScope {
    scopes: Vec<StateMachineScope>,
    /// For each name, the places in `scopes` of the scopes that have it and
    /// in which name group, innermost last. A use in a state nested `n` deep
    /// is then resolved without a walk over `n` scopes.
    index: HashMap<String, Vec<(usize, StateMachineNameGroup)>>,
}

impl StateMachineNestedScope {
    /// Create an empty NestedScope
    pub fn empty() -> StateMachineNestedScope {
        StateMachineNestedScope {
            scopes: vec![StateMachineScope::empty()],
            index: HashMap::default(),
        }
    }

    /// Push a new scope onto the stack
    pub fn push(&mut self, scope: StateMachineScope) {
        let at = self.scopes.len();
        for (name_group, names) in scope.iter() {
            for (name, _) in names.iter() {
                let places = self.index.entry(name.clone()).or_default();
                places.push((at, name_group));
            }
        }
        self.scopes.push(scope);
    }

    /// Pop a scope off the stack. The popped scope is returned, so the caller
    /// can store it in the symbol scope map.
    pub fn pop(&mut self) -> StateMachineScope {
        let scope = self.scopes.pop().expect("empty scope stack");
        let at = self.scopes.len();
        for (_, names) in scope.iter() {
            for (name, _) in names.iter() {
                if let Some(places) = self.index.get_mut(name.as_str()) {
                    places.retain(|(place, _)| *place != at);
                    if places.is_empty() {
                        self.index.remove(name.as_str());
                    }
                }
            }
        }
        scope
    }

    /// Put a name and symbol into the map.
    pub fn put(
        &mut self,
        name_group: StateMachineNameGroup,
        symbol: StateMachineSymbol,
    ) -> SemanticResult {
        let at = self.scopes.len() - 1;
        let name = symbol.get_unqualified_name().to_string();
        let scope = self.scopes.last_mut().expect("empty scope stack");
        scope.put(name_group, symbol)?;
        self.index.entry(name).or_default().push((at, name_group));
        Ok(())
    }

    /// Get a relative or absolute symbol from the nested scope
    pub fn get(
        &self,
        is_absolute: bool,
        name_group: StateMachineNameGroup,
        name: &str,
    ) -> Option<StateMachineSymbol> {
        match is_absolute {
            false => self.get_relative(name_group, name),
            true => self.get_absolute(name_group, name),
        }
    }

    /// Get a relative symbol from the nested scope. Start searching at the
    /// bottom of the stack, working upwards. Return None if the name is not there.
    pub fn get_relative(
        &self,
        name_group: StateMachineNameGroup,
        name: &str,
    ) -> Option<StateMachineSymbol> {
        let places = self.index.get(name)?;
        let (at, _) = places.iter().rev().find(|(_, ng)| *ng == name_group)?;
        self.scopes[*at].get(name_group, name)
    }

    /// Get an absolute symbol from the nested scope. Start searching at
    /// the top of the stack. Return None if the name is not there
    pub fn get_absolute(
        &self,
        name_group: StateMachineNameGroup,
        name: &str,
    ) -> Option<StateMachineSymbol> {
        self.scopes
            .first()
            .and_then(|scope| scope.get(name_group, name))
    }

    /// Get the innermost nested scope
    pub fn inner_scope(&self) -> &StateMachineScope {
        self.scopes.last().expect("empty scope stack")
    }

    /// Get the outmost nested scope (the global scope)
    pub fn global_scope(&self) -> StateMachineNestedScope {
        let mut global = StateMachineNestedScope {
            scopes: vec![],
            index: HashMap::default(),
        };
        global.push(self.scopes.first().expect("empty scope stack").clone());
        global
    }
}
