//! Tests of value arithmetic.

use super::*;

fn float(value: f64) -> Value {
    Value::Float(FloatValue {
        value,
        kind: FloatKind::F64,
    })
}

fn as_f64(value: Value) -> f64 {
    match value {
        Value::Float(float) => float.value,
        other => panic!("not a float: {other:?}"),
    }
}

/// An integer operand is converted to `F64`, on either side
/// (supplemental test `fpp-to-cpp/c1_float_arith`).
#[test]
fn an_integer_and_a_float_are_computed_in_double_precision() {
    let integer = |value: i64| Value::Integer(IntegerValue(BigInt::from(value)));
    let primitive = Value::PrimitiveInteger(PrimitiveIntegerValue {
        value: BigInt::from(1),
        kind: fpp_ast::IntegerKind::U32,
    });
    let add = |left: &Value, right: &Value| as_f64(left.add(right).expect("a sum"));
    assert_eq!(add(&integer(1), &float(0.1)), 1.1);
    assert_eq!(add(&float(0.1), &integer(1)), 1.1);
    assert_eq!(add(&float(0.1), &primitive), 1.1);
    assert_eq!(add(&integer(16777217), &float(0.0)), 16777217.0);
    assert_eq!(add(&float(0.0), &integer(16777217)), 16777217.0);
    let quotient = integer(1).div(&float(3.0)).expect("a quotient");
    assert_eq!(as_f64(quotient), 1.0 / 3.0);
}
