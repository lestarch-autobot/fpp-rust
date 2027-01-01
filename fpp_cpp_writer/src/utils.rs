//! Utilities for writing C++ (`CppWriterUtils.scala`), shared by all the
//! C++ generators.

use crate::cpp_doc::hpp_writer::{add_param_comment, write_access_tag};
use crate::cpp_doc::writer::{write_banner_comment, write_comment, write_doxygen_comment};
use crate::cpp_doc::{
    ClassMember, Function, Lines, LinesOutput, Member, Namespace, Param, SvQualifier,
    Type as CppType,
};
use crate::cpp_writer_state::CppWriterState;
use crate::cpp_writer_state::is_primitive;
use crate::value_cpp_writer;
use fpp_analysis::semantics::{StringSize, Type};
use fpp_ast::FloatKind;
use fpp_codegen::{Line, indent_in, line, lines};
use num_bigint::BigInt;
use std::sync::Arc;

/// The user headers that every generated hpp file includes.
pub const STANDARD_USER_HPP_HEADERS: [&str; 4] = [
    "Fw/FPrimeBasicTypes.hpp",
    "Fw/Types/ExternalString.hpp",
    "Fw/Types/Serializable.hpp",
    "Fw/Types/String.hpp",
];

/// The user headers that every generated cpp file includes.
pub const STANDARD_USER_CPP_HEADERS: [&str; 1] = ["Fw/Types/Assert.hpp"];

/// The radix of an integer in generated code.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Radix {
    /// Base 10.
    Decimal,
    /// Base 16, with the prefix `0x`.
    Hex,
}

/// Lines as a document member.
pub fn lines_member(content: Vec<Line>, output: LinesOutput) -> Member {
    Member::Lines(Lines {
        content,
        output,
        cpp_file_name_base: None,
    })
}

/// Lines as a class member.
pub fn lines_class_member(content: Vec<Line>, output: LinesOutput) -> ClassMember {
    ClassMember::Lines(Lines {
        content,
        output,
        cpp_file_name_base: None,
    })
}

/// Put an access tag before a nonempty list of class members.
pub fn add_access_tag(access_tag: &str, mut members: Vec<ClassMember>) -> Vec<ClassMember> {
    if !members.is_empty() {
        let tag = lines_class_member(write_access_tag(access_tag), LinesOutput::Hpp);
        members.insert(0, tag);
    }
    members
}

/// Put a banner comment before a nonempty list of members.
pub fn add_member_comment(
    comment: &str,
    mut members: Vec<Member>,
    output: LinesOutput,
    cpp_file_name_base: Option<&str>,
) -> Vec<Member> {
    if !members.is_empty() {
        members.insert(
            0,
            Member::Lines(banner_lines(comment, output, cpp_file_name_base)),
        );
    }
    members
}

/// Put a banner comment before a nonempty list of class members.
pub fn add_class_member_comment(
    comment: &str,
    mut members: Vec<ClassMember>,
    output: LinesOutput,
    cpp_file_name_base: Option<&str>,
) -> Vec<ClassMember> {
    if !members.is_empty() {
        let banner = banner_lines(comment, output, cpp_file_name_base);
        members.insert(0, ClassMember::Lines(banner));
    }
    members
}

fn banner_lines(comment: &str, output: LinesOutput, cpp_file_name_base: Option<&str>) -> Lines {
    Lines {
        content: write_banner_comment(comment),
        output,
        cpp_file_name_base: cpp_file_name_base.map(str::to_string),
    }
}

/// Put an access tag and a banner comment before a nonempty list of class
/// members.
pub fn add_access_tag_and_comment(
    access_tag: &str,
    comment: &str,
    members: Vec<ClassMember>,
    output: LinesOutput,
    cpp_file_name_base: Option<&str>,
) -> Vec<ClassMember> {
    add_access_tag(
        access_tag,
        add_class_member_comment(comment, members, output, cpp_file_name_base),
    )
}

/// Put a banner comment before a nonempty list of lines.
pub fn add_banner_comment(comment: &str, ll: Vec<Line>) -> Vec<Line> {
    prepend_if_nonempty(write_banner_comment(comment), ll)
}

/// Put a comment before a nonempty list of lines.
pub fn add_comment(comment: &str, ll: Vec<Line>) -> Vec<Line> {
    prepend_if_nonempty(write_comment(comment), ll)
}

fn prepend_if_nonempty(mut prefix: Vec<Line>, ll: Vec<Line>) -> Vec<Line> {
    if ll.is_empty() {
        return ll;
    }
    prefix.extend(ll);
    prefix
}

/// Put `prefix` and a space before a string if the condition holds.
pub fn add_conditional_prefix(condition: bool, prefix: &str, s: &str) -> String {
    if condition {
        format!("{prefix} {s}")
    } else {
        s.to_string()
    }
}

/// Append an optional string after an empty line.
pub fn add_separated_string(s: &str, optional: Option<&str>) -> String {
    match optional {
        Some(optional) => format!("{s}\n\n{optional}"),
        None => s.to_string(),
    }
}

/// A Doxygen comment, with an optional further comment after an empty line.
pub fn add_separated_pre_comment(s: &str, comment: Option<&str>) -> Vec<Line> {
    write_doxygen_comment(&add_separated_string(s, comment))
}

/// Put a comma and a space before a nonempty string.
pub fn comma_prefix(s: &str) -> String {
    if s.is_empty() {
        String::new()
    } else {
        format!(", {s}")
    }
}

/// Indent a nonempty list of lines between the lines `open` and `close`.
pub fn wrap_in_scope(open: &str, ll: Vec<Line>, close: &str) -> Vec<Line> {
    if ll.is_empty() {
        return ll;
    }
    let mut out = lines(open);
    out.extend(ll.into_iter().map(indent_in));
    out.extend(lines(close));
    out
}

/// Wrap lines in an anonymous namespace.
pub fn wrap_in_anonymous_namespace(ll: Vec<Line>) -> Vec<Line> {
    wrap_in_scope("namespace {", ll, "}")
}

/// Wrap lines in a block.
pub fn wrap_in_block(ll: Vec<Line>) -> Vec<Line> {
    wrap_in_scope("{", ll, "}")
}

/// Wrap lines in a namespace.
pub fn wrap_in_namespace(namespace: &str, ll: Vec<Line>) -> Vec<Line> {
    wrap_in_scope(&format!("namespace {namespace} {{"), ll, "}")
}

/// Wrap lines in nested namespaces, outermost first.
pub fn wrap_in_namespace_lines(namespace_names: &[String], ll: Vec<Line>) -> Vec<Line> {
    namespace_names
        .iter()
        .rev()
        .fold(ll, |ll, name| wrap_in_namespace(name, ll))
}

/// Wrap members in nested namespaces, outermost first.
pub fn wrap_in_namespaces(namespace_names: &[String], members: Vec<Member>) -> Vec<Member> {
    namespace_names.iter().rev().fold(members, |members, name| {
        vec![Member::Namespace(Namespace {
            name: name.clone(),
            members,
        })]
    })
}

/// Wrap lines in a named enum.
pub fn wrap_in_named_enum(name: &str, ll: Vec<Line>) -> Vec<Line> {
    wrap_in_scope(&format!("enum {name} {{"), ll, "};")
}

/// Wrap lines in a named struct.
pub fn wrap_in_named_struct(name: &str, ll: Vec<Line>) -> Vec<Line> {
    wrap_in_scope(&format!("struct {name} {{"), ll, "};")
}

/// Wrap lines in an anonymous enum.
pub fn wrap_in_enum(ll: Vec<Line>) -> Vec<Line> {
    wrap_in_scope("enum {", ll, "};")
}

/// Wrap lines in an enum class, with an optional underlying type.
pub fn wrap_in_enum_class(name: &str, ll: Vec<Line>, ty: Option<&str>) -> Vec<Line> {
    let open = match ty {
        Some(ty) => format!("enum class {name} : {ty} {{"),
        None => format!("enum class {name} {{"),
    };
    wrap_in_scope(&open, ll, "};")
}

/// Wrap lines in a switch statement.
pub fn wrap_in_switch(selector: &str, body: Vec<Line>) -> Vec<Line> {
    wrap_in_scope(&format!("switch ({selector}) {{"), body, "}")
}

/// Wrap lines in a for loop.
pub fn wrap_in_for_loop(init: &str, condition: &str, step: &str, body: Vec<Line>) -> Vec<Line> {
    wrap_in_scope(&format!("for ({init}; {condition}; {step}) {{"), body, "}")
}

/// Wrap lines in a for loop whose header has one clause per line.
pub fn wrap_in_for_loop_staggered(
    init: &str,
    condition: &str,
    step: &str,
    body: Vec<Line>,
) -> Vec<Line> {
    let open = format!("for (\n  {init};\n  {condition};\n  {step}\n) {{");
    wrap_in_scope(&open, body, "}")
}

/// Wrap lines in an if statement.
pub fn wrap_in_if(condition: &str, body: Vec<Line>) -> Vec<Line> {
    wrap_in_scope(&format!("if ({condition}) {{"), body, "}")
}

/// Wrap lines in an if-else statement.
pub fn wrap_in_if_else(condition: &str, if_body: Vec<Line>, else_body: Vec<Line>) -> Vec<Line> {
    let mut out = wrap_in_if(condition, if_body);
    out.extend(wrap_in_scope("else {", else_body, "}"));
    out
}

/// Put a nonempty list of members between a preprocessor directive such as
/// `#if X` and `#endif`.
pub fn wrap_members_in_if_directive(
    directive: &str,
    body: Vec<Member>,
    output: LinesOutput,
) -> Vec<Member> {
    wrap_in_if_directive(directive, body, |content| lines_member(content, output))
}

/// Put a nonempty list of class members between a preprocessor directive
/// such as `#if X` and `#endif`.
pub fn wrap_class_members_in_if_directive(
    directive: &str,
    body: Vec<ClassMember>,
    output: LinesOutput,
) -> Vec<ClassMember> {
    wrap_in_if_directive(directive, body, |content| {
        lines_class_member(content, output)
    })
}

fn wrap_in_if_directive<T>(
    directive: &str,
    mut body: Vec<T>,
    lines_member: impl Fn(Vec<Line>) -> T,
) -> Vec<T> {
    if !body.is_empty() {
        body.insert(0, lines_member(vec![Line::blank(), line(directive)]));
        body.push(lines_member(vec![Line::blank(), line("#endif")]));
    }
    body
}

/// Put class members in the guard for text logging.
pub fn wrap_class_members_in_text_log_guard(
    members: Vec<ClassMember>,
    output: LinesOutput,
) -> Vec<ClassMember> {
    wrap_class_members_in_if_directive("#if FW_ENABLE_TEXT_LOGGING", members, output)
}

/// The declaration and the definition of the ostream operator of the class
/// `name`, for unit test builds.
pub fn write_ostream_operator(name: &str, body: Vec<Line>) -> Vec<ClassMember> {
    let declaration = lines(&format!(
        "\n\
         //! Ostream operator\n\
         friend std::ostream& operator<<(\n\
         |    std::ostream& os, //!< The ostream\n\
         |    const {name}& obj //!< The object\n\
         );"
    ));
    let definition = wrap_in_scope(
        &format!("\nstd::ostream& operator<<(std::ostream& os, const {name}& obj) {{"),
        body,
        "}",
    );
    wrap_class_members_in_if_directive(
        "#ifdef BUILD_UT",
        vec![
            lines_class_member(declaration, LinesOutput::Hpp),
            lines_class_member(definition, LinesOutput::Cpp),
        ],
        LinesOutput::Both,
    )
}

/// Write an enumerated constant, with an optional comment after it.
pub fn write_enum_constant(
    name: &str,
    value: &BigInt,
    comment: Option<&str>,
    radix: Radix,
) -> Vec<Line> {
    let value = match radix {
        Radix::Decimal => value.to_string(),
        Radix::Hex => format!("0x{value:x}"),
    };
    add_param_comment(&format!("{name} = {value},"), comment)
}

/// Write a function call. Without variable arguments the call is on one
/// line; with them, each argument is on a line of its own.
pub fn write_function_call(name: &str, args: &[String], variable_args: &[String]) -> Vec<Line> {
    if variable_args.is_empty() {
        return lines(&format!("{name}({});", args.join(", ")));
    }
    let all_args: Vec<&str> = args
        .iter()
        .chain(variable_args)
        .map(String::as_str)
        .collect();
    wrap_in_scope(&format!("{name}("), lines(&all_args.join(",\n")), ");")
}

/// Write a sum of terms, one per line; `empty` is the sum of no terms.
pub fn write_sum(terms: &[String], empty: &str, separator: &str, terminator: &str) -> Vec<Line> {
    let Some((last, init)) = terms.split_last() else {
        return lines(&format!("{empty}{terminator}"));
    };
    init.iter()
        .map(|term| line(format!("{term} {separator}")))
        .chain([line(format!("{last}{terminator}"))])
        .collect()
}

/// Write the declaration of a local variable. A string variable is an
/// external string with a buffer of its own.
pub fn write_var_decl(s: &CppWriterState, type_name: &str, name: &str, t: &Arc<Type>) -> String {
    match &*crate::cpp_writer_state::representation_type(t) {
        Type::String(size) => {
            let buffer_name = get_buffer_name(name);
            let size = write_string_size(s, size);
            format!(
                "char {buffer_name}[Fw::StringBase::BUFFER_SIZE({size})];\n\
                 Fw::ExternalString {name}({buffer_name}, sizeof {buffer_name});"
            )
        }
        _ => format!("{type_name} {name};"),
    }
}

/// Write the declaration of a member variable, with an optional name prefix
/// and array size. A string member is an external string and its buffer.
pub fn write_member_decl(
    s: &CppWriterState,
    type_name: &str,
    name: &str,
    t: &Arc<Type>,
    prefix: &str,
    array_size: Option<&str>,
) -> String {
    let array_brackets = array_size.map(|s| format!("[{s}]")).unwrap_or_default();
    match &*crate::cpp_writer_state::representation_type(t) {
        Type::String(size) => {
            let buffer_name = get_buffer_name(name);
            let size = write_string_size(s, size);
            format!(
                "char {prefix}{buffer_name}{array_brackets}[Fw::StringBase::BUFFER_SIZE({size})];\n\
                 Fw::ExternalString {prefix}{name}{array_brackets};"
            )
        }
        _ => format!("{type_name} {prefix}{name}{array_brackets};"),
    }
}

/// The name of the buffer of a string variable.
pub fn get_buffer_name(name: &str) -> String {
    format!("__fprime_ac_{name}_buffer")
}

/// Write the size of a string type: its size if it has one, or else the
/// configured default.
///
/// The size is written as the value of the size expression, not as the
/// integer it converts to: `string size E.A` has size `E::A` and
/// `string size 2.5` has size `2.5`, as in the reference.
pub fn write_string_size(s: &CppWriterState, size: &Option<StringSize>) -> String {
    match size {
        Some(size) => value_cpp_writer::write(s, &size.value),
        None => "static_cast<FwSizeType>(FW_FIXED_LENGTH_STRING_SIZE)".to_string(),
    }
}

/// Write a C++ expression for the static serialized size of a type.
pub fn write_static_serialized_size_expr(
    s: &CppWriterState,
    t: &Arc<Type>,
    type_name: &str,
) -> String {
    match &*crate::cpp_writer_state::representation_type(t) {
        // sizeof(bool) is not defined in C++; F Prime serializes bool as U8
        Type::Boolean => "sizeof(U8)".to_string(),
        Type::String(size) if matches!(type_name, "Fw::StringBase" | "Fw::ExternalString") => {
            format!(
                "Fw::StringBase::STATIC_SERIALIZED_SIZE({})",
                write_string_size(s, size)
            )
        }
        Type::String(_) => format!("{type_name}::SERIALIZED_SIZE"),
        _ if is_primitive(t) => format!("sizeof({type_name})"),
        _ => format!("{type_name}::SERIALIZED_SIZE"),
    }
}

/// Promote an expression of type F32 to F64 explicitly.
pub fn promote_f32_to_f64(t: &Arc<Type>, v: &str) -> String {
    match *crate::cpp_writer_state::representation_type(t) {
        Type::Float(FloatKind::F32) => format!("static_cast<F64>({v})"),
        _ => v.to_string(),
    }
}

/// A member function with a comment that is neither static, virtual nor
/// const.
pub fn function(
    comment: &str,
    name: &str,
    params: Vec<Param>,
    ret_type: &str,
    body: Vec<Line>,
) -> Function {
    Function {
        comment: Some(comment.to_string()),
        name: name.to_string(),
        params,
        ret_type: CppType::new(ret_type),
        body,
        sv_qualifier: SvQualifier::NonSv,
        is_const: false,
        cpp_file_name_base: None,
    }
}

/// The parameters of `serializeTo` and `deserializeFrom`.
pub fn serial_buffer_params() -> Vec<Param> {
    vec![
        Param::new(CppType::new("Fw::SerialBufferBase&"), "buffer")
            .with_comment("The serial buffer"),
        Param {
            default: Some("Fw::Endianness::BIG".to_string()),
            ..Param::new(CppType::new("Fw::Endianness"), "mode")
                .with_comment("Endianness of serialized buffer")
        },
    ]
}

#[cfg(test)]
mod tests {
    use super::*;
    use fpp_analysis::Analysis;
    use fpp_analysis::semantics::{FloatValue, Value};

    fn strings(ll: &[Line]) -> Vec<String> {
        ll.iter().map(Line::to_string).collect()
    }

    fn owned(items: &[&str]) -> Vec<String> {
        items.iter().map(|s| s.to_string()).collect()
    }

    #[test]
    fn scopes_indent_their_body_and_vanish_when_empty() {
        let body = wrap_in_if("x", vec![line("f();")]);
        assert_eq!(strings(&body), ["if (x) {", "  f();", "}"]);
        assert!(wrap_in_if("x", Vec::new()).is_empty());
    }

    #[test]
    fn namespaces_nest_outermost_first() {
        let ll = wrap_in_namespace_lines(&owned(&["A", "B"]), vec![line("x")]);
        assert_eq!(
            strings(&ll),
            ["namespace A {", "  namespace B {", "    x", "  }", "}"]
        );
    }

    #[test]
    fn staggered_for_loops_put_one_clause_per_line() {
        let ll = wrap_in_for_loop_staggered("a", "b", "c", vec![line("x")]);
        assert_eq!(
            strings(&ll),
            ["for (", "  a;", "  b;", "  c", ") {", "  x", "}"]
        );
    }

    #[test]
    fn sums_have_one_term_per_line() {
        let ll = write_sum(&owned(&["a", "b", "c"]), "0", "+", ";");
        assert_eq!(strings(&ll), ["a +", "b +", "c;"]);
        assert_eq!(strings(&write_sum(&[], "0", "+", ";")), ["0;"]);
    }

    #[test]
    fn function_calls_break_lines_for_variable_arguments() {
        let call = write_function_call("f", &owned(&["a", "b"]), &[]);
        assert_eq!(strings(&call), ["f(a, b);"]);
        let call = write_function_call("f", &owned(&["a"]), &owned(&["b"]));
        assert_eq!(strings(&call), ["f(", "  a,", "  b", ");"]);
    }

    #[test]
    fn enum_constants_are_written_in_the_radix() {
        let ll = write_enum_constant("A", &255.into(), Some("c"), Radix::Hex);
        assert_eq!(strings(&ll), ["A = 0xff, //!< c"]);
        let ll = write_enum_constant("A", &255.into(), None, Radix::Decimal);
        assert_eq!(strings(&ll), ["A = 255,"]);
    }

    #[test]
    fn string_variables_get_a_buffer() {
        let mut a = Analysis::new();
        let s = CppWriterState::new(&mut a);
        let string = Arc::new(Type::String(Some(StringSize::from_integer(8))));
        let decl = write_var_decl(&s, "Fw::String", "s", &string);
        assert_eq!(
            decl,
            "char __fprime_ac_s_buffer[Fw::StringBase::BUFFER_SIZE(8)];\n\
             Fw::ExternalString s(__fprime_ac_s_buffer, sizeof __fprime_ac_s_buffer);"
        );
        let decl = write_var_decl(&s, "U32", "x", &Arc::new(Type::Boolean));
        assert_eq!(decl, "U32 x;");
    }

    #[test]
    fn serialized_sizes_follow_the_type() {
        let mut a = Analysis::new();
        let s = CppWriterState::new(&mut a);
        let size = |t: Type, name: &str| write_static_serialized_size_expr(&s, &Arc::new(t), name);
        assert_eq!(size(Type::Boolean, "bool"), "sizeof(U8)");
        assert_eq!(
            size(
                Type::String(Some(StringSize::from_integer(4))),
                "Fw::StringBase"
            ),
            "Fw::StringBase::STATIC_SERIALIZED_SIZE(4)"
        );
        assert_eq!(size(Type::String(None), "S"), "S::SERIALIZED_SIZE");
        assert_eq!(size(Type::Float(FloatKind::F32), "F32"), "sizeof(F32)");
    }

    #[test]
    fn a_string_size_is_the_value_of_its_expression() {
        let mut a = Analysis::new();
        let s = CppWriterState::new(&mut a);
        // `string size 2.5` has the integer size 2 and is written as `2.5`
        let size = StringSize {
            size: 2,
            value: Arc::new(Value::Float(FloatValue {
                value: 2.5,
                kind: FloatKind::F64,
            })),
        };
        assert_eq!(write_string_size(&s, &Some(size)), "2.5");
        assert_eq!(
            write_string_size(&s, &None),
            "static_cast<FwSizeType>(FW_FIXED_LENGTH_STRING_SIZE)"
        );
    }

    #[test]
    fn directives_wrap_nonempty_member_lists() {
        let members = wrap_members_in_if_directive(
            "#if X",
            vec![lines_member(vec![line("x")], LinesOutput::Both)],
            LinesOutput::Both,
        );
        assert_eq!(members.len(), 3);
        assert!(wrap_members_in_if_directive("#if X", Vec::new(), LinesOutput::Both).is_empty());
    }
}
