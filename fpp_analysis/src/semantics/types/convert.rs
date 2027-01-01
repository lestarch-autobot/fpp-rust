//! Type identity, conversion and common types, as `Type.scala` of the reference.

use super::{
    AliasType, AnonArrayType, AnonStructType, AnonVectorType, ArrayType, StructMember, StructType,
    Type,
};
use fpp_ast::FloatKind;
use fpp_core::Diagnostic;
use fpp_scala::collections::Collection;
use std::collections::{HashMap, HashSet};
use std::fmt::Debug;
use std::ops::Deref;
use std::sync::Arc;

impl Type {
    /// Check for type identity
    pub fn identical(t1: &Type, t2: &Type) -> bool {
        fpp_core::stack::grow(|| match (t1, t2) {
            (Type::PrimitiveInt(k1), Type::PrimitiveInt(k2)) => k1 == k2,
            (Type::Float(k1), Type::Float(k2)) => k1 == k2,
            (Type::Integer, Type::Integer) => true,
            (Type::Boolean, Type::Boolean) => true,
            _ => match (t1.def_node_id(), t2.def_node_id()) {
                (Some(n1), Some(n2)) => n1 == n2,
                _ => false,
            },
        })
    }

    /// Check for type convertibility: whether `from` is convertible to `to`,
    /// and if not, why not
    pub fn convert(from: &Arc<Type>, to: &Arc<Type>) -> TypeConversionResult {
        Type::may_be_converted(
            Type::underlying_type(from).deref(),
            Type::underlying_type(to).deref(),
        )
    }

    /// Check for type convertibility on a pair of canonical types
    ///
    /// The types are convertible if they are identical, or if one of the
    /// numeric, string, array, and struct rules applies to them and accepts
    /// them. A rule that applies but rejects the pair gives the reason.
    fn may_be_converted(t1: &Type, t2: &Type) -> TypeConversionResult {
        fpp_core::stack::grow(|| {
            assert!(t1.is_canonical());
            assert!(t2.is_canonical());

            let numeric = || (t1.is_convertible_to_numeric() && t2.is_numeric()).then_some(Ok(()));
            let string =
                || matches!((t1, t2), (Type::String(_), Type::String(_))).then_some(Ok(()));
            let array = || match (t1.as_anon_array(), t2.as_anon_array()) {
                (Some(anon_array1), Some(anon_array2)) => Some(
                    if ArrayType::sizes_match(anon_array1.size, anon_array2.size) {
                        Type::convert(&anon_array1.elt_type, &anon_array2.elt_type)
                            .map_err(|err| TypeConversionError::ArrayElement(Box::new(err)))
                    } else {
                        Err(TypeConversionError::ArraySizeMismatch {
                            from: anon_array1.size.expect("an unequal size"),
                            to: anon_array2.size.expect("an unequal size"),
                        })
                    },
                ),
                (_, Some(anon_array2)) => Some(if t1.is_promotable_to_array() {
                    Type::may_be_converted(t1, Type::underlying_type(&anon_array2.elt_type).deref())
                        .map_err(|err| {
                            TypeConversionError::ArrayElementDuringPromotion(Box::new(err))
                        })
                } else {
                    Err(TypeConversionError::NotPromotableToArray(Box::new(
                        t1.clone(),
                    )))
                }),
                _ => None,
            };
            // The length of a vector is part of its value and not of its type: a
            // value with too many elements does not convert
            // (`AnonVectorValue::convert_to_vector`)
            let vector = || {
                let (vector1, vector2) = (t1.as_anon_vector()?, t2.as_anon_vector()?);
                match (&vector1.elt_type, &vector2.elt_type) {
                    (None, _) => Some(Ok(())),
                    (Some(_), None) => None,
                    (Some(elt_type1), Some(elt_type2)) => Some(
                        Type::convert(elt_type1, elt_type2)
                            .map_err(|err| TypeConversionError::VectorElement(Box::new(err))),
                    ),
                }
            };
            let struct_ = || {
                // A member of t1 exists in the members of t2, with a type that it
                // converts to
                let member_exists_in =
                    |members: &AnonStructType, (name, member_type1): &StructMember| {
                        let Some(member_type2) = members.get_member(name) else {
                            return Err(TypeConversionError::MissingStructMember(name.clone()));
                        };
                        Type::convert(member_type1, member_type2).map_err(|err| {
                            TypeConversionError::StructMember {
                                name: name.clone(),
                                err: Box::new(err),
                            }
                        })
                    };
                match (t1.as_anon_struct(), t2.as_anon_struct()) {
                    (Some(anon_struct1), Some(anon_struct2)) => Some(
                        anon_struct1
                            .members
                            .iter()
                            .try_for_each(|member| member_exists_in(anon_struct2, member)),
                    ),
                    (_, Some(anon_struct2)) => Some(if t1.is_promotable_to_struct() {
                        // t1 converts to the type of every member of t2
                        anon_struct2
                            .members
                            .iter()
                            .try_for_each(|(name, member_type2)| {
                                Type::may_be_converted(
                                    t1,
                                    Type::underlying_type(member_type2).deref(),
                                )
                                .map_err(|err| {
                                    TypeConversionError::StructMember {
                                        name: name.clone(),
                                        err: Box::new(err),
                                    }
                                })
                            })
                    } else {
                        Err(TypeConversionError::NotPromotableToStruct(Box::new(
                            t1.clone(),
                        )))
                    }),
                    _ => None,
                }
            };

            if Type::identical(t1, t2) {
                return Ok(());
            }
            // Replace each range type with its base type
            let range = || match (t1, t2) {
                (Type::Range(r1), _) => Some(Type::may_be_converted(
                    Type::underlying_type(&r1.base_type).deref(),
                    t2,
                )),
                (_, Type::Range(r2)) => Some(Type::may_be_converted(
                    t1,
                    Type::underlying_type(&r2.base_type).deref(),
                )),
                _ => None,
            };
            numeric()
                .or_else(string)
                .or_else(array)
                .or_else(vector)
                .or_else(struct_)
                .or_else(range)
                .unwrap_or_else(|| {
                    Err(TypeConversionError::Mismatch {
                        from: Box::new(t1.clone()),
                        to: Box::new(t2.clone()),
                    })
                })
        })
    }

    /// Compute the common type for a pair of types
    ///
    /// The rules are tried in order, and the first one that gives a type wins.
    pub fn common_type(t1_a: &Arc<Type>, t2_a: &Arc<Type>) -> Option<Arc<Type>> {
        fpp_core::stack::grow(|| {
            let (t1, t2) = (t1_a, t2_a);
            let rules: [CommonTypeRule; 9] = [
                Type::common_type_identical,
                Type::common_type_alias,
                Type::common_type_numeric,
                Type::common_type_string,
                Type::common_type_enumeration,
                Type::common_type_array,
                Type::common_type_vector,
                Type::common_type_struct,
                Type::common_type_range,
            ];
            rules.iter().find_map(|rule| rule(t1, t2))
        })
    }

    fn common_type_identical(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        Type::identical(t1, t2).then(|| t1.clone())
    }

    fn common_type_alias(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        fn lca(a: &Arc<Type>, b: &Arc<Type>) -> Option<Arc<Type>> {
            /// The ancestors of a type in the alias hierarchy, youngest first
            fn get_ancestors(t: &Arc<Type>) -> Vec<Arc<Type>> {
                let mut ancestors = vec![t.clone()];
                let mut t = t.clone();
                while let Type::Alias(AliasType { alias_type, .. }) = t.deref() {
                    let parent = alias_type.clone();
                    ancestors.push(parent.clone());
                    t = parent;
                }
                ancestors
            }
            let ancestors_of_a = get_ancestors(a);
            let ancestors_of_b = get_ancestors(b);
            // Traverse the ancestry of 'b' until we find a common ancestor with 'a'
            ancestors_of_b
                .into_iter()
                .find(|bi| ancestors_of_a.iter().any(|ai| Type::identical(ai, bi)))
        }

        // Apply this rule if either of t1 and t2 is an alias type
        if !t1.is_canonical() || !t2.is_canonical() {
            match lca(t1, t2) {
                // If there is a least common ancestor, then use it
                Some(c) => Some(c),
                // Otherwise use the common type of the underlying types
                None => Type::common_type(&Type::underlying_type(t1), &Type::underlying_type(t2)),
            }
        } else {
            None
        }
    }

    fn common_type_numeric(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        if (t1.is_float() && t2.is_numeric()) || (t1.is_numeric() && t2.is_float()) {
            Some(Arc::new(Type::Float(FloatKind::F64)))
        } else if t1.is_numeric() && t2.is_numeric() {
            Some(Arc::new(Type::Integer))
        } else {
            None
        }
    }

    fn common_type_string(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        match (t1.deref(), t2.deref()) {
            (Type::String(_), Type::String(_)) => Some(Arc::new(Type::String(None))),
            _ => None,
        }
    }

    fn common_type_enumeration(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        match (t1.deref(), t2.deref()) {
            (Type::Enum(ty), _) => {
                Type::common_type(&Arc::new(Type::PrimitiveInt(ty.rep_type)), t2)
            }
            (_, Type::Enum(ty)) => {
                Type::common_type(t1, &Arc::new(Type::PrimitiveInt(ty.rep_type)))
            }
            _ => None,
        }
    }

    fn common_type_array(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        /// Handle the case of a single anonymous array in either position
        fn single_anon_array(anon_array: &AnonArrayType, other: &Arc<Type>) -> Option<Arc<Type>> {
            if other.is_promotable_to_array() {
                let elt_type = Type::common_type(other, &anon_array.elt_type)?;
                Some(Arc::new(Type::AnonArray(AnonArrayType {
                    size: anon_array.size,
                    elt_type,
                })))
            } else {
                None
            }
        }
        match (t1.deref(), t2.deref()) {
            (_, Type::Array(array2)) => {
                Type::common_type(t1, &Arc::new(Type::AnonArray(array2.anon_array.clone())))
            }
            (Type::Array(array1), _) => {
                Type::common_type(&Arc::new(Type::AnonArray(array1.anon_array.clone())), t2)
            }
            (Type::AnonArray(anon_array1), Type::AnonArray(anon_array2)) => {
                if ArrayType::sizes_match(anon_array1.size, anon_array2.size) {
                    let size = ArrayType::common_size(anon_array1.size, anon_array2.size);
                    let elt_type = Type::common_type(&anon_array1.elt_type, &anon_array2.elt_type)?;
                    Some(Arc::new(Type::AnonArray(AnonArrayType { size, elt_type })))
                } else {
                    None
                }
            }
            (_, Type::AnonArray(anon_array)) => single_anon_array(anon_array, t1),
            (Type::AnonArray(anon_array), _) => single_anon_array(anon_array, t2),
            _ => None,
        }
    }

    fn common_type_vector(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        let elt_type = match (
            &t1.as_anon_vector()?.elt_type,
            &t2.as_anon_vector()?.elt_type,
        ) {
            (Some(elt_type1), Some(elt_type2)) => Some(Type::common_type(elt_type1, elt_type2)?),
            (elt_type1, elt_type2) => elt_type1.clone().or_else(|| elt_type2.clone()),
        };
        Some(Arc::new(Type::AnonVector(AnonVectorType { elt_type })))
    }

    /// Replace each range type with its base type
    fn common_type_range(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        match (t1.deref(), t2.deref()) {
            (Type::Range(range), _) => Type::common_type(&range.base_type, t2),
            (_, Type::Range(range)) => Type::common_type(t1, &range.base_type),
            _ => None,
        }
    }

    fn common_type_struct(t1: &Arc<Type>, t2: &Arc<Type>) -> Option<Arc<Type>> {
        /// Handle the case of two anonymous structs
        fn two_anon_structs(
            anon_struct1: &AnonStructType,
            anon_struct2: &AnonStructType,
        ) -> Option<Arc<Type>> {
            // The type of the first member of each name of t2
            let mut t2_types: HashMap<&str, &Arc<Type>> = HashMap::new();
            for (name, ty) in &anon_struct2.members {
                t2_types.entry(name.as_str()).or_insert(ty);
            }
            // Resolve a member of t1 against the corresponding member of t2, if
            // it exists
            let resolve_t1_member = |member: &StructMember| {
                let (name1, ty1) = member;
                match t2_types.get(name1.as_str()) {
                    Some(ty2) => Some((name1.clone(), Type::common_type(ty1, ty2)?)),
                    None => Some(member.clone()),
                }
            };
            // Resolve each member of t1 against the corresponding member of t2,
            // if it exists
            let t1_resolved_members =
                StructType::resolve_members(resolve_t1_member, &anon_struct1.members)?;
            // The members are Scala `Map`s from names to types, and the
            // result is `t1ResolvedMembers ++ members2.filter(pred)`
            // (Type.scala:560-561). The order of a member list (that of
            // insertion or of iteration) and its length tell the history of
            // its map as far as the order of the concatenation depends on it.
            fn map_of(members: &[StructMember]) -> Collection<&str> {
                let mut map = Collection::new();
                for (name, _) in members {
                    map.insert(name.as_str(), fpp_scala::hash::string_hash(name));
                }
                map
            }
            let mut names = map_of(&t1_resolved_members);
            let mut t2_resolved_names = map_of(&anon_struct2.members);
            let t1_names: HashSet<&str> = t1_resolved_members
                .iter()
                .map(|(name, _)| name.as_str())
                .collect();
            t2_resolved_names.filter(|name| !t1_names.contains(name));
            names.concat_map(t2_resolved_names);
            // The first member of each name, those of t1 first
            let mut members: HashMap<&str, &StructMember> = HashMap::new();
            for member in t1_resolved_members.iter().chain(&anon_struct2.members) {
                members.entry(member.0.as_str()).or_insert(member);
            }
            Some(Arc::new(Type::AnonStruct(AnonStructType {
                members: names
                    .into_ordered()
                    .into_iter()
                    .filter_map(|name| members.get(name).map(|member| (*member).clone()))
                    .collect(),
            })))
        }
        /// Handle the case of a single anonymous struct in either position
        fn single_anon_struct(
            anon_struct: &AnonStructType,
            other: &Arc<Type>,
        ) -> Option<Arc<Type>> {
            if other.is_promotable_to_struct() {
                // Resolve a member of t2 against t1
                let resolve_member =
                    |(name, t): &StructMember| Some((name.clone(), Type::common_type(other, t)?));
                // Resolve all members of t2 against t1
                let resolved_members =
                    StructType::resolve_members(resolve_member, &anon_struct.members)?;
                Some(Arc::new(Type::AnonStruct(AnonStructType {
                    members: resolved_members,
                })))
            } else {
                None
            }
        }
        match (t1.deref(), t2.deref()) {
            (_, Type::Struct(struct2)) => {
                Type::common_type(t1, &Arc::new(Type::AnonStruct(struct2.anon_struct.clone())))
            }
            (Type::Struct(struct1), _) => {
                Type::common_type(&Arc::new(Type::AnonStruct(struct1.anon_struct.clone())), t2)
            }
            (Type::AnonStruct(anon_struct1), Type::AnonStruct(anon_struct2)) => {
                two_anon_structs(anon_struct1, anon_struct2)
            }
            (_, Type::AnonStruct(anon_struct)) => single_anon_struct(anon_struct, t1),
            (Type::AnonStruct(anon_struct), _) => single_anon_struct(anon_struct, t2),
            _ => None,
        }
    }
}

/// A rule of [`Type::common_type`]: the common type of a pair of types, if the
/// rule applies to them
type CommonTypeRule = fn(&Arc<Type>, &Arc<Type>) -> Option<Arc<Type>>;

/// Why a type is not convertible to another type. Each case is reported as a
/// note on the error that the failed conversion causes.
#[derive(Debug)]
pub enum TypeConversionError {
    /// The array sizes do not match
    ArraySizeMismatch { from: usize, to: usize },
    /// A single value promoted to an array does not convert to the element type
    ArrayElementDuringPromotion(Box<TypeConversionError>),
    /// The element type of an array does not convert
    ArrayElement(Box<TypeConversionError>),
    /// The element type of a vector does not convert
    VectorElement(Box<TypeConversionError>),
    /// The type is not promotable to an array type
    NotPromotableToArray(Box<Type>),
    /// The type is not promotable to a struct type
    NotPromotableToStruct(Box<Type>),
    /// A member of the struct type converted from is not a member of the struct
    /// type converted to
    MissingStructMember(String),
    /// The type of a struct member does not convert
    StructMember {
        name: String,
        err: Box<TypeConversionError>,
    },
    /// The types are not convertible
    Mismatch { from: Box<Type>, to: Box<Type> },
}

impl TypeConversionError {
    /// Whether the conversion fails because of the size of an array
    pub(crate) fn is_of_a_size(&self) -> bool {
        match self {
            TypeConversionError::ArraySizeMismatch { .. } => true,
            TypeConversionError::ArrayElementDuringPromotion(err)
            | TypeConversionError::ArrayElement(err)
            | TypeConversionError::VectorElement(err)
            | TypeConversionError::StructMember { err, .. } => err.is_of_a_size(),
            TypeConversionError::NotPromotableToArray(_)
            | TypeConversionError::NotPromotableToStruct(_)
            | TypeConversionError::MissingStructMember(_)
            | TypeConversionError::Mismatch { .. } => false,
        }
    }

    /// Adds the notes explaining this conversion failure to a diagnostic
    pub fn annotate(&self, diagnostic: Diagnostic) -> Diagnostic {
        match self {
            TypeConversionError::ArraySizeMismatch { from, to } => {
                diagnostic.editor_note(format!("array sizes do not match {} != {}", from, to))
            }
            TypeConversionError::ArrayElement(err) => {
                err.annotate(diagnostic.editor_note("array element type cannot be converted"))
            }
            TypeConversionError::VectorElement(err) => {
                err.annotate(diagnostic.editor_note("vector element type cannot be converted"))
            }
            TypeConversionError::ArrayElementDuringPromotion(err) => err
                .annotate(diagnostic.editor_note("single element could not be promoted to array")),
            TypeConversionError::NotPromotableToArray(ty) => {
                diagnostic.editor_note(format!("{} cannot be promoted to array", ty))
            }
            TypeConversionError::NotPromotableToStruct(ty) => {
                diagnostic.editor_note(format!("{} cannot be promoted to struct", ty))
            }
            TypeConversionError::MissingStructMember(name) => {
                diagnostic.editor_note(format!("no member `{}` in the struct type", name))
            }
            TypeConversionError::StructMember { name, err } => err.annotate(
                diagnostic
                    .editor_note(format!("struct member `{}` type cannot be converted", name)),
            ),
            TypeConversionError::Mismatch { from, to } => {
                diagnostic.editor_note(format!("{} cannot be converted to {}", from, to))
            }
        }
    }
}

/// Whether a type converts to another, and if not, why not
pub type TypeConversionResult = Result<(), TypeConversionError>;
