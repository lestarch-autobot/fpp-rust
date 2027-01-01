//! Writes an FPP format as a C++ `printf` format string
//! (`FormatCppWriter.scala`). Integer fields use the `PRI` macros of
//! `<cinttypes>`.

use fpp_analysis::semantics::{
    Format, FormatPart, FormatReplacementKind, IntegerFormatKind, Primitive, PrimitiveInt,
    RationalFormatKind, Signedness, Type,
};
use fpp_ast::IntegerKind;
use std::sync::Arc;

/// The `PRI` macro, in a format string, of a decimal integer type.
pub fn get_decimal_format(kind: IntegerKind) -> String {
    let conversion = match kind.signedness() {
        Signedness::Unsigned => 'u',
        Signedness::Signed => 'i',
    };
    pri_format(conversion, kind)
}

fn pri_format(conversion: char, kind: IntegerKind) -> String {
    format!("%\" PRI{conversion}{} \"", kind.bit_width())
}

/// Write a format field for a value of type `t` as a C++ format.
pub fn write_field(field: &FormatReplacementKind, t: &Arc<Type>) -> String {
    let underlying = crate::cpp_writer_state::representation_type(t);
    let default = || match &*underlying {
        Type::Float(_) => "%f".to_string(),
        Type::PrimitiveInt(kind) => get_decimal_format(*kind),
        // A C++ Boolean is promoted to int in printf
        Type::Boolean => "%d".to_string(),
        _ => "%s".to_string(),
    };
    match (field, &*underlying) {
        (FormatReplacementKind::Integer(integer), Type::PrimitiveInt(kind)) => match integer {
            IntegerFormatKind::Character => "%c".to_string(),
            IntegerFormatKind::Decimal => get_decimal_format(*kind),
            IntegerFormatKind::Hexadecimal => pri_format('x', *kind),
            IntegerFormatKind::Octal => pri_format('o', *kind),
        },
        (FormatReplacementKind::Rational { precision, kind }, Type::Float(_)) => {
            let precision = precision.map(|p| format!(".{p}")).unwrap_or_default();
            let conversion = match kind {
                RationalFormatKind::Exponent => 'e',
                RationalFormatKind::Fixed => 'f',
                RationalFormatKind::General => 'g',
            };
            format!("%{precision}{conversion}")
        }
        _ => default(),
    }
}

/// Write a format, whose fields all format values of type `t`, as a C++
/// format string.
pub fn write(format: &Format, t: &Arc<Type>) -> String {
    format
        .0
        .iter()
        .map(|part| match part {
            FormatPart::Literal(text) => escape_percent(text),
            FormatPart::FormatReplacement(field) => write_field(&field.kind, t),
        })
        .collect()
}

/// Escape the percent signs of literal text in a C++ format string.
pub fn escape_percent(s: &str) -> String {
    s.replace('%', "%%")
}

#[cfg(test)]
mod tests {
    use super::*;
    use fpp_ast::FloatKind;

    fn field(kind: FormatReplacementKind, t: Type) -> String {
        write_field(&kind, &Arc::new(t))
    }

    #[test]
    fn default_fields_follow_the_type() {
        let default = FormatReplacementKind::Default;
        assert_eq!(field(default.clone(), Type::Float(FloatKind::F32)), "%f");
        assert_eq!(
            field(default.clone(), Type::PrimitiveInt(IntegerKind::U16)),
            "%\" PRIu16 \""
        );
        assert_eq!(
            field(default.clone(), Type::PrimitiveInt(IntegerKind::I64)),
            "%\" PRIi64 \""
        );
        assert_eq!(field(default.clone(), Type::Boolean), "%d");
        assert_eq!(field(default, Type::String(None)), "%s");
    }

    #[test]
    fn integer_and_rational_fields_need_a_matching_type() {
        let hex = FormatReplacementKind::Integer(IntegerFormatKind::Hexadecimal);
        assert_eq!(
            field(hex.clone(), Type::PrimitiveInt(IntegerKind::U8)),
            "%\" PRIx8 \""
        );
        assert_eq!(field(hex, Type::Float(FloatKind::F64)), "%f");
        let fixed = FormatReplacementKind::Rational {
            precision: Some(3),
            kind: RationalFormatKind::Fixed,
        };
        assert_eq!(field(fixed.clone(), Type::Float(FloatKind::F64)), "%.3f");
        assert_eq!(field(fixed, Type::Boolean), "%d");
    }

    #[test]
    fn percent_signs_are_escaped() {
        assert_eq!(escape_percent("100%"), "100%%");
    }
}
