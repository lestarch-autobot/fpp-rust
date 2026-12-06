use crate::Analysis;
use crate::errors::SemanticResult;
use crate::semantics::{Type, Value};
use fpp_ast::{Expr, SpecParam};
use fpp_core::{Span, Spanned};
use num_bigint::BigInt;
use std::sync::Arc;

/// An FPP parameter
#[derive(Debug, Clone)]
pub struct Param {
    pub node: Arc<SpecParam>,
    pub param_type: Arc<Type>,
    pub default: Option<Value>,
    pub set_opcode: BigInt,
    pub save_opcode: BigInt,
    pub is_external: bool,
}

/// A parameter ID
pub type ParamId = BigInt;

impl Param {
    /// Gets the name of the parameter
    pub fn get_name(&self) -> &str {
        &self.node.name.data
    }

    /// Gets the location of the parameter
    pub fn get_loc(&self) -> Span {
        self.node.span()
    }

    /// Creates a parameter from a parameter specifier.
    ///
    /// Returns the new default opcode.
    pub fn from_spec_param(
        a: &Analysis,
        node: &SpecParam,
        default_opcode: BigInt,
    ) -> SemanticResult<(Param, BigInt)> {
        let param_type = a
            .type_map
            .get(&node.type_name.node_id)
            .cloned()
            .expect("FinalizeTypeDefs finalized the type of the node");
        let compute_default_value = |default: &Expr| -> SemanticResult<Option<Value>> {
            if let Some(default_type) = a.type_map.get(&default.node_id) {
                Analysis::convert_types(default.span(), default_type, &param_type)?;
            }
            a.value_map
                .get(&default.node_id)
                .map(|v| Analysis::convert_value_to_type(default.span(), v, &param_type))
                .transpose()
        };
        let compute_opcode = |int_opt: Option<BigInt>, default_opcode: BigInt| match int_opt {
            Some(i) => (i, default_opcode),
            None => {
                let next = &default_opcode + 1;
                (default_opcode, next)
            }
        };
        let default = match &node.default {
            Some(default) => compute_default_value(default)?,
            None => None,
        };
        let set_opcode_opt = a.get_nonnegative_big_int_value_opt(&node.set_opcode)?;
        let save_opcode_opt = a.get_nonnegative_big_int_value_opt(&node.save_opcode)?;
        a.check_displayable_type(
            node.type_name.node_id,
            node.type_name.span(),
            "type of parameter is not displayable",
        )?;
        let (set_opcode, default_opcode1) = compute_opcode(set_opcode_opt, default_opcode);
        let (save_opcode, default_opcode2) = compute_opcode(save_opcode_opt, default_opcode1);
        Ok((
            Param {
                node: Arc::new(node.clone()),
                param_type,
                default,
                set_opcode,
                save_opcode,
                is_external: node.is_external,
            },
            default_opcode2,
        ))
    }
}
