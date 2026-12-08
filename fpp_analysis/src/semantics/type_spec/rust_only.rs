//! Tests without a counterpart in `TypeSpec.scala`.

use super::size_of::{SizeOf, size_of};
use crate::semantics::spec::*;
use crate::semantics::{SerializedSizeError, Type, Value};

// ---------------------------------------------------------------------------
// Rust-only
// ---------------------------------------------------------------------------

/// A serialized size is a product over the type's nesting depth, so it outgrows
/// an `i128` long before any single array size runs out of room: `array A = [2]
/// B` nested 128 deep is 2^128 bytes. Such a size is reported rather than
/// wrapping.
#[test]
fn size_of_too_large_to_represent() {
    with_test_ctx(|| {
        let SizeOf { a, .. } = size_of();

        // 2^126 still fits in an i128; one more doubling (2^127) does not
        let mut ty = boolean();
        for id in 0..126 {
            ty = array("A", anon_array(Some(2), ty), 200 + id);
        }
        assert_eq!(ty.serialized_size(&a), Ok(1i128 << 126));

        let too_large = array("A", anon_array(Some(2), ty.clone()), 400);
        assert_eq!(
            too_large.serialized_size(&a),
            Err(SerializedSizeError::TooLarge)
        );

        // An overflow anywhere below the top is reported at the top, not lost
        let outer = array("A", anon_array(Some(1), too_large), 401);
        assert_eq!(
            outer.serialized_size(&a),
            Err(SerializedSizeError::TooLarge)
        );

        // The struct arms accumulate with the same care: two members of 2^126
        // bytes each overflow their sum
        let two_members = struct_(
            "S",
            anon_struct(&[("m1", ty.clone()), ("m2", ty.clone())]),
            402,
            &[],
        );
        assert_eq!(
            two_members.serialized_size(&a),
            Err(SerializedSizeError::TooLarge)
        );

        // ... and so does one member repeated, which is a product
        let repeated_member = struct_("S2", anon_struct(&[("m1", ty)]), 403, &[("m1", 4)]);
        assert_eq!(
            repeated_member.serialized_size(&a),
            Err(SerializedSizeError::TooLarge)
        );
    });
}

#[test]
fn node_id_memo_identity() {
    with_test_ctx(|| {
        let e1 = enumeration("E", fpp_ast::IntegerKind::I32, 0);
        let e2 = enumeration("E", fpp_ast::IntegerKind::I32, 0);
        assert!(Type::identical(&e1, &e2), "same id -> identical");

        let e3 = enumeration("E", fpp_ast::IntegerKind::I32, 1);
        assert!(!Type::identical(&e1, &e3), "different id -> not identical");
    });
}

/// Two string types are not identical, whatever their sizes, so the common
/// type of two strings of the same size is the unsized string type.
#[test]
fn identical_strings_are_not_identical() {
    assert!(!Type::identical(&string_with_size(8), &string_with_size(8)));
    let ct = Type::common_type(&string_with_size(8), &string_with_size(8));
    assert_common_type_eq(&ct, &string(None));
}

#[test]
fn type_predicates_and_helpers() {
    with_test_ctx(|| {
        let alias_i32 = alias_type("AI", i32(), 600);
        let alias_f32 = alias_type("AF", f32(), 601);
        let alias_bool = alias_type("AB", boolean(), 602);
        let alias_enum = alias_type("AE", default_enum(), 603);
        let alias_arr = alias_type("AA", anon_array(Some(3), i32()), 604);

        // is_int / is_float / is_numeric / is_primitive: an alias type is none
        // of these, and its underlying type answers for the aliased type
        assert!(!alias_i32.is_int());
        assert!(!alias_f32.is_float());
        assert!(!alias_i32.is_numeric());
        assert!(!alias_i32.is_primitive());
        assert!(!alias_bool.is_primitive());
        assert!(Type::underlying_type(&alias_i32).is_int());
        assert!(Type::underlying_type(&alias_f32).is_float());
        assert!(Type::underlying_type(&alias_i32).is_numeric());
        assert!(Type::underlying_type(&alias_bool).is_primitive());
        assert!(!Type::underlying_type(&alias_arr).is_primitive());

        // is_convertible_to_numeric: numeric types and enums are convertible;
        // an alias of an enum is not, though its underlying type is
        assert!(!alias_enum.is_convertible_to_numeric());
        assert!(Type::underlying_type(&alias_enum).is_convertible_to_numeric());
        assert!(default_enum().is_convertible_to_numeric());
        assert!(!string(None).is_convertible_to_numeric());

        // is_promotable_to_array: numeric/bool/string/enum yes; abs type and
        // alias type no
        assert!(i32().is_promotable_to_array());
        assert!(boolean().is_promotable_to_array());
        assert!(string(None).is_promotable_to_array());
        assert!(default_enum().is_promotable_to_array());
        assert!(!default_abs_type().is_promotable_to_array());
        assert!(!alias_i32.is_promotable_to_array());

        // array_size of an array or anonymous array; None otherwise, including
        // for an alias of an array type
        assert_eq!(alias_arr.array_size(), None);
        assert_eq!(Type::underlying_type(&alias_arr).array_size(), Some(3));
        assert_eq!(anon_array(Some(5), i32()).array_size(), Some(5));
        assert_eq!(
            array("A", anon_array(Some(2), i32()), 605).array_size(),
            Some(2)
        );
        assert_eq!(i32().array_size(), None);

        // has_numeric_members: arrays/structs of numerics yes; of strings no;
        // an alias type has numeric members if its underlying type does
        assert!(anon_array(Some(2), i32()).has_numeric_members());
        assert!(anon_struct(&[("x", i32()), ("y", f32())]).has_numeric_members());
        assert!(!anon_struct(&[("x", string(None))]).has_numeric_members());
        assert!(alias_i32.has_numeric_members());
    });
}

#[test]
fn type_default_values() {
    with_test_ctx(|| {
        // Primitive / scalar defaults.
        assert!(matches!(
            i32().default_value(),
            Some(Value::PrimitiveInteger(_))
        ));
        assert!(matches!(f64().default_value(), Some(Value::Float(_))));
        assert!(matches!(boolean().default_value(), Some(Value::Boolean(_))));
        assert!(matches!(
            string(None).default_value(),
            Some(Value::String(_))
        ));
        assert!(matches!(integer().default_value(), Some(Value::Integer(_))));

        // Alias delegates to its underlying type's default.
        assert!(matches!(
            alias_type("AI", i32(), 610).default_value(),
            Some(Value::PrimitiveInteger(_))
        ));

        // Sized anon array of a scalar has a default (repeated element).
        match anon_array(Some(3), u32()).default_value() {
            Some(Value::AnonArray(a)) => assert_eq!(a.len(), 3),
            other => panic!("expected AnonArray default, got {other:?}"),
        }
        // Unsized anon array has no default.
        assert!(anon_array(None, u32()).default_value().is_none());

        // Anon struct default: each member defaulted.
        match anon_struct(&[("a", u32()), ("b", boolean())]).default_value() {
            Some(Value::AnonStruct(s)) => assert_eq!(s.members.len(), 2),
            other => panic!("expected AnonStruct default, got {other:?}"),
        }

        // An abstract type is its own default value.
        assert!(matches!(
            default_abs_type().default_value(),
            Some(Value::AbsType(_))
        ));
    });
}

/// `Type::def_symbol` must yield the symbol that `EnterSymbols` interned for the
/// same definition.
#[test]
fn def_symbol_matches_interned_symbol() {
    use crate::semantics::{Symbol, SymbolInterface};

    let src = "\
type T
type A = U32
array Arr = [3] U32
enum E { X, Y }
struct S { x: U32, y: F64 }
";

    let mut diagnostics = vec![];
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    fpp_core::run(&mut ctx, || {
        let source = fpp_core::SourceFile::new("def_symbol_spec.fpp", src.to_string());
        let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = crate::Analysis::new();
        let _ = crate::CheckSemantics::tu_list(
            &mut a,
            fpp_fs::FsReader {},
            std::slice::from_mut(&mut ast),
        );

        // Every type-definition symbol the pipeline entered.
        let type_symbols: Vec<Symbol> = a
            .symbol_map
            .values()
            .filter(|s| {
                matches!(
                    s,
                    Symbol::AbsType(_)
                        | Symbol::AliasType(_)
                        | Symbol::ArrayType(_)
                        | Symbol::EnumType(_)
                        | Symbol::StructType(_)
                )
            })
            .cloned()
            .collect();
        assert_eq!(
            type_symbols.len(),
            5,
            "expected one symbol per type definition, got {type_symbols:?}"
        );

        for symbol in &type_symbols {
            let ty = a
                .type_map
                .get(&symbol.node())
                .unwrap_or_else(|| panic!("no type for {}", symbol.name().data));

            let def_symbol = ty
                .def_symbol()
                .unwrap_or_else(|| panic!("{} has no def symbol", symbol.name().data));

            // Equal to the interned symbol, and therefore interchangeable with
            // it as a key into the symbol-keyed maps.
            assert_eq!(&def_symbol, symbol, "def symbol of {ty}");
            assert_eq!(ty.def_node_id(), Some(symbol.node()), "def node id of {ty}");
            assert!(
                a.symbol_map
                    .get(&def_symbol.node())
                    .is_some_and(|s| s == symbol),
                "def symbol of {ty} does not key back to the interned symbol"
            );

            // The definition is shared, not copied: the type holds the same
            // allocation the symbol table does.
            assert!(
                symbols_share_def(&def_symbol, symbol),
                "def symbol of {ty} cloned the definition instead of sharing it"
            );
        }

        // Types with no definition have no definition symbol.
        for ty in [i32(), f64(), boolean(), string(None), integer()] {
            assert!(ty.def_symbol().is_none(), "{ty} must have no def symbol");
            assert!(ty.def_node_id().is_none(), "{ty} must have no def node id");
        }
    });
    assert_eq!(
        String::from_utf8(diagnostics).expect("diagnostics are UTF-8"),
        "",
        "expected no diagnostics"
    );
}

/// Whether two symbols of the same kind point at the same definition allocation.
fn symbols_share_def(a: &crate::semantics::Symbol, b: &crate::semantics::Symbol) -> bool {
    use crate::semantics::Symbol::*;
    use std::sync::Arc;
    match (a, b) {
        (AbsType(x), AbsType(y)) => Arc::ptr_eq(x, y),
        (AliasType(x), AliasType(y)) => Arc::ptr_eq(x, y),
        (ArrayType(x), ArrayType(y)) => Arc::ptr_eq(x, y),
        (EnumType(x), EnumType(y)) => Arc::ptr_eq(x, y),
        (StructType(x), StructType(y)) => Arc::ptr_eq(x, y),
        _ => false,
    }
}

/// A member type used twice at each of 100 levels has 2^100 uses: its size
/// is computed once for each definition.
#[test]
fn size_of_shared_member_types() {
    with_test_ctx(|| {
        let SizeOf { a, .. } = size_of();
        let mut ty = boolean();
        for id in 0..100 {
            ty = struct_(
                "S",
                anon_struct(&[("a", ty.clone()), ("b", ty)]),
                500 + id,
                &[],
            );
        }
        assert_eq!(ty.serialized_size(&a), Ok(1i128 << 100));
    });
}
