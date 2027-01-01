//! C++ for arrays (`ArrayCppWriter.scala`).

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::hpp_writer::write_access_tag;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{
    Class, ClassMember, Constructor, CppDoc, Function, LinesOutput, Member, Param, Type,
};
use crate::cpp_writer::{self, CppWriterResult, header_line, system_header_string};
use crate::cpp_writer_state::{
    CppWriterState, header_string, is_primitive, is_string_type, value_initialized,
};
use crate::utils::{
    function, lines_class_member, lines_member, promote_f32_to_f64, serial_buffer_params,
    wrap_class_members_in_if_directive, wrap_in_enum, wrap_in_for_loop, wrap_in_if,
    wrap_in_namespaces, write_ostream_operator, write_static_serialized_size_expr,
    write_string_size,
};
use crate::{format_cpp_writer, type_cpp_writer, value_cpp_writer};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::{ArrayType, FormatReplacementKind, Symbol, Type as FppType, Value};
use fpp_ast::{AstNode, DefArray};
use fpp_codegen::{Line, add_blank_prefix, line, lines};
use std::sync::Arc;

/// Writes the files of an array.
pub fn write(s: &mut CppWriterState, def: &DefArray) -> CppWriterResult {
    let used_symbols: Vec<Symbol> = UsedSymbols::shallow(s.a, def).into_iter().collect();
    let symbol_headers = s.write_include_directives(&used_symbols);
    let cpp_doc = ArrayCppWriter::new(s, def, symbol_headers).write();
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

struct ArrayCppWriter<'a> {
    s: &'a CppWriterState<'a>,
    def: &'a DefArray,
    symbol: Symbol,
    name: String,
    file_name: String,
    array_type: &'a ArrayType,
    elt_type: Arc<FppType>,
    elt_type_name: String,
    has_string_elt_type: bool,
    /// The C++ format string of an element.
    format_str: String,
    /// The include directives of the headers of the used symbols.
    symbol_headers: Vec<String>,
}

impl<'a> ArrayCppWriter<'a> {
    fn new(
        s: &'a CppWriterState<'a>,
        def: &'a DefArray,
        symbol_headers: Vec<String>,
    ) -> ArrayCppWriter<'a> {
        let symbol = symbol_of(s, def);
        let name = s.get_name(&symbol);
        let FppType::Array(array_type) = &*s.a.type_map[&def.id()] else {
            panic!("internal error: the type of an array definition is an array type")
        };
        let elt_type = array_type.anon_array.elt_type.clone();
        let format_str = match &array_type.format {
            Some(format) => format_cpp_writer::write(format, &elt_type),
            None => format_cpp_writer::write_field(&FormatReplacementKind::Default, &elt_type),
        };
        ArrayCppWriter {
            s,
            def,
            file_name: file_names::get_array(&name),
            symbol,
            name,
            array_type,
            elt_type_name: type_cpp_writer::get_name_with_string_type(
                s,
                &elt_type,
                "Fw::ExternalString",
            ),
            has_string_elt_type: is_string_type(&elt_type),
            elt_type,
            format_str,
            symbol_headers,
        }
    }

    fn write(&self) -> CppDoc {
        let include_guard = self
            .s
            .include_guard_from_qualified_name(&self.symbol, &self.file_name);
        cpp_writer::create_cpp_doc(
            &format!("{} array", self.name),
            &self.file_name,
            &include_guard,
            self.get_members(),
            self.s.tool_name.as_deref(),
        )
    }

    fn constructor_elt_type(&self) -> &'static str {
        if self.has_string_elt_type {
            "Fw::StringBase"
        } else {
            "ElementType"
        }
    }

    fn initializer_list_elt_type(&self) -> &'static str {
        if self.has_string_elt_type {
            "Fw::String"
        } else {
            "ElementType"
        }
    }

    /// The default value of the array.
    fn default_value(&self) -> Value {
        self.s.a.type_map[&self.def.id()]
            .default_value()
            .expect("internal error: an array type has a default value")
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
        let system_headers = vec![line(system_header_string("initializer_list"))];
        let mut user_headers: Vec<String> = [
            "Fw/FPrimeBasicTypes.hpp",
            "Fw/Types/ExternalString.hpp",
            "Fw/Types/Serializable.hpp",
            "Fw/Types/String.hpp",
        ]
        .iter()
        .map(|header| header_string(header))
        .collect();
        user_headers.extend(self.symbol_headers.iter().cloned());
        user_headers.sort();
        let mut content = add_blank_prefix(system_headers);
        content.extend(add_blank_prefix(
            user_headers.into_iter().map(line).collect(),
        ));
        lines_member(content, LinesOutput::Hpp)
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
        let mut members = self.get_type_members();
        members.extend(self.get_constant_members());
        members.extend(self.get_constructor_members());
        members.extend(self.get_operator_members());
        members.extend(self.get_public_function_members());
        if self.has_string_elt_type {
            members.extend(self.get_private_function_members());
        }
        members.extend(self.get_member_variable_members());
        members
    }

    fn get_type_members(&self) -> Vec<ClassMember> {
        let content = [
            write_access_tag("public"),
            write_banner_comment("Types"),
            lines(&format!(
                "
                |//! The element type
                |using ElementType = {};",
                self.elt_type_name
            )),
        ]
        .concat();
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }

    fn get_constant_members(&self) -> Vec<ClassMember> {
        let element_sizes = element_sizes(self.s, &self.elt_type, &self.elt_type_name);
        let array_size = self
            .array_type
            .anon_array
            .size
            .expect("internal error: the size of an array type is known");
        let constants = lines(&format!(
            "//! The size of the array
            |SIZE = {array_size},
            |{element_sizes}
            |//! The size of the serial representation
            |SERIALIZED_SIZE = SIZE * ELEMENT_SERIALIZED_SIZE"
        ));
        let content = [
            write_access_tag("public"),
            write_banner_comment("Constants"),
            add_blank_prefix(wrap_in_enum(constants)),
        ]
        .concat();
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }

    /// The call that points the string elements at their buffers.
    fn init_elements_call(&self) -> Vec<Line> {
        if self.has_string_elt_type {
            lines("this->initElements();")
        } else {
            Vec::new()
        }
    }

    /// Whether the default value of the array is the one that value
    /// initialization of the elements gives.
    fn default_element_initialization(&self) -> bool {
        let Value::Array(default) = self.default_value() else {
            panic!("internal error: the default value of an array type is an array value")
        };
        let elt_default = value_initialized(&self.elt_type);
        match (elt_default, default.anon_array.get(0)) {
            (Some(elt_default), Some(head)) => {
                value_cpp_writer::equal(head, &elt_default)
                    && value_cpp_writer::all_elements_equal(&default.anon_array)
            }
            _ => false,
        }
    }

    fn constructor(
        &self,
        comment: &str,
        params: Vec<Param>,
        initializers: &[&str],
        body: Vec<Line>,
    ) -> Constructor {
        Constructor {
            comment: Some(comment.to_string()),
            params,
            initializers: initializers.iter().map(|i| i.to_string()).collect(),
            body: [self.init_elements_call(), body].concat(),
            is_explicit: false,
            cpp_file_name_base: None,
        }
    }

    fn get_constructor_members(&self) -> Vec<ClassMember> {
        let name = &self.name;
        let default_value_body = if self.default_element_initialization() {
            Vec::new()
        } else {
            let value = value_cpp_writer::write(self.s, &self.default_value());
            lines(&format!("*this = {value};"))
        };
        let default_value_constructor = self.constructor(
            "Constructor (default value)",
            Vec::new(),
            &["Serializable()", "elements()"],
            default_value_body,
        );
        let single_element_constructor = Constructor {
            is_explicit: true,
            ..self.constructor(
                "Constructor (single element)",
                vec![param(
                    &format!("const {}&", self.constructor_elt_type()),
                    "e",
                    "The element",
                )],
                &["Serializable()"],
                if self.has_string_elt_type {
                    // String arrays have no operator= with the required type
                    index_iterator(lines("this->elements[index] = e;"))
                } else {
                    lines("*this = e;")
                },
            )
        };
        let primitive_array_constructor = self.constructor(
            "Constructor (primitive array)",
            vec![param("const ElementType", "(&a)[SIZE]", "The array")],
            &["Serializable()"],
            lines("*this = a;"),
        );
        let initializer_list_constructor = self.constructor(
            "Constructor (initializer list)",
            vec![self.initializer_list_param()],
            &["Serializable()"],
            lines("*this = il;"),
        );
        let copy_constructor = self.constructor(
            "Copy constructor",
            vec![param(&format!("const {name}&"), "obj", "The source object")],
            &["Serializable()"],
            lines("*this = obj;"),
        );
        let mut members = section_header("public", "Constructors");
        members.extend(
            [
                default_value_constructor,
                primitive_array_constructor,
                single_element_constructor,
                initializer_list_constructor,
                copy_constructor,
            ]
            .map(ClassMember::Constructor),
        );
        members
    }

    fn initializer_list_param(&self) -> Param {
        param(
            &format!(
                "const std::initializer_list<{}>&",
                self.initializer_list_elt_type()
            ),
            "il",
            "The initializer list",
        )
    }

    fn get_operator_members(&self) -> Vec<ClassMember> {
        let name = &self.name;
        let subscript_param = || param("const FwSizeType", "i", "The subscript index");
        let subscript_body = || {
            lines(
                "FW_ASSERT(i < SIZE, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(SIZE));
                |return this->elements[i];",
            )
        };
        let assignment = |comment: &str, param: Param, body: Vec<Line>| {
            function(
                comment,
                "operator=",
                vec![param],
                &format!("{name}&"),
                [body, lines("return *this;")].concat(),
            )
        };
        let other_object = || param(&format!("const {name}&"), "obj", "The other object");
        let functions = [
            Function {
                ret_type: Type {
                    hpp_type: "ElementType&".to_string(),
                    cpp_type: Some(format!("{name}::ElementType&")),
                },
                ..function(
                    "Subscript operator",
                    "operator[]",
                    vec![subscript_param()],
                    "",
                    subscript_body(),
                )
            },
            Function {
                ret_type: Type {
                    hpp_type: "const ElementType&".to_string(),
                    cpp_type: Some(format!("const {name}::ElementType&")),
                },
                is_const: true,
                ..function(
                    "Const subscript operator",
                    "operator[]",
                    vec![subscript_param()],
                    "",
                    subscript_body(),
                )
            },
            assignment(
                "Copy assignment operator (object)",
                param(&format!("const {name}&"), "obj", "The source object"),
                wrap_in_if(
                    "this != &obj",
                    index_iterator(lines("this->elements[index] = obj.elements[index];")),
                ),
            ),
            assignment(
                "Copy assignment operator (primitive array)",
                param("const ElementType", "(&a)[SIZE]", "The source array"),
                index_iterator(lines("this->elements[index] = a[index];")),
            ),
            assignment(
                "Copy assignment operator (initializer list)",
                self.initializer_list_param(),
                lines(
                    "// Check that the initializer has the expected size
                    |FW_ASSERT(il.size() == SIZE, static_cast<FwAssertArgType>(il.size()), static_cast<FwAssertArgType>(SIZE));
                    |FwSizeType i = 0;
                    |for (const auto& e : il) {
                    |  FW_ASSERT(i < SIZE, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(SIZE));
                    |  this->elements[i] = e;
                    |  i++;
                    |}",
                ),
            ),
            assignment(
                "Copy assignment operator (single element)",
                param("const ElementType&", "e", "The element"),
                index_iterator(lines("this->elements[index] = e;")),
            ),
            Function {
                is_const: true,
                ..function(
                    "Equality operator",
                    "operator==",
                    vec![other_object()],
                    "bool",
                    [
                        index_iterator(wrap_in_if(
                            "!((*this)[index] == obj[index])",
                            lines("return false;"),
                        )),
                        lines("return true;"),
                    ]
                    .concat(),
                )
            },
            Function {
                is_const: true,
                ..function(
                    "Inequality operator",
                    "operator!=",
                    vec![other_object()],
                    "bool",
                    lines("return !(*this == obj);"),
                )
            },
        ];
        let mut members = section_header("public", "Operators");
        members.extend(functions.map(ClassMember::Function));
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

    fn get_to_string_function(&self) -> Function {
        let format_loop = index_iterator(lines(&format!(
            "// Array data
            |Fw::String tmp;
            |{}
            |
            |if (index > 0) {{
            |  sb += \", \";
            |}}
            |sb += tmp;",
            fill_tmp_string(&self.elt_type, &self.format_str)
        )));
        let body = [
            lines(
                "// Clear the output string
                |sb = \"\";
                |
                |// Array prefix
                |sb += \"[ \";",
            ),
            vec![Line::blank()],
            format_loop,
            vec![Line::blank()],
            lines(
                "// Array suffix
                |sb += \" ]\";",
            ),
        ]
        .concat();
        Function {
            is_const: true,
            ..function(
                "Convert array to string",
                "toString",
                vec![param(
                    "Fw::StringBase&",
                    "sb",
                    "The StringBase object to hold the result",
                )],
                "void",
                body,
            )
        }
    }

    fn get_public_function_members(&self) -> Vec<ClassMember> {
        let serialized_size = match &*crate::cpp_writer_state::representation_type(&self.elt_type) {
            FppType::String(_) | FppType::Array(_) | FppType::Struct(_) | FppType::Vector(_) => [
                lines("FwSizeType size = 0;"),
                index_iterator(lines("size += this->elements[index].serializedSize();")),
                lines("return size;"),
            ]
            .concat(),
            _ => lines("return SERIALIZED_SIZE;"),
        };
        let serialization_body = |call: &str| {
            let mut loop_body = vec![line(format!(
                "status = buffer.{call}((*this)[index], mode);"
            ))];
            loop_body.extend(wrap_in_if(
                "status != Fw::FW_SERIALIZE_OK",
                lines("return status;"),
            ));
            [
                lines("Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;"),
                index_iterator(loop_body),
                lines("return status;"),
            ]
            .concat()
        };
        let functions = [
            Function {
                is_const: true,
                ..function(
                    "Serialization",
                    "serializeTo",
                    serial_buffer_params(),
                    "Fw::SerializeStatus",
                    serialization_body("serializeFrom"),
                )
            },
            function(
                "Deserialization",
                "deserializeFrom",
                serial_buffer_params(),
                "Fw::SerializeStatus",
                serialization_body("deserializeTo"),
            ),
            Function {
                is_const: true,
                ..function(
                    "Get the dynamic serialized size of the array",
                    "serializedSize",
                    Vec::new(),
                    "FwSizeType",
                    serialized_size,
                )
            },
        ];
        let mut members = section_header("public", "Public member functions");
        members.extend(functions.map(ClassMember::Function));
        members.extend(wrap_class_members_in_if_directive(
            "#if FW_SERIALIZABLE_TO_STRING",
            vec![ClassMember::Function(self.get_to_string_function())],
            LinesOutput::Both,
        ));
        members
    }

    fn get_private_function_members(&self) -> Vec<ClassMember> {
        let mut members = section_header("private", "Private member functions");
        members.push(ClassMember::Function(function(
            "Initialize elements",
            "initElements",
            Vec::new(),
            "void",
            index_iterator(lines(
                "this->elements[index].setBuffer(&this->buffers[index][0], sizeof this->buffers[index]);",
            )),
        )));
        members
    }

    fn get_member_variable_members(&self) -> Vec<ClassMember> {
        let mut content = write_banner_comment("Member variables");
        if self.has_string_elt_type {
            content.extend(add_blank_prefix(lines(
                "//! The char buffers
                |char buffers[SIZE][ELEMENT_BUFFER_SIZE];",
            )));
        }
        content.extend(add_blank_prefix(lines(
            "//! The array elements
            |ElementType elements[SIZE];",
        )));
        vec![
            lines_class_member(write_access_tag("private"), LinesOutput::Hpp),
            lines_class_member(content, LinesOutput::Hpp),
        ]
    }
}

/// The constants for the sizes of an element of an array or a vector.
pub(crate) fn element_sizes(
    s: &CppWriterState,
    elt_type: &Arc<FppType>,
    elt_type_name: &str,
) -> String {
    match &*crate::cpp_writer_state::representation_type(elt_type) {
            FppType::String(size) => format!(
                "//! The string size of each element
                |ELEMENT_STRING_SIZE = {},
                |//! The buffer size of each element
                |ELEMENT_BUFFER_SIZE = Fw::StringBase::BUFFER_SIZE(ELEMENT_STRING_SIZE),
                |//! The serialized size of each element
                |ELEMENT_SERIALIZED_SIZE = Fw::StringBase::STATIC_SERIALIZED_SIZE(ELEMENT_STRING_SIZE),",
                write_string_size(s, size)
            ),
            _ => format!(
                "//! The serialized size of each element
                |ELEMENT_SERIALIZED_SIZE = {},",
                write_static_serialized_size_expr(s, elt_type, elt_type_name)
            ),
    }
}

/// The statements that format the element at `index` of an array or a vector
/// into `tmp`.
pub(crate) fn fill_tmp_string(elt_type: &Arc<FppType>, format_str: &str) -> String {
    if is_string_type(elt_type) && format_str == "%s" {
        "tmp = this->elements[index];".to_string()
    } else if is_string_type(elt_type) {
        format!("tmp.format(\"{format_str}\", this->elements[index].toChar());")
    } else if is_primitive(elt_type) {
        let element = promote_f32_to_f64(elt_type, "this->elements[index]");
        format!("tmp.format(\"{format_str}\", {element});")
    } else if format_str == "%s" {
        "this->elements[index].toString(tmp);".to_string()
    } else {
        // As in the reference, the format of the array is not applied to
        // an element that is not a string or a primitive value
        "this->elements[index].toString(tmp);
        |tmp.format(\"%s\", tmp.toChar());"
            .to_string()
    }
}

/// An access tag in the hpp file and a banner comment in both files.
pub(crate) fn section_header(access_tag: &str, comment: &str) -> Vec<ClassMember> {
    vec![
        lines_class_member(write_access_tag(access_tag), LinesOutput::Hpp),
        lines_class_member(write_banner_comment(comment), LinesOutput::Both),
    ]
}

/// A parameter with a comment.
pub(crate) fn param(type_name: &str, name: &str, comment: &str) -> Param {
    Param::new(Type::new(type_name), name).with_comment(comment)
}

/// A for loop over the indices of the array.
fn index_iterator(body: Vec<Line>) -> Vec<Line> {
    wrap_in_for_loop("FwSizeType index = 0", "index < SIZE", "index++", body)
}

#[cfg(test)]
mod tests {
    use crate::test_support::{assert_has_lines, generate};

    #[test]
    fn a_uniform_default_value_is_written_once() {
        let files = generate("array A = [3] U32 default [1, 1, 1]");
        assert_has_lines(&files["AArrayAc.cpp"], "*this = A(1);");
    }

    #[test]
    fn a_default_value_with_different_elements_is_written_in_full() {
        let files = generate("array B = [3] U32 default [1, 2, 1]");
        assert_has_lines(&files["BArrayAc.cpp"], "*this = B({1, 2, 1});");
    }

    #[test]
    fn the_sizes_follow_the_element_type() {
        let files = generate("array A = [3] U32");
        assert_has_lines(
            &files["AArrayAc.hpp"],
            "SIZE = 3,
             //! The serialized size of each element
             ELEMENT_SERIALIZED_SIZE = sizeof(U32),",
        );
    }

    #[test]
    fn a_string_element_has_the_size_as_written_in_the_model() {
        let files = generate(
            "type FwSizeStoreType = U16
             enum E { A = 1, B = 2 }
             array S = [2] string size E.B",
        );
        let hpp = &files["SArrayAc.hpp"];
        assert_has_lines(hpp, "using ElementType = Fw::ExternalString;");
        assert_has_lines(hpp, "ELEMENT_STRING_SIZE = E::B,");
        assert_has_lines(
            hpp,
            "ELEMENT_BUFFER_SIZE = Fw::StringBase::BUFFER_SIZE(ELEMENT_STRING_SIZE),",
        );
        assert_has_lines(hpp, "char buffers[SIZE][ELEMENT_BUFFER_SIZE];");
    }
}
