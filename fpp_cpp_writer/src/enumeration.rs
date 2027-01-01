//! C++ for enums (`EnumCppWriter.scala`).

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::hpp_writer::write_access_tag;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{
    Class, ClassMember, CppDoc, Function, LinesOutput, Member, Param, SvQualifier, Type,
};
use crate::cpp_writer::{self, CppWriterResult, header_line, system_header_string};
use crate::cpp_writer_state::CppWriterState;
use crate::format_cpp_writer;
use crate::utils::{
    add_access_tag_and_comment, lines_class_member, lines_member,
    wrap_class_members_in_if_directive, wrap_in_enum, wrap_in_namespaces, wrap_in_scope,
    write_ostream_operator,
};
use crate::utils::{function, serial_buffer_params};
use fpp_analysis::semantics::{Primitive, PrimitiveInt, Signedness, Type as FppType, Value};
use fpp_ast::{AstNode, DefEnum, IntegerKind};
use fpp_codegen::{Line, add_blank_prefix, indent_in, line, lines};
use num_bigint::BigInt;

/// Writes the files of an enum.
pub fn write(s: &mut CppWriterState, def: &DefEnum) -> CppWriterResult {
    let cpp_doc = EnumCppWriter::new(s, def).write();
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

/// An enumerated constant: its name and its value.
type Bound = (String, BigInt);

/// A closed interval of enumerated constants.
type Interval = (Bound, Bound);

struct EnumCppWriter<'a> {
    s: &'a CppWriterState<'a>,
    def: &'a DefEnum,
    symbol: fpp_analysis::semantics::Symbol,
    name: String,
    file_name: String,
    /// The default value, as the name of an enumerated constant.
    default_value: String,
    rep_type: IntegerKind,
    /// The enumerated constants, in the order of the definition.
    constants: Vec<Bound>,
}

impl<'a> EnumCppWriter<'a> {
    fn new(s: &'a CppWriterState<'a>, def: &'a DefEnum) -> EnumCppWriter<'a> {
        let symbol = symbol_of(s, def);
        let name = s.get_name(&symbol);
        let FppType::Enum(enum_type) = &*s.a.type_map[&def.id()] else {
            panic!("internal error: the type of an enum definition is an enum type")
        };
        let default = enum_type
            .default
            .as_ref()
            .expect("an enum type has a default value after analysis");
        let constants = def
            .constants
            .iter()
            .map(|constant| match &s.a.value_map[&constant.id()] {
                Value::EnumConstant(v) => {
                    // The value is not narrowed: the analysis does not check
                    // that it is in the range of the representation type
                    (v.value.0.clone(), v.value.1.clone())
                }
                _ => panic!("internal error: the value of an enum constant is an enum constant"),
            })
            .collect();
        EnumCppWriter {
            s,
            def,
            file_name: file_names::get_enum(&name),
            symbol,
            name,
            default_value: default.value.0.clone(),
            rep_type: enum_type.rep_type,
            constants,
        }
    }

    /// The set of enumerated constants as a list of closed intervals. For
    /// example, the constants { 0, 1, 3 } yield { [ 0, 1 ], [ 3, 3 ] }.
    fn intervals(&self) -> Vec<Interval> {
        let mut values = self.constants.clone();
        values.sort_by(|(_, a), (_, b)| a.cmp(b));
        let mut intervals: Vec<Interval> = Vec::new();
        for v in values {
            match intervals.last_mut() {
                Some((_, upper)) if v.1 == &upper.1 + 1 => *upper = v,
                _ => intervals.push((v.clone(), v)),
            }
        }
        intervals
    }

    fn write(&self) -> CppDoc {
        let include_guard = self
            .s
            .include_guard_from_qualified_name(&self.symbol, &self.file_name);
        cpp_writer::create_cpp_doc(
            &format!("{} enum", self.name),
            &self.file_name,
            &include_guard,
            self.get_members(),
            self.s.tool_name.as_deref(),
        )
    }

    fn get_members(&self) -> Vec<Member> {
        let class = Member::Class(Class {
            comment: annotation_cpp_writer::as_string_opt(self.def),
            name: self.name.clone(),
            superclass_decls: Some("public Fw::Serializable".to_string()),
            members: self.get_class_members(),
            is_final: false,
        });
        let namespaces = self.s.get_namespace_ident_list(&self.symbol);
        let mut members = vec![self.get_hpp_includes(), self.get_cpp_includes()];
        members.extend(wrap_in_namespaces(&namespaces, vec![class]));
        members
    }

    fn get_hpp_includes(&self) -> Member {
        let headers = [
            "Fw/FPrimeBasicTypes.hpp",
            "Fw/Types/Assert.hpp",
            "Fw/Types/Serializable.hpp",
            "Fw/Types/String.hpp",
        ];
        let mut content = vec![Line::blank()];
        content.extend(headers.iter().map(|header| header_line(header)));
        lines_member(content, LinesOutput::Hpp)
    }

    fn get_cpp_includes(&self) -> Member {
        let mut content = vec![Line::blank()];
        content.extend(
            ["cstring", "limits"]
                .iter()
                .map(|header| line(system_header_string(header))),
        );
        content.push(Line::blank());
        let include_path = self.s.get_include_path(&self.symbol, &self.file_name);
        content.push(header_line(&include_path));
        lines_member(content, LinesOutput::Cpp)
    }

    fn get_class_members(&self) -> Vec<ClassMember> {
        [
            self.get_type_members(),
            self.get_constant_members(),
            self.get_constructor_members(),
            self.get_operator_members(),
            self.get_member_function_members(),
            self.get_static_function_members(),
            self.get_public_member_variable_members(),
            self.get_private_member_variable_members(),
        ]
        .concat()
    }

    fn get_constant_members(&self) -> Vec<ClassMember> {
        let num_constants = self.def.constants.len();
        let mut content = write_access_tag("public");
        content.extend(write_banner_comment("Constants"));
        content.extend(add_blank_prefix(wrap_in_enum(lines(&format!(
            "//! The size of the serial representation
            |SERIALIZED_SIZE = sizeof(SerialType),
            |//! The number of enumerated constants
            |NUM_CONSTANTS = {num_constants},"
        )))));
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }

    fn get_type_members(&self) -> Vec<ClassMember> {
        let rep_type_name = self.rep_type.to_string();
        let constants = self
            .def
            .constants
            .iter()
            .zip(&self.constants)
            .flat_map(|(constant, (name, value))| {
                let mut ll = annotation_cpp_writer::write_pre_comment(constant);
                ll.push(line(format!("{name} = {value},")));
                ll
            })
            .collect();
        let content = [
            write_access_tag("public"),
            write_banner_comment("Types"),
            lines(&format!(
                "
                |//! The serial representation type
                |using SerialType = {rep_type_name};
                |
                |//! The raw enum type"
            )),
            wrap_in_scope("enum T {", constants, "};"),
            lines(
                "
                |//! For backwards compatibility
                |using t = enum T;",
            ),
        ]
        .concat();
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }

    fn get_constructor_members(&self) -> Vec<ClassMember> {
        let name = &self.name;
        let default_value = &self.default_value;
        let content = [
            write_access_tag("public"),
            write_banner_comment("Constructors"),
            lines(&format!(
                "
                |//! Constructor (default value of {default_value})
                |{name}()
                |{{
                |  this->e = {default_value};
                |}}
                |
                |//! Constructor (user-provided value)
                |{name}(
                |    const enum T e1 //!< The raw enum value
                |)
                |{{
                |  FW_ASSERT(isValid(e1), static_cast<FwAssertArgType>(e1));
                |  this->e = e1;
                |}}
                |
                |//! Constructor (serial representation value)
                |{name}(
                |    const SerialType e1 //!< The serial representation value
                |)
                |{{
                |  FW_ASSERT(isValid(e1), static_cast<FwAssertArgType>(e1));
                |  this->e = static_cast<enum T>(e1);
                |}}
                |
                |//! Copy constructor
                |{name}(
                |    const {name}& obj //!< The source object
                |)
                |{{
                |  this->e = obj.e;
                |#ifdef BUILD_UT
                |this->m_serializeValueIsSet = obj.m_serializeValueIsSet;
                |this->m_serializeValue = obj.m_serializeValue;
                |#endif
                |}}"
            )),
        ]
        .concat();
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }

    fn get_operator_members(&self) -> Vec<ClassMember> {
        let name = &self.name;
        let assignment = |comment: &str, param: Param, body: &str| {
            function(
                comment,
                "operator=",
                vec![param],
                &format!("{name}&"),
                lines(body),
            )
        };
        let mut members = vec![
            lines_class_member(write_access_tag("public"), LinesOutput::Hpp),
            lines_class_member(write_banner_comment("Operators"), LinesOutput::Both),
            ClassMember::Function(assignment(
                "Copy assignment operator (object)",
                Param::new(Type::new(format!("const {name}&")), "obj")
                    .with_comment("The source object"),
                "this->e = obj.e;
                |#ifdef BUILD_UT
                |this->m_serializeValueIsSet = obj.m_serializeValueIsSet;
                |this->m_serializeValue = obj.m_serializeValue;
                |#endif
                |return *this;",
            )),
            ClassMember::Function(assignment(
                "Assignment operator (serial representation value)",
                Param::new(Type::new("SerialType"), "e1")
                    .with_comment("The serial representation value"),
                "FW_ASSERT(isValid(e1), static_cast<FwAssertArgType>(e1));
                |this->e = static_cast<enum T>(e1);
                |#ifdef BUILD_UT
                |this->m_serializeValueIsSet = false;
                |this->m_serializeValue = 0;
                |#endif
                |return *this;",
            )),
            ClassMember::Function(assignment(
                "Copy assignment operator (raw enum)",
                Param::new(Type::new("enum T"), "e1").with_comment("The enum value"),
                "FW_ASSERT(isValid(e1), static_cast<FwAssertArgType>(e1));
                |this->e = e1;
                |#ifdef BUILD_UT
                |this->m_serializeValueIsSet = false;
                |this->m_serializeValue = 0;
                |#endif
                |return *this;",
            )),
            lines_class_member(
                lines(
                    "
                    |//! Conversion operator
                    |operator enum T() const
                    |{
                    |  return this->e;
                    |}
                    |
                    |//! Equality operator
                    |bool operator==(enum T e1) const
                    |{
                    |  return this->e == e1;
                    |}
                    |
                    |//! Inequality operator
                    |bool operator!=(enum T e1) const
                    |{
                    |  return !(*this == e1);
                    |}",
                ),
                LinesOutput::Hpp,
            ),
        ];
        members.extend(write_ostream_operator(
            name,
            lines(
                "Fw::String s;
                |obj.toString(s);
                |os << s;
                |return os;",
            ),
        ));
        members
    }

    fn get_member_function_members(&self) -> Vec<ClassMember> {
        let mut members = vec![
            ClassMember::Function(self.get_is_valid_function()),
            ClassMember::Function(self.get_serialize_to_function()),
            ClassMember::Function(self.get_deserialize_from_function()),
        ];
        members.extend(wrap_class_members_in_if_directive(
            "#if FW_SERIALIZABLE_TO_STRING",
            vec![ClassMember::Function(self.get_to_string_function())],
            LinesOutput::Both,
        ));
        members.extend(wrap_class_members_in_if_directive(
            "#ifdef BUILD_UT",
            vec![ClassMember::Function(
                self.get_set_serialize_value_function(),
            )],
            LinesOutput::Both,
        ));
        add_access_tag_and_comment(
            "public",
            "Member functions",
            members,
            LinesOutput::Both,
            None,
        )
    }

    fn get_is_valid_function(&self) -> Function {
        Function {
            is_const: true,
            ..function(
                "Check raw enum value for validity",
                "isValid",
                Vec::new(),
                "bool",
                lines(&format!("return {}::isValid(this->e);", self.name)),
            )
        }
    }

    fn get_serialize_to_function(&self) -> Function {
        Function {
            is_const: true,
            ..function(
                "Serialize raw enum value to SerialType",
                "serializeTo",
                serial_buffer_params(),
                "Fw::SerializeStatus",
                lines(
                    "SerialType es = static_cast<SerialType>(this->e);
                    |#ifdef BUILD_UT
                    |// Unit testing only: On request, override the enum value
                    |// with the numeric value, which is allowed to be invalid
                    |if (this->m_serializeValueIsSet) {
                    |  es = this->m_serializeValue;
                    |}
                    |#endif
                    |const Fw::SerializeStatus status = buffer.serializeFrom(es, mode);
                    |return status;",
                ),
            )
        }
    }

    fn get_deserialize_from_function(&self) -> Function {
        let name = &self.name;
        function(
            "Deserialize raw enum value from SerialType",
            "deserializeFrom",
            serial_buffer_params(),
            "Fw::SerializeStatus",
            lines(&format!(
                "SerialType es;
                |Fw::SerializeStatus status = buffer.deserializeTo(es, mode);
                |if ((status == Fw::FW_SERIALIZE_OK) && !{name}::isValid(es)) {{
                |  status = Fw::FW_DESERIALIZE_FORMAT_ERROR;
                |}}
                |if (status == Fw::FW_SERIALIZE_OK) {{
                |  this->e = static_cast<enum T>(es);
                |}}
                |return status;"
            )),
        )
    }

    fn get_to_string_function(&self) -> Function {
        let mut cases: Vec<Line> = self
            .constants
            .iter()
            .flat_map(|(name, _)| {
                lines(&format!(
                    "case {name}:
                    |  s = \"{name}\";
                    |  break;"
                ))
            })
            .collect();
        cases.extend(lines(
            "default:
            |  s = \"[invalid]\";
            |  break;",
        ));
        let format = format_cpp_writer::get_decimal_format(self.format_type());
        let body = [
            lines("Fw::String s;"),
            wrap_in_scope("switch (e) {", cases, "}"),
            lines(&format!("sb.format(\"%s ({format})\", s.toChar(), e);")),
        ]
        .concat();
        Function {
            is_const: true,
            ..function(
                "Convert enum to string",
                "toString",
                vec![
                    Param::new(Type::new("Fw::StringBase&"), "sb")
                        .with_comment("The StringBase object to hold the result"),
                ],
                "void",
                body,
            )
        }
    }

    fn get_set_serialize_value_function(&self) -> Function {
        function(
            "Set the value to use for serialization (unit testing only)",
            "setSerializeValue",
            vec![
                Param::new(Type::new("SerialType"), "serializeValue")
                    .with_comment("The serialize value"),
            ],
            "void",
            lines(
                "this->m_serializeValue = serializeValue;
                |this->m_serializeValueIsSet = true;",
            ),
        )
    }

    fn get_static_function_members(&self) -> Vec<ClassMember> {
        let mut body = self.write_intervals("serialTypeValue");
        if let Some(first) = body.first_mut() {
            first.string.insert_str(0, "return ");
        }
        if let Some(last) = body.last_mut() {
            last.string.push(';');
        }
        let is_valid = Function {
            sv_qualifier: SvQualifier::Static,
            ..function(
                "Check serial type value for validity",
                "isValid",
                vec![
                    Param::new(Type::new("SerialType"), "serialTypeValue")
                        .with_comment("The serial type value"),
                ],
                "bool",
                body,
            )
        };
        add_access_tag_and_comment(
            "public",
            "Static functions",
            vec![ClassMember::Function(is_valid)],
            LinesOutput::Both,
            None,
        )
    }

    fn get_public_member_variable_members(&self) -> Vec<ClassMember> {
        add_access_tag_and_comment(
            "public",
            "Public member variables",
            vec![lines_class_member(
                lines(
                    "
                    |//! The raw enum value
                    |enum T e;",
                ),
                LinesOutput::Hpp,
            )],
            LinesOutput::Hpp,
            None,
        )
    }

    fn get_private_member_variable_members(&self) -> Vec<ClassMember> {
        let variables = lines_class_member(
            lines(
                "
                |//! Whether the serialize value is set (unit testing only).
                |//! When this flag is set to true, the serializeTo function
                |//! uses the serialize value instead of the raw enum value
                |//! when serializing the enum instance. This allows serialization
                |//! of invalid values that can't be represented as the raw enum type.
                |bool m_serializeValueIsSet = false;
                |
                |//! The serialize value
                |SerialType m_serializeValue = 0;",
            ),
            LinesOutput::Hpp,
        );
        add_access_tag_and_comment(
            "private",
            "Private member variables",
            wrap_class_members_in_if_directive(
                "#ifdef BUILD_UT",
                vec![variables],
                LinesOutput::Hpp,
            ),
            LinesOutput::Hpp,
            None,
        )
    }

    /// A C++ expression that holds if `v` is in the interval.
    fn write_interval(&self, v: &str, interval: &Interval) -> String {
        let ((lower_name, lower_value), (upper_name, upper_value)) = interval;
        let (min_value, max_value) = range(self.rep_type);
        if lower_value == upper_value {
            format!("({v} == {lower_name})")
        } else if *lower_value <= BigInt::from(min_value) {
            format!("({v} <= {upper_name})")
        } else if *upper_value >= BigInt::from(max_value) {
            format!("({v} >= {lower_name})")
        } else {
            format!("(({v} >= {lower_name}) && ({v} <= {upper_name}))")
        }
    }

    fn write_intervals(&self, v: &str) -> Vec<Line> {
        let intervals = self.intervals();
        let (first, rest) = intervals
            .split_first()
            .expect("an enum has an enumerated constant");
        let mut ll = vec![line(self.write_interval(v, first))];
        ll.extend(
            rest.iter()
                .map(|c| indent_in(line(format!("|| {}", self.write_interval(v, c))))),
        );
        ll
    }

    /// The type that selects the format of the enum value in `toString`:
    /// the type the definition names, or I32.
    fn format_type(&self) -> IntegerKind {
        let Some(type_name) = &self.def.type_name else {
            return IntegerKind::I32;
        };
        match &*crate::cpp_writer_state::representation_type(&self.s.a.type_map[&type_name.id()]) {
            FppType::PrimitiveInt(kind) => *kind,
            _ => panic!("internal error: the representation type of an enum is an integer type"),
        }
    }
}

/// The least and the greatest value of an integer type.
fn range(kind: IntegerKind) -> (i128, i128) {
    let bits = kind.bit_width();
    match kind.signedness() {
        Signedness::Unsigned => (0, (1 << bits) - 1),
        Signedness::Signed => (-(1 << (bits - 1)), (1 << (bits - 1)) - 1),
    }
}

#[cfg(test)]
mod tests {
    use crate::test_support::{assert_has_lines, generate};

    #[test]
    fn the_representation_type_is_the_serial_type() {
        let files = generate("enum E : U8 { A = 1, B = 2 } default B");
        assert_has_lines(&files["EEnumAc.hpp"], "using SerialType = U8;");
        assert_has_lines(&files["EEnumAc.hpp"], "A = 1,\nB = 2,");
        assert_has_lines(&files["EEnumAc.hpp"], "NUM_CONSTANTS = 2,");
    }

    #[test]
    fn the_default_representation_type_is_i32() {
        let files = generate("enum D { X, Y }");
        assert_has_lines(&files["DEnumAc.hpp"], "using SerialType = I32;");
        assert_has_lines(&files["DEnumAc.hpp"], "X = 0,\nY = 1,");
    }

    #[test]
    fn contiguous_constants_are_valid_as_one_interval() {
        let files = generate("enum E { A = 1, B = 2, C = 3, D = 7 }");
        assert_has_lines(
            &files["EEnumAc.cpp"],
            "return ((serialTypeValue >= A) && (serialTypeValue <= C))
              || (serialTypeValue == D);",
        );
    }
}
