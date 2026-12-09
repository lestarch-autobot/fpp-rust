//! "size of" should ...

use crate::Analysis;
use crate::semantics::spec::*;
use crate::semantics::{
    IntegerValue, SerializedSize, SerializedSizeError, Symbol, Type, TypeVisitor, Value,
};
use fpp_ast::DefConstant;
use std::ops::Deref;
use std::sync::Arc;

// ---------------------------------------------------------------------------
// "size of" should ...
// ---------------------------------------------------------------------------

/// The types and the analysis that the size-of tests use
pub(super) struct SizeOf {
    enum1: Arc<Type>,
    enum_alias: Arc<Type>,
    array1: Arc<Type>,
    array2: Arc<Type>,
    string_alias: Arc<Type>,
    string_size_10: Arc<Type>,
    pub(super) a: Analysis,
}

pub(super) fn size_of() -> SizeOf {
    use fpp_ast::IntegerKind::U16;
    // Types and constants used in test
    let enum1 = enumeration("E", U16, 100);
    let enum_alias = alias_type("EnumAlias", enum1.clone(), 101);
    let array1 = array("A", anon_array(Some(3), i64()), 102);
    let array2 = array("A2", anon_array(Some(2), array1.clone()), 103);
    let string_alias = alias_type("StringAlias", string_with_size(100), 104);
    let string_size_10 = string_with_size(10);
    SizeOf {
        enum1,
        enum_alias,
        array1,
        array2,
        string_alias,
        string_size_10,
        a: sizeof_test_analysis(),
    }
}

/// Create analysis data structure and fill in the framework definitions, types,
/// and values required for computing the serialized size of a type:
/// `FwSizeStoreType = U16` (the string length prefix type, 2 bytes) and
/// `FW_FIXED_LENGTH_STRING_SIZE = 256` (the default string data size).
///
/// A string type holds its size, so the analysis needs no values for string
/// sizes, only the two framework definitions.
fn sizeof_test_analysis() -> Analysis {
    let mut a = Analysis::new();

    // FwSizeStoreType = U16 (id chosen high to avoid colliding with type ids).
    let store_id = 900_001;
    let store_ty = alias_type("FwSizeStoreType", u16(), store_id);
    let store_def = match store_ty.deref() {
        Type::Alias(al) => al.node.clone(),
        _ => unreachable!(),
    };
    a.framework_definitions
        .type_map
        .insert("FwSizeStoreType".to_string(), Symbol::AliasType(store_def));
    a.type_map.insert(node_for(store_id), store_ty);

    // FW_FIXED_LENGTH_STRING_SIZE = 256
    let const_id = 900_002;
    let const_def = DefConstant {
        name: name_with_id("FW_FIXED_LENGTH_STRING_SIZE", const_id),
        value: expr_lit_int("256", const_id.wrapping_add(1)),
        is_dictionary_def: false,
        node_id: node_for(const_id),
    };
    a.framework_definitions.constant_map.insert(
        "FW_FIXED_LENGTH_STRING_SIZE".to_string(),
        Symbol::Constant(Arc::new(const_def)),
    );
    a.value_map
        .insert(node_for(const_id), Value::Integer(IntegerValue(256.into())));

    a
}

#[test]
fn size_of_primitives() {
    with_test_ctx(|| {
        let SizeOf { a, .. } = size_of();
        for (ty, expected) in [
            (u8(), 1),
            (u16(), 2),
            (u32(), 4),
            (u64(), 8),
            (i8(), 1),
            (i16(), 2),
            (i32(), 4),
            (i64(), 8),
            (f32(), 4),
            (f64(), 8),
            (boolean(), 1),
        ] {
            assert_eq!(
                SerializedSize::new().ty(&a, &ty),
                Ok(num_bigint::BigInt::from(expected)),
                "size of {ty}"
            );
        }
    });
}

#[test]
fn size_of_alias_types() {
    with_test_ctx(|| {
        let SizeOf {
            enum_alias,
            string_alias,
            a,
            ..
        } = size_of();
        assert_eq!(
            SerializedSize::new().ty(&a, &string_alias),
            Ok(num_bigint::BigInt::from(102))
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &alias_type("StringDefaultAlias", string(None), 105)),
            Ok(num_bigint::BigInt::from(258))
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &enum_alias),
            Ok(num_bigint::BigInt::from(2))
        );
    });
}

#[test]
fn size_of_arrays() {
    with_test_ctx(|| {
        let SizeOf {
            array1, array2, a, ..
        } = size_of();
        assert_eq!(
            SerializedSize::new().ty(&a, &array1),
            Ok(num_bigint::BigInt::from(24))
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &array2),
            Ok(num_bigint::BigInt::from(48))
        );
    });
}

#[test]
fn size_of_enums() {
    with_test_ctx(|| {
        let SizeOf { enum1, a, .. } = size_of();
        assert_eq!(
            SerializedSize::new().ty(&a, &enum1),
            Ok(num_bigint::BigInt::from(2))
        );
    });
}

#[test]
fn size_of_structs() {
    with_test_ctx(|| {
        let SizeOf {
            enum_alias,
            array1,
            array2,
            string_alias,
            string_size_10,
            a,
            ..
        } = size_of();
        let struct1 = struct_(
            "S",
            anon_struct(&[
                ("m1", array1),
                ("m2", f64()),
                ("m3", enum_alias),
                ("m4", string_size_10),
            ]),
            110,
            &[("m1", 2), ("m3", 1), ("m4", 3)],
        );
        let struct2 = struct_(
            "S2",
            anon_struct(&[
                ("m1", array2),
                ("m2", string_alias),
                ("m3", struct1.clone()),
            ]),
            111,
            &[("m3", 2)],
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &struct1),
            Ok(num_bigint::BigInt::from(94))
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &struct2),
            Ok(num_bigint::BigInt::from(338))
        );
    });
}

#[test]
fn size_of_types_with_no_size() {
    with_test_ctx(|| {
        let SizeOf { a, .. } = size_of();
        assert_eq!(
            SerializedSize::new().ty(&a, &default_abs_type()),
            Err(SerializedSizeError::Unavailable)
        );
        let arr = array("A", anon_array(Some(3), default_abs_type()), 120);
        assert_eq!(
            SerializedSize::new().ty(&a, &arr),
            Err(SerializedSizeError::Unavailable)
        );
        let s = struct_(
            "S",
            anon_struct(&[("m1", i32()), ("m2", default_abs_type())]),
            121,
            &[],
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &s),
            Err(SerializedSizeError::Unavailable)
        );
        let x = alias_type("X", default_abs_type(), 122);
        assert_eq!(
            SerializedSize::new().ty(&a, &x),
            Err(SerializedSizeError::Unavailable)
        );
        // An anonymous type is not displayable, so it has no serialized size
        assert_eq!(
            SerializedSize::new().ty(&a, &anon_array(Some(3), i32())),
            Err(SerializedSizeError::Unavailable)
        );
        assert_eq!(
            SerializedSize::new().ty(&a, &anon_struct(&[("m1", i32())])),
            Err(SerializedSizeError::Unavailable)
        );
    });
}
