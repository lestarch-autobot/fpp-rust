//! Port kinds and displayable types.

use crate::analysis::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{Direction, PortInstance, PortInstanceType, Symbol, Type};
use fpp_ast::FormalParam;
use fpp_core::{Span, Spanned};

impl Analysis {
    /// Checks whether a port instance is the specified general port
    pub fn is_general_port(
        &self,
        pi: &PortInstance,
        direction: Direction,
        port_type_name: &str,
    ) -> bool {
        match (pi.get_type(), pi.get_direction()) {
            (Some(PortInstanceType::DefPort(def)), Some(d)) => {
                self.get_qualified_name(&Symbol::Port(def)) == port_type_name && d == direction
            }
            _ => false,
        }
    }

    /// Gets the reason for a non-displayable type at an AST node id, as the
    /// chain of locations that leads from the node to the definition that is not
    /// displayable.
    pub fn get_reason_for_non_displayable_type_at(
        &self,
        node: fpp_core::Node,
    ) -> Vec<(Span, String)> {
        let element_reason = |node: fpp_core::Node| {
            let mut reason = vec![(
                node.span(),
                "because this type is not displayable".to_string(),
            )];
            reason.extend(self.get_reason_for_non_displayable_type_at(node));
            reason
        };
        match self.type_map.get(&node).map(|t| t.as_ref()) {
            Some(Type::Alias(ty)) => element_reason(ty.node.type_name.node_id),
            Some(Type::Array(ty)) => element_reason(ty.node.elt_type.node_id),
            Some(Type::Vector(ty)) => element_reason(ty.node.elt_type.node_id),
            Some(Type::Struct(ty)) => {
                match ty.node.members.iter().find(|m| {
                    !self
                        .type_map
                        .get(&m.type_name.node_id)
                        .is_none_or(|t| t.is_displayable())
                }) {
                    Some(member) => element_reason(member.type_name.node_id),
                    None => Vec::new(),
                }
            }
            Some(ty) => match ty.def_node_id() {
                Some(def_node) => vec![(def_node.span(), "Type is defined here".to_string())],
                None => Vec::new(),
            },
            None => Vec::new(),
        }
    }

    /// Checks for a displayable type
    pub fn check_displayable_type(
        &self,
        node: fpp_core::Node,
        loc: Span,
        msg: &str,
    ) -> SemanticResult {
        match self.type_map.get(&node) {
            Some(ty) if ty.is_displayable() => Ok(()),
            Some(_) => Err(SemanticError::InvalidType {
                loc,
                msg: msg.to_string(),
                notes: self.get_reason_for_non_displayable_type_at(node),
            }),
            None => Ok(()),
        }
    }

    /// Checks that all parameters in a formal param list are displayable
    pub fn check_displayable_params(&self, params: &[FormalParam], msg: &str) -> SemanticResult {
        for param in params {
            self.check_displayable_type(param.type_name.node_id, param.type_name.span(), msg)?;
        }
        Ok(())
    }
}
