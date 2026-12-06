//! Checks and conversions that do not read the state of the analysis.

use crate::analysis::{Analysis, IdMap};
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{QualifiedName, SymbolInterface, Type, TypeConversionError};
use fpp_ast::{FormalParam, FormalParamKind, QueueFull};
use fpp_core::{Span, Spanned};
use num_bigint::BigInt;
use rustc_hash::FxHashMap as HashMap;
use std::sync::Arc;

// The functions of the analysis that do not read its state
impl Analysis {
    /// Adds a dictionary element mapped by ID, returning the new default ID
    pub fn add_element_to_id_map<T, M: IdMap<T>>(
        map: &mut M,
        id: BigInt,
        element: T,
        get_loc: impl Fn(&T) -> Span,
    ) -> SemanticResult<BigInt> {
        match map.get(&id) {
            // Element already there: report the error
            Some(prev) => Err(SemanticError::DuplicateIdValue {
                value: Analysis::display_id_value(&id),
                loc: get_loc(&element),
                prev_loc: get_loc(prev),
            }),
            // New element: compute the new map and the new default ID
            None => {
                let next = &id + 1;
                map.insert(id, element);
                Ok(next)
            }
        }
    }

    /// Checks for duplicate names in a dictionary
    pub fn check_dictionary_names<T, M: IdMap<T>>(
        dictionary: &M,
        kind: &str,
        get_name: impl Fn(&T) -> String,
        get_loc: impl Fn(&T) -> Span,
    ) -> SemanticResult {
        let mut seen: HashMap<String, Span> = HashMap::default();
        for value in dictionary.values_in_order() {
            let name = get_name(value);
            let loc = get_loc(value);
            if let Some(prev_loc) = seen.insert(name.clone(), loc) {
                return Err(SemanticError::DuplicateDictionaryName {
                    kind: kind.to_string(),
                    name,
                    loc,
                    prev_loc,
                });
            }
        }
        Ok(())
    }

    /// Compute the common type for two types
    pub(crate) fn common_type(
        t1: &Arc<Type>,
        t2: &Arc<Type>,
        error_loc: Span,
    ) -> SemanticResult<Arc<Type>> {
        match Type::common_type(t1, t2) {
            None => Err(SemanticError::TypeMismatch {
                loc: error_loc,
                msg: format!("cannot compute common type of {} and {}", t1, t2),
                reason: None,
            }),
            Some(t) => Ok(t),
        }
    }

    /// Check for duplicate node
    pub fn check_for_duplicate_node<T: Spanned>(
        get_name: impl Fn(&T) -> &str,
        error: impl Fn(String, Span, Span) -> SemanticError,
        nodes: &[T],
    ) -> SemanticResult {
        let mut map: HashMap<&str, Span> = HashMap::default();
        for node in nodes {
            let name = get_name(node);
            match map.get(name) {
                None => {
                    map.insert(name, node.span());
                }
                Some(prev_loc) => return Err(error(name.to_string(), node.span(), *prev_loc)),
            }
        }
        Ok(())
    }

    /// Check for duplicate struct member
    pub fn check_for_duplicate_struct_member<T: Spanned>(
        get_name: impl Fn(&T) -> &str,
        nodes: &[T],
    ) -> SemanticResult {
        Analysis::check_for_duplicate_node(
            get_name,
            |name, loc, prev_loc| SemanticError::DuplicateStructMember {
                name,
                loc,
                prev_loc,
            },
            nodes,
        )
    }

    /// Check for duplicate parameter
    pub fn check_for_duplicate_parameter(nodes: &[FormalParam]) -> SemanticResult {
        fn get_name(param: &FormalParam) -> &str {
            &param.name.data
        }
        Analysis::check_for_duplicate_node(
            get_name,
            |name, loc, prev_loc| SemanticError::DuplicateParameter {
                name,
                loc,
                prev_loc,
            },
            nodes,
        )
    }

    /// Compute a format from a format string and a list of types
    pub fn compute_format(
        node: &fpp_ast::LitString,
        ts: &[Arc<Type>],
    ) -> SemanticResult<crate::semantics::Format> {
        use crate::semantics::{Field, Parser};
        let loc = node.span();
        let format = Parser::parse_node(node)?;
        // Check the size
        if format.fields.len() < ts.len() {
            return Err(SemanticError::InvalidFormatString {
                loc,
                msg: "missing replacement field".to_string(),
                context: None,
                field_loc: None,
            });
        }
        if format.fields.len() > ts.len() {
            return Err(SemanticError::InvalidFormatString {
                loc,
                msg: "too many replacement fields".to_string(),
                context: None,
                field_loc: Some(format.fields[ts.len()].1),
            });
        }
        // Check each numeric field against its type
        for (t, (field, field_loc, _)) in ts.iter().zip(format.fields.iter()) {
            let error = |msg: String| SemanticError::InvalidFormatString {
                loc,
                msg,
                context: None,
                field_loc: Some(*field_loc),
            };
            let u = Type::underlying_type(t);
            if field.is_integer() && !u.is_int() {
                return Err(error(format!("{t} is not an integer type")));
            }
            if let Field::Rational {
                precision: Some(precision),
                ..
            } = field
                && Field::exceeds_max_precision(precision)
            {
                return Err(error(format!(
                    "precision value {precision} is out of range"
                )));
            }
            if field.is_rational() && !u.is_float() {
                return Err(error(format!("{t} is not a floating-point type")));
            }
        }
        Ok(format.into())
    }

    /// Convert one type to another
    pub fn convert_types(loc: Span, from: &Arc<Type>, to: &Arc<Type>) -> SemanticResult<Arc<Type>> {
        match Type::convert(from, to) {
            Ok(()) => Ok(to.clone()),
            Err(reason) => Err(SemanticError::TypeMismatch {
                loc,
                msg: format!("cannot convert {} to {}", from, to),
                reason: match reason {
                    // The message already names the two types
                    TypeConversionError::Mismatch { .. } => None,
                    reason => Some(Box::new(reason)),
                },
            }),
        }
    }

    /// Convert a value to a type (`Analysis.convertValueToType`). The types
    /// are checked to convert before the reference calls this, so it throws
    /// where the value does not convert: a number or a string does not
    /// promote to an alias of an array or struct type (see
    /// `Value::promote_to_aggregate`).
    pub fn convert_value_to_type(
        loc: Span,
        v: &crate::semantics::Value,
        ty: &Arc<Type>,
    ) -> SemanticResult<crate::semantics::Value> {
        v.convert(ty).ok_or_else(|| {
            SemanticError::TypeMismatch {
                loc,
                msg: format!("cannot convert value {v} to type {ty}"),
                reason: None,
            }
            .reference_internal_error(format_args!("cannot convert value {v} to type {ty}"))
        })
    }

    /// Gets the number of ref params in a formal param list
    pub fn get_num_ref_params(params: &[FormalParam]) -> usize {
        params
            .iter()
            .filter(|p| matches!(p.kind, FormalParamKind::Ref))
            .count()
    }

    /// Gets a queue full behavior from an AST node
    pub fn get_queue_full(opt: &Option<QueueFull>) -> QueueFull {
        opt.clone().unwrap_or(QueueFull::Assert)
    }

    /// Displays an ID value
    pub fn display_id_value(value: &BigInt) -> String {
        format!("({} dec, {:X} hex)", value, value)
    }

    /// Gets the qualified name of a symbol from a parent-symbol map
    pub fn get_qualified_name_from_map<S: SymbolInterface + Eq + std::hash::Hash>(
        parent_symbol_map: &HashMap<S, S>,
        symbol: &S,
    ) -> QualifiedName {
        let mut parts = vec![symbol.name().data.clone()];
        let mut current = symbol;
        while let Some(parent) = parent_symbol_map.get(current) {
            parts.push(parent.name().data.clone());
            current = parent;
        }
        parts.reverse();
        parts.into()
    }
}
