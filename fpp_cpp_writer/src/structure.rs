//! C++ for structs (`StructCppWriter.scala`).

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{
    Class, ClassMember, Constructor, CppDoc, Function, LinesOutput, Member, Param, Type,
};
use crate::cpp_writer::{self, CppWriterResult, header_line};
use crate::cpp_writer_state::{CppWriterState, header_string, is_primitive};
use crate::utils::{
    add_access_tag_and_comment, function, get_buffer_name, lines_class_member, lines_member,
    promote_f32_to_f64, serial_buffer_params, wrap_class_members_in_if_directive, wrap_in_enum,
    wrap_in_for_loop, wrap_in_if, wrap_in_namespaces, wrap_in_scope, write_member_decl,
    write_ostream_operator, write_static_serialized_size_expr,
};
use crate::{format_cpp_writer, type_cpp_writer, value_cpp_writer};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::{
    AnonStructValue, FormatReplacementKind, StructType, Symbol, Type as FppType, Value,
};
use fpp_ast::{AstNode, DefStruct};
use fpp_codegen::{Line, add_blank_prefix, indent_in, line, lines};
use std::sync::Arc;

/// Writes the files of a struct.
pub fn write(s: &mut CppWriterState, def: &DefStruct) -> CppWriterResult {
    let used_symbols: Vec<Symbol> = UsedSymbols::shallow(s.a, def).into_iter().collect();
    let symbol_headers = s.write_include_directives(&used_symbols);
    let cpp_doc = StructCppWriter::new(s, def, symbol_headers).write();
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

/// Whether a getter returns a reference to const.
#[derive(Clone, Copy, PartialEq, Eq)]
enum ReturnMode {
    Const,
    NonConst,
}

/// A member of the struct.
struct StructMember {
    name: String,
    t: Arc<FppType>,
    /// The name of the C++ type.
    type_name: String,
    /// The size, if the member is an array.
    size: Option<u32>,
    /// Whether the default value of the member is the one of its type, so
    /// that value initialization gives it.
    has_type_default: bool,
}

impl StructMember {
    fn underlying_type(&self) -> Arc<FppType> {
        crate::cpp_writer_state::representation_type(&self.t)
    }

    fn is_string(&self) -> bool {
        matches!(&*self.underlying_type(), FppType::String(_))
    }

    /// Whether the constructors initialize the member in the member
    /// initializer list.
    fn in_initializer_list(&self) -> bool {
        self.has_type_default || self.size.is_none()
    }

    /// The name of the type alias of an array member.
    fn member_type_name(&self) -> String {
        format!("Type_of_{}", self.name)
    }
}

struct StructCppWriter<'a> {
    s: &'a CppWriterState<'a>,
    def: &'a DefStruct,
    symbol: Symbol,
    struct_name: String,
    file_name: String,
    struct_type: &'a StructType,
    default_value: AnonStructValue,
    /// The members, in the order of the definition.
    members: Vec<StructMember>,
    /// The include directives of the headers of the used symbols.
    symbol_headers: Vec<String>,
}

impl<'a> StructCppWriter<'a> {
    fn new(
        s: &'a CppWriterState<'a>,
        def: &'a DefStruct,
        symbol_headers: Vec<String>,
    ) -> StructCppWriter<'a> {
        let symbol = symbol_of(s, def);
        let struct_name = s.get_name(&symbol);
        let t = &s.a.type_map[&def.id()];
        let FppType::Struct(struct_type) = &**t else {
            panic!("internal error: the type of a struct definition is a struct type")
        };
        let default_value = match t.default_value() {
            Some(Value::Struct(value)) => value.anon_struct,
            _ => panic!("internal error: a struct type has a struct default value"),
        };
        let members = def
            .members
            .iter()
            .map(|member| {
                let name = member.name.data.clone();
                let t = struct_type
                    .anon_struct
                    .get_member(&name)
                    .expect("internal error: a struct type has the members of its definition")
                    .clone();
                let has_type_default = !matches!(
                    &*crate::cpp_writer_state::representation_type(&t),
                    FppType::String(_)
                ) && crate::cpp_writer_state::value_initialized(&t)
                    .is_some_and(|type_default| {
                        value_cpp_writer::equal(&type_default, &default_value.members[&name])
                    });
                StructMember {
                    type_name: type_cpp_writer::get_name_with_string_type(
                        s,
                        &t,
                        "Fw::ExternalString",
                    ),
                    size: struct_type.sizes.get(&name).copied(),
                    name,
                    t,
                    has_type_default,
                }
            })
            .collect();
        StructCppWriter {
            s,
            def,
            file_name: file_names::get_struct(&struct_name),
            symbol,
            struct_name,
            struct_type,
            default_value,
            members,
            symbol_headers,
        }
    }

    fn write(&self) -> CppDoc {
        let include_guard = self
            .s
            .include_guard_from_qualified_name(&self.symbol, &self.file_name);
        cpp_writer::create_cpp_doc(
            &format!("{} struct", self.struct_name),
            &self.file_name,
            &include_guard,
            self.get_members(),
            self.s.tool_name.as_deref(),
        )
    }

    fn array_members(&self) -> impl Iterator<Item = (&StructMember, u32)> {
        self.members
            .iter()
            .filter_map(|member| member.size.map(|size| (member, size)))
    }

    fn non_array_members(&self) -> impl Iterator<Item = &StructMember> {
        self.members.iter().filter(|member| member.size.is_none())
    }

    fn has_array_members(&self) -> bool {
        self.array_members().next().is_some()
    }

    /// For loops that set the value of each array member.
    fn write_array_setters(&self, get_value: impl Fn(&str) -> String) -> Vec<Line> {
        self.array_members()
            .flat_map(|(member, size)| {
                write_array_member_setter(member, size, &get_value(&member.name))
            })
            .collect()
    }

    fn get_members(&self) -> Vec<Member> {
        let class = Member::Class(Class {
            comment: annotation_cpp_writer::as_string_opt(self.def),
            name: self.struct_name.clone(),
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
        let mut headers: Vec<String> = [
            "Fw/FPrimeBasicTypes.hpp",
            "Fw/Types/ExternalString.hpp",
            "Fw/Types/Serializable.hpp",
            "Fw/Types/String.hpp",
        ]
        .iter()
        .map(|header| header_string(header))
        .collect();
        headers.extend(self.symbol_headers.iter().cloned());
        headers.sort();
        lines_member(
            add_blank_prefix(headers.into_iter().map(line).collect()),
            LinesOutput::Hpp,
        )
    }

    fn get_cpp_includes(&self) -> Member {
        let mut headers = [
            "Fw/Types/Assert.hpp".to_string(),
            self.s.get_include_path(&self.symbol, &self.file_name),
        ];
        headers.sort();
        let mut content = vec![Line::blank()];
        content.extend(headers.iter().map(|header| header_line(header)));
        lines_member(content, LinesOutput::Cpp)
    }

    fn get_class_members(&self) -> Vec<ClassMember> {
        [
            self.get_type_members(),
            self.get_constant_members(),
            self.get_constructor_members(),
            self.get_operator_members(),
            self.get_function_members(),
            self.get_variable_members(),
        ]
        .concat()
    }

    /// Type aliases for the types of the array members, to work around the
    /// C++ array syntax.
    fn get_type_members(&self) -> Vec<ClassMember> {
        let type_aliases: Vec<Line> = self
            .array_members()
            .flat_map(|(member, size)| {
                lines(&format!(
                    "
                    |//! The type of {}
                    |using {} = {}[{size}];",
                    member.name,
                    member.member_type_name(),
                    member.type_name
                ))
            })
            .collect();
        let members = if type_aliases.is_empty() {
            Vec::new()
        } else {
            vec![lines_class_member(type_aliases, LinesOutput::Hpp)]
        };
        add_access_tag_and_comment("public", "Types", members, LinesOutput::Hpp, None)
    }

    fn get_constant_members(&self) -> Vec<ClassMember> {
        let mut constants = lines(
            "//! The size of the serial representation
            |SERIALIZED_SIZE =",
        );
        constants.extend(
            lines(&self.get_serialized_size_expr())
                .into_iter()
                .map(indent_in),
        );
        let serialized_size_enum =
            lines_class_member(add_blank_prefix(wrap_in_enum(constants)), LinesOutput::Hpp);
        add_access_tag_and_comment(
            "public",
            "Constants",
            vec![serialized_size_enum],
            LinesOutput::Hpp,
            None,
        )
    }

    fn get_serialized_size_expr(&self) -> String {
        if self.members.is_empty() {
            return "0".to_string();
        }
        let terms: Vec<String> = self
            .members
            .iter()
            .map(|member| {
                let size = write_static_serialized_size_expr(self.s, &member.t, &member.type_name);
                match member.size {
                    Some(n) => format!("{size} * {n}"),
                    None => size,
                }
            })
            .collect();
        terms.join(" +\n")
    }

    fn get_constructor_members(&self) -> Vec<ClassMember> {
        let mut constructors = vec![self.get_default_value_constructor()];
        if !self.members.is_empty() {
            constructors.push(self.get_member_constructor());
        }
        constructors.push(self.get_copy_constructor());
        if self.has_array_members() {
            constructors.push(self.get_scalar_array_constructor());
        }
        add_access_tag_and_comment(
            "public",
            "Constructors",
            constructors
                .into_iter()
                .map(ClassMember::Constructor)
                .collect(),
            LinesOutput::Both,
            None,
        )
    }

    fn get_default_value_constructor(&self) -> Constructor {
        let default_of = |member: &StructMember| &self.default_value.members[&member.name];
        let mut initializers = vec!["Serializable()".to_string()];
        initializers.extend(
            self.members
                .iter()
                .filter(|member| member.in_initializer_list())
                .map(|member| {
                    let name = &member.name;
                    if member.has_type_default {
                        return format!("m_{name}()");
                    }
                    match default_of(member) {
                        Value::Struct(value) => format!(
                            "m_{name}({})",
                            value_cpp_writer::write_struct_members(self.s, value)
                        ),
                        Value::AbsType(_) => format!("m_{name}()"),
                        value => write_initializer(member, &value_cpp_writer::write(self.s, value)),
                    }
                }),
        );
        let body = self
            .array_members()
            .filter(|(member, _)| !member.has_type_default)
            .flat_map(|(member, size)| {
                let value = value_cpp_writer::write(self.s, default_of(member));
                write_array_member_setter(member, size, &value)
            })
            .collect();
        constructor(
            "Constructor (default value)",
            Vec::new(),
            initializers,
            body,
        )
    }

    fn get_member_constructor(&self) -> Constructor {
        constructor(
            "Member constructor",
            self.members.iter().map(write_member_as_param).collect(),
            self.write_initializer_list(|n| n.to_string()),
            self.write_array_setters(|n| format!("{n}[i]")),
        )
    }

    fn get_copy_constructor(&self) -> Constructor {
        let mut body = if self.members.is_empty() {
            lines("(void) obj;")
        } else {
            Vec::new()
        };
        body.extend(self.write_array_setters(|n| format!("obj.m_{n}[i]")));
        constructor(
            "Copy constructor",
            vec![self.object_param("The source object")],
            self.write_initializer_list(|n| format!("obj.m_{n}")),
            body,
        )
    }

    fn get_scalar_array_constructor(&self) -> Constructor {
        constructor(
            "Member constructor (scalar values for arrays)",
            self.members
                .iter()
                .map(write_member_as_param_scalar)
                .collect(),
            self.write_initializer_list(|n| n.to_string()),
            self.write_array_setters(|n| n.to_string()),
        )
    }

    /// A parameter that is a reference to const to an object of the class.
    fn object_param(&self, comment: &str) -> Param {
        Param::new(Type::new(format!("const {}&", self.struct_name)), "obj").with_comment(comment)
    }

    fn write_initializer_list(&self, get_value: impl Fn(&str) -> String) -> Vec<String> {
        let mut initializers = vec!["Serializable()".to_string()];
        initializers.extend(
            self.non_array_members()
                .map(|member| write_initializer(member, &get_value(&member.name))),
        );
        initializers
    }

    fn get_operator_members(&self) -> Vec<ClassMember> {
        let mut members = vec![
            ClassMember::Function(self.get_copy_assignment_operator()),
            ClassMember::Function(self.get_equality_operator()),
            ClassMember::Function(self.get_inequality_operator()),
        ];
        members.extend(write_ostream_operator(
            &self.struct_name,
            lines(
                "Fw::String s;
                |obj.toString(s);
                |os << s.toChar();
                |return os;",
            ),
        ));
        add_access_tag_and_comment("public", "Operators", members, LinesOutput::Both, None)
    }

    fn get_copy_assignment_operator(&self) -> Function {
        let body = if self.members.is_empty() {
            lines(
                "(void) obj;
                |return *this;",
            )
        } else {
            let args: Vec<String> = self
                .members
                .iter()
                .map(|member| format!("obj.m_{}", member.name))
                .collect();
            [
                wrap_in_if("this == &obj", lines("return *this;")),
                vec![Line::blank()],
                lines(&format!("set({});", args.join(", "))),
                lines("return *this;"),
            ]
            .concat()
        };
        function(
            "Copy assignment operator",
            "operator=",
            vec![self.object_param("The source object")],
            &format!("{}&", self.struct_name),
            body,
        )
    }

    fn get_inequality_operator(&self) -> Function {
        Function {
            is_const: true,
            ..function(
                "Inequality operator",
                "operator!=",
                vec![self.object_param("The other object")],
                "bool",
                lines("return !(*this == obj);"),
            )
        }
    }

    fn get_equality_operator(&self) -> Function {
        let body = if self.members.is_empty() {
            lines(
                "(void) obj;
                |return true;",
            )
        } else if self.has_array_members() {
            self.write_equality_with_array_members()
        } else {
            self.write_equality_without_array_members()
        };
        Function {
            is_const: true,
            ..function(
                "Equality operator",
                "operator==",
                vec![self.object_param("The other object")],
                "bool",
                body,
            )
        }
    }

    /// The comparisons of the members that are not arrays, one per line.
    fn non_array_member_check(&self) -> Vec<Line> {
        let checks: Vec<String> = self
            .non_array_members()
            .map(|member| format!("(this->m_{0} == obj.m_{0})", member.name))
            .collect();
        lines(&checks.join(" &&\n"))
    }

    fn write_equality_without_array_members(&self) -> Vec<Line> {
        let check = self.non_array_member_check();
        if self.non_array_members().count() == 1 {
            lines(&format!("return {};", check[0]))
        } else {
            [
                address_equality_check(),
                wrap_in_scope("return (", check, ");"),
            ]
            .concat()
        }
    }

    fn write_equality_with_array_members(&self) -> Vec<Line> {
        let check = self.non_array_member_check();
        let mut out = address_equality_check();
        match self.non_array_members().count() {
            0 => {}
            1 => {
                out.push(Line::blank());
                out.extend(lines("// Compare non-array members"));
                out.extend(wrap_in_if(
                    &format!("!{}", check[0]),
                    lines("return false;"),
                ));
            }
            _ => {
                out.push(Line::blank());
                out.extend(lines(
                    "// Compare non-array members
                    |if (!(",
                ));
                out.extend(check.into_iter().map(indent_in));
                out.extend(lines(
                    ")) {
                    |  return false;
                    |}",
                ));
            }
        }
        out.push(Line::blank());
        out.extend(lines("// Compare array members"));
        for (member, size) in self.array_members() {
            out.extend(iterate_n(
                size,
                wrap_in_if(
                    &format!("!(this->m_{0}[i] == obj.m_{0}[i])", member.name),
                    lines("return false;"),
                ),
            ));
        }
        out.push(Line::blank());
        out.extend(lines("return true;"));
        out
    }

    fn get_function_members(&self) -> Vec<ClassMember> {
        let mut members = vec![
            ClassMember::Function(self.get_serialize_to_function_member()),
            ClassMember::Function(self.get_deserialize_from_function_member()),
            ClassMember::Function(self.get_serialized_size_function_member()),
        ];
        members.extend(wrap_class_members_in_if_directive(
            "#if FW_SERIALIZABLE_TO_STRING",
            vec![ClassMember::Function(self.get_to_string_function_member())],
            LinesOutput::Both,
        ));
        members.extend(self.get_getter_function_members());
        members.extend(self.get_setter_function_members());
        add_access_tag_and_comment(
            "public",
            "Member functions",
            members,
            LinesOutput::Both,
            None,
        )
    }

    /// The body of `serializeTo` or `deserializeFrom`, which applies the
    /// function `call` of the serial buffer to each member.
    fn write_serialize_function_body(&self, call: &str) -> Vec<Line> {
        if self.members.is_empty() {
            return lines(
                "(void) buffer;
                |(void) mode;
                |return Fw::FW_SERIALIZE_OK;",
            );
        }
        let write_call = |member: &str| {
            let mut out = vec![line(format!(
                "status = buffer.{call}(this->m_{member}, mode);"
            ))];
            out.extend(wrap_in_if(
                "status != Fw::FW_SERIALIZE_OK",
                lines("return status;"),
            ));
            out
        };
        let mut body = lines("Fw::SerializeStatus status;");
        body.push(Line::blank());
        for member in &self.members {
            match member.size {
                Some(size) => {
                    body.extend(iterate_n(size, write_call(&format!("{}[i]", member.name))))
                }
                None => body.extend(write_call(&member.name)),
            }
        }
        body.push(Line::blank());
        body.extend(lines("return status;"));
        body
    }

    fn get_serialize_to_function_member(&self) -> Function {
        Function {
            is_const: true,
            ..function(
                "Serialization",
                "serializeTo",
                serial_buffer_params(),
                "Fw::SerializeStatus",
                self.write_serialize_function_body("serializeFrom"),
            )
        }
    }

    fn get_deserialize_from_function_member(&self) -> Function {
        function(
            "Deserialization",
            "deserializeFrom",
            serial_buffer_params(),
            "Fw::SerializeStatus",
            self.write_serialize_function_body("deserializeTo"),
        )
    }

    fn get_serialized_size_function_member(&self) -> Function {
        let code_for_member = |member: &StructMember| {
            let name = &member.name;
            let underlying_type = member.underlying_type();
            match &*underlying_type {
                FppType::Array(_)
                | FppType::Struct(_)
                | FppType::String(_)
                | FppType::Vector(_) => match member.size {
                    // As in the reference, the loop is text, whose
                    // indentation is part of the lines
                    Some(size) => wrap_in_for_loop(
                        "U32 index = 0",
                        &format!("index < {size}"),
                        "index++",
                        lines(&format!("size += this->m_{name}[index].serializedSize();")),
                    )
                    .iter()
                    .map(Line::to_string)
                    .collect::<Vec<_>>()
                    .join("\n"),
                    None => format!("size += this->m_{name}.serializedSize();"),
                },
                _ => {
                    let size = write_static_serialized_size_expr(
                        self.s,
                        &underlying_type,
                        &member.type_name,
                    );
                    match member.size {
                        Some(n) => format!("size += {size} * {n};"),
                        None => format!("size += {size};"),
                    }
                }
            }
        };
        let body = if self.members.is_empty() {
            lines("return 0;")
        } else {
            let code: Vec<String> = self.members.iter().map(code_for_member).collect();
            [
                lines("FwSizeType size = 0;"),
                lines(&code.join("\n")),
                lines("return size;"),
            ]
            .concat()
        };
        Function {
            is_const: true,
            ..function(
                "Get the dynamic serialized size of the struct",
                "serializedSize",
                Vec::new(),
                "FwSizeType",
                body,
            )
        }
    }

    /// The C++ format string of a member. As in the reference, the format is
    /// looked up under the name of the struct, so the format of a member
    /// applies only if a member has that name.
    fn format_str(&self, member: &StructMember) -> String {
        match self.struct_type.formats.get(&self.struct_name) {
            Some(format) => format_cpp_writer::write(format, &member.t),
            None => format_cpp_writer::write_field(&FormatReplacementKind::Default, &member.t),
        }
    }

    fn get_to_string_function_member(&self) -> Function {
        let body = if self.members.is_empty() {
            lines("sb = \"()\";")
        } else {
            // A member that is an array or not a string is formatted into a
            // temporary string
            let needs_tmp_string = self
                .members
                .iter()
                .any(|member| !member.is_string() || member.size.is_some());
            let mut body = Vec::new();
            if needs_tmp_string {
                body.extend(lines("Fw::String tmp;"));
            }
            body.extend(lines("sb = \"( \";"));
            for (index, member) in self.members.iter().enumerate() {
                body.extend(self.write_to_string_code_for_member(member, index));
            }
            body.extend(lines("sb += \" )\";"));
            body
        };
        Function {
            is_const: true,
            ..function(
                "Convert struct to string",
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

    fn write_to_string_code_for_member(&self, member: &StructMember, index: usize) -> Vec<Line> {
        let name = &member.name;
        let mut out = Vec::new();
        if index > 0 {
            out.extend(lines("sb += \", \";"));
        }
        out.extend(lines(&format!(
            "
            |// Format {name}
            |sb += \"{name} = \";"
        )));
        match member.size {
            Some(size) => out.extend(self.write_to_string_code_for_array_member(member, size)),
            None => out.extend(self.write_to_string_code_for_non_array_member(member)),
        }
        out
    }

    fn write_to_string_code_for_array_member(&self, member: &StructMember, size: u32) -> Vec<Line> {
        let name = &member.name;
        let t = member.underlying_type();
        let fill_tmp_string = if member.is_string() {
            format!("tmp = this->m_{name}[i];")
        } else if is_primitive(&t) {
            format!(
                "tmp.format(\"{}\", {});",
                self.format_str(member),
                promote_f32_to_f64(&t, &format!("this->m_{name}[i]"))
            )
        } else {
            format!("this->m_{name}[i].toString(tmp);")
        };
        [
            lines("sb += \"[ \";"),
            iterate_n(
                size,
                lines(&format!(
                    "{fill_tmp_string}
                    |if (i > 0) {{
                    |  sb += \", \";
                    |}}
                    |sb += tmp;"
                )),
            ),
            lines("sb += \" ]\";"),
        ]
        .concat()
    }

    fn write_to_string_code_for_non_array_member(&self, member: &StructMember) -> Vec<Line> {
        let name = &member.name;
        let t = member.underlying_type();
        if member.is_string() {
            lines(&format!("sb += this->m_{name};"))
        } else if is_primitive(&t) {
            lines(&format!(
                "tmp.format(\"{}\", {});
                |sb += tmp;",
                self.format_str(member),
                promote_f32_to_f64(&t, &format!("this->m_{name}"))
            ))
        } else {
            lines(&format!(
                "this->m_{name}.toString(tmp);
                |sb += tmp;"
            ))
        }
    }

    fn get_getter_function_members(&self) -> Vec<ClassMember> {
        if self.members.is_empty() {
            return Vec::new();
        }
        let mut members = vec![lines_class_member(
            write_banner_comment("Getter functions"),
            LinesOutput::Hpp,
        )];
        members.extend(self.members.iter().map(get_getter_function_member));
        members
    }

    fn get_setter_function_members(&self) -> Vec<ClassMember> {
        if self.members.is_empty() {
            return Vec::new();
        }
        let mut members = vec![
            lines_class_member(write_banner_comment("Setter functions"), LinesOutput::Both),
            ClassMember::Function(self.get_all_setter_function_member()),
        ];
        members.extend(
            self.members
                .iter()
                .map(|member| ClassMember::Function(get_single_setter_function_member(member))),
        );
        members
    }

    fn get_all_setter_function_member(&self) -> Function {
        let mut body: Vec<Line> = self
            .non_array_members()
            .map(|member| line(format!("this->m_{0} = {0};", member.name)))
            .collect();
        if self.has_array_members() {
            body.push(Line::blank());
            body.extend(self.write_array_setters(|n| format!("{n}[i]")));
        }
        function(
            "Set all members",
            "set",
            self.members.iter().map(write_member_as_param).collect(),
            "void",
            body,
        )
    }

    fn get_variable_members(&self) -> Vec<ClassMember> {
        let members = if self.members.is_empty() {
            Vec::new()
        } else {
            let declarations = self
                .members
                .iter()
                .flat_map(|member| {
                    lines(&write_member_decl(
                        self.s,
                        &member.type_name,
                        &member.name,
                        &member.t,
                        "m_",
                        member.size.map(|size| size.to_string()).as_deref(),
                    ))
                })
                .collect();
            vec![lines_class_member(
                add_blank_prefix(declarations),
                LinesOutput::Hpp,
            )]
        };
        add_access_tag_and_comment(
            "protected",
            "Member variables",
            members,
            LinesOutput::Hpp,
            None,
        )
    }
}

fn constructor(
    comment: &str,
    params: Vec<Param>,
    initializers: Vec<String>,
    body: Vec<Line>,
) -> Constructor {
    Constructor {
        comment: Some(comment.to_string()),
        params,
        initializers,
        body,
        is_explicit: false,
        cpp_file_name_base: None,
    }
}

/// A for loop that iterates `n` times.
fn iterate_n(n: u32, body: Vec<Line>) -> Vec<Line> {
    wrap_in_for_loop("FwSizeType i = 0", &format!("i < {n}"), "i++", body)
}

fn address_equality_check() -> Vec<Line> {
    lines("if (this == &obj) { return true; }")
}

/// A for loop that sets each element of an array member to a value.
fn write_array_member_setter(member: &StructMember, size: u32, value: &str) -> Vec<Line> {
    let name = &member.name;
    let mut body = Vec::new();
    if member.is_string() {
        let buffer_name = get_buffer_name(name);
        body.extend(lines(&format!(
            "// Initialize the external string
            |this->m_{name}[i].setBuffer(&m_{buffer_name}[i][0], sizeof m_{buffer_name}[i]);
            |// Set the array value"
        )));
    }
    body.extend(lines(&format!("this->m_{name}[i] = {value};")));
    iterate_n(size, body)
}

/// The member initializer of a member that is not an array.
fn write_initializer(member: &StructMember, value: &str) -> String {
    let name = &member.name;
    if member.is_string() {
        let buffer_name = get_buffer_name(name);
        format!("m_{name}(m_{buffer_name}, sizeof m_{buffer_name}, {value})")
    } else {
        format!("m_{name}({value})")
    }
}

fn write_member_as_param(member: &StructMember) -> Param {
    if member.size.is_some() {
        Param::new(
            Type::new(format!("const {}&", member.member_type_name())),
            &member.name,
        )
    } else {
        write_member_as_param_scalar(member)
    }
}

/// A member as a function parameter, with a scalar for an array.
fn write_member_as_param_scalar(member: &StructMember) -> Param {
    let type_name = &member.type_name;
    let t = member.underlying_type();
    let param_type = match &*t {
        FppType::Enum(_) => format!("{type_name}::T"),
        FppType::String(_) => "const Fw::StringBase&".to_string(),
        _ if is_primitive(&t) => type_name.clone(),
        _ => format!("const {type_name}&"),
    };
    Param::new(Type::new(param_type), &member.name)
}

fn write_member_as_return_type(member: &StructMember, return_mode: ReturnMode) -> String {
    let type_name = &member.type_name;
    let maybe_const = match return_mode {
        ReturnMode::Const => "const ",
        ReturnMode::NonConst => "",
    };
    let t = member.underlying_type();
    match &*t {
        _ if member.size.is_some() => format!("{maybe_const}{}&", member.member_type_name()),
        FppType::Enum(_) => format!("{type_name}::T"),
        FppType::String(_) => format!("{maybe_const}Fw::ExternalString&"),
        _ if is_primitive(&t) => type_name.clone(),
        _ => format!("{maybe_const}{type_name}&"),
    }
}

fn get_getter_function_member(member: &StructMember) -> ClassMember {
    let name = &member.name;
    let return_type = write_member_as_return_type(member, ReturnMode::NonConst);
    let t = member.underlying_type();
    // A getter of an enum or a primitive value returns the value
    let value = match &*t {
        _ if member.size.is_some() => None,
        FppType::Enum(_) => Some(format!("this->m_{name}.e")),
        _ if is_primitive(&t) => Some(format!("this->m_{name}")),
        _ => None,
    };
    let content = match value {
        Some(value) => lines(&format!(
            "
            |//! Get member {name}
            |{return_type} get_{name}() const
            |{{
            |  return {value};
            |}}"
        )),
        None => lines(&format!(
            "
            |//! Get member {name}
            |{return_type} get_{name}()
            |{{
            |  return this->m_{name};
            |}}
            |
            |//! Get member {name} (const)
            |{} get_{name}() const
            |{{
            |  return this->m_{name};
            |}}",
            write_member_as_return_type(member, ReturnMode::Const)
        )),
    };
    lines_class_member(content, LinesOutput::Hpp)
}

fn get_single_setter_function_member(member: &StructMember) -> Function {
    let name = &member.name;
    let body = match member.size {
        Some(size) => iterate_n(size, lines(&format!("this->m_{name}[i] = {name}[i];"))),
        None => lines(&format!("this->m_{name} = {name};")),
    };
    function(
        &format!("Set member {name}"),
        &format!("set_{name}"),
        vec![write_member_as_param(member)],
        "void",
        body,
    )
}

#[cfg(test)]
mod tests {
    use crate::test_support::{assert_has_lines, generate};

    const MODEL: &str = "type FwSizeStoreType = U16
        struct T { x: U32, s: string size 8, a: [2] F32 } default { x = 5 }";

    #[test]
    fn a_string_member_is_an_external_string_and_its_buffer() {
        let files = generate(MODEL);
        assert_has_lines(
            &files["TSerializableAc.hpp"],
            "U32 m_x;
             char m___fprime_ac_s_buffer[Fw::StringBase::BUFFER_SIZE(8)];
             Fw::ExternalString m_s;
             F32 m_a[2];",
        );
    }

    #[test]
    fn the_serialized_size_adds_the_sizes_of_the_members() {
        let files = generate(MODEL);
        assert_has_lines(
            &files["TSerializableAc.hpp"],
            "SERIALIZED_SIZE =
             sizeof(U32) +
             Fw::StringBase::STATIC_SERIALIZED_SIZE(8) +
             sizeof(F32) * 2",
        );
    }

    #[test]
    fn the_default_constructor_writes_the_default_value() {
        let files = generate(MODEL);
        assert_has_lines(
            &files["TSerializableAc.cpp"],
            "T() :
             Serializable(),
             m_x(5),
             m_s(m___fprime_ac_s_buffer, sizeof m___fprime_ac_s_buffer, Fw::String(\"\")),
             m_a()",
        );
    }
}
