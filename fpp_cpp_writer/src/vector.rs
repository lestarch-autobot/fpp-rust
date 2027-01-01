//! C++ for vectors, after `VectorCppWriter.scala` of the nasa/fpp branch
//! `vector-types-codegen` (docs/V4.md): the pinned reference has no vectors.

use crate::annotation_cpp_writer;
use crate::array::{element_sizes, fill_tmp_string, param, section_header};
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::hpp_writer::write_access_tag;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{
    Class, ClassMember, Constructor, CppDoc, Function, LinesOutput, Member, Param, Type,
};
use crate::cpp_writer::{self, CppWriterResult, header_line, system_header_string};
use crate::cpp_writer_state::{CppWriterState, header_string, is_string_type};
use crate::utils::{
    function, lines_class_member, lines_member, serial_buffer_params,
    wrap_class_members_in_if_directive, wrap_in_enum, wrap_in_for_loop, wrap_in_if,
    wrap_in_namespaces, write_ostream_operator, write_static_serialized_size_expr,
};
use crate::{format_cpp_writer, type_cpp_writer, value_cpp_writer};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::{FormatReplacementKind, Symbol, Type as FppType, Value, VectorType};
use fpp_ast::{AstNode, DefVector};
use fpp_codegen::{Line, add_blank_prefix, line, lines};

/// Writes the files of a vector.
pub fn write(s: &mut CppWriterState, def: &DefVector) -> CppWriterResult {
    let used_symbols: Vec<Symbol> = UsedSymbols::shallow(s.a, def).into_iter().collect();
    let symbol_headers = s.write_include_directives(&used_symbols);
    let cpp_doc = VectorCppWriter::new(s, def, symbol_headers).write();
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

struct VectorCppWriter<'a> {
    s: &'a CppWriterState<'a>,
    def: &'a DefVector,
    symbol: Symbol,
    name: String,
    file_name: String,
    vector_type: &'a VectorType,
    elt_type_name: String,
    /// The C++ type of the length in the serial representation.
    length_type_name: String,
    /// The C++ expression for the serialized size of the length.
    length_size: String,
    has_string_elt_type: bool,
    /// The C++ format string of an element.
    format_str: String,
    /// The include directives of the headers of the used symbols.
    symbol_headers: Vec<String>,
}

impl<'a> VectorCppWriter<'a> {
    fn new(
        s: &'a CppWriterState<'a>,
        def: &'a DefVector,
        symbol_headers: Vec<String>,
    ) -> VectorCppWriter<'a> {
        let symbol = symbol_of(s, def);
        let name = s.get_name(&symbol);
        let FppType::Vector(vector_type) = &*s.a.type_map[&def.id()] else {
            panic!("internal error: the type of a vector definition is a vector type")
        };
        let elt_type = vector_type.elt_type();
        let length_type = (vector_type.length_type(s.a))
            .expect("internal error: the analysis requires the length representation type");
        let length_type_name = type_cpp_writer::get_name(s, &length_type);
        VectorCppWriter {
            s,
            def,
            file_name: file_names::get_vector(&name),
            symbol,
            name,
            vector_type,
            elt_type_name: type_cpp_writer::get_name_with_string_type(
                s,
                elt_type,
                "Fw::ExternalString",
            ),
            length_size: write_static_serialized_size_expr(s, &length_type, &length_type_name),
            length_type_name,
            has_string_elt_type: is_string_type(elt_type),
            format_str: match &vector_type.format {
                Some(format) => format_cpp_writer::write(format, elt_type),
                None => format_cpp_writer::write_field(&FormatReplacementKind::Default, elt_type),
            },
            symbol_headers,
        }
    }

    fn write(&self) -> CppDoc {
        let include_guard = self
            .s
            .include_guard_from_qualified_name(&self.symbol, &self.file_name);
        cpp_writer::create_cpp_doc(
            &format!("{} vector", self.name),
            &self.file_name,
            &include_guard,
            self.get_members(),
            self.s.tool_name.as_deref(),
        )
    }

    /// The type of an element that a function takes or gives.
    fn param_elt_type(&self) -> &'static str {
        if self.has_string_elt_type {
            "Fw::StringBase"
        } else {
            "ElementType"
        }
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
            "Fw/Types/SuccessEnumAc.hpp",
        ]
        .iter()
        .map(|header| header_string(header))
        .collect();
        user_headers.extend(self.symbol_headers.iter().cloned());
        user_headers.sort();
        user_headers.dedup();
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
        let capacity = (self.vector_type.max_size)
            .expect("internal error: the maximum size of a vector type is known");
        let constants = lines(&format!(
            "//! The maximum size of the vector
            |CAPACITY = {capacity},
            |{}
            |//! The serialized size of the length prefix
            |SIZE_PREFIX_SERIALIZED_SIZE = {},
            |//! The maximum size of the serial representation
            |SERIALIZED_SIZE = SIZE_PREFIX_SERIALIZED_SIZE + CAPACITY * ELEMENT_SERIALIZED_SIZE",
            element_sizes(self.s, self.vector_type.elt_type(), &self.elt_type_name),
            self.length_size,
        ));
        let content = [
            write_access_tag("public"),
            write_banner_comment("Constants"),
            add_blank_prefix(wrap_in_enum(constants)),
        ]
        .concat();
        vec![lines_class_member(content, LinesOutput::Hpp)]
    }

    fn constructor(&self, comment: &str, params: Vec<Param>, body: Vec<Line>) -> ClassMember {
        // The string elements point at their buffers
        let init_elements = match self.has_string_elt_type {
            true => lines("this->initElements();"),
            false => Vec::new(),
        };
        ClassMember::Constructor(Constructor {
            comment: Some(comment.to_string()),
            params,
            initializers: ["Serializable()", "elements()", "length(0)"]
                .map(str::to_string)
                .into(),
            body: [init_elements, body].concat(),
            is_explicit: false,
            cpp_file_name_base: None,
        })
    }

    fn get_constructor_members(&self) -> Vec<ClassMember> {
        let default = (self.vector_type.default.as_ref())
            .expect("internal error: a vector type has a default value");
        let default_value_body = match default.elements.is_empty() {
            true => Vec::new(),
            false => {
                let value = value_cpp_writer::write(self.s, &Value::Vector(default.clone()));
                lines(&format!("*this = {value};"))
            }
        };
        let mut members = section_header("public", "Constructors");
        members.extend([
            self.constructor(
                "Constructor (default value)",
                Vec::new(),
                default_value_body,
            ),
            self.constructor(
                "Constructor (initializer list)",
                vec![self.initializer_list_param()],
                lines("*this = il;"),
            ),
            self.constructor(
                "Copy constructor",
                vec![self.object_param("The source object")],
                lines("*this = obj;"),
            ),
        ]);
        members
    }

    fn object_param(&self, comment: &str) -> Param {
        param(&format!("const {}&", self.name), "obj", comment)
    }

    fn initializer_list_param(&self) -> Param {
        let elt_type = match self.has_string_elt_type {
            true => "Fw::String",
            false => "ElementType",
        };
        param(
            &format!("const std::initializer_list<{elt_type}>&"),
            "il",
            "The initializer list",
        )
    }

    fn get_operator_members(&self) -> Vec<ClassMember> {
        let name = &self.name;
        let subscript = |comment: &str, qualifier: &str| {
            Function {
            ret_type: Type {
                hpp_type: format!("{qualifier}ElementType&"),
                cpp_type: Some(format!("{qualifier}{name}::ElementType&")),
            },
            is_const: !qualifier.is_empty(),
            ..function(
                comment,
                "operator[]",
                vec![param("const FwSizeType", "i", "The subscript index")],
                "",
                lines(
                    "FW_ASSERT(i < this->length, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(this->length));
                    |return this->elements[i];",
                ),
            )
        }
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
        let comparison = |comment: &str, operator: &str, body: Vec<Line>| Function {
            is_const: true,
            ..function(
                comment,
                operator,
                vec![self.object_param("The other object")],
                "bool",
                body,
            )
        };
        let functions = [
            subscript("Subscript operator", ""),
            subscript("Const subscript operator", "const "),
            assignment(
                "Copy assignment operator (object)",
                self.object_param("The source object"),
                wrap_in_if(
                    "this != &obj",
                    [
                        lines("this->length = obj.length;"),
                        length_iterator(lines("this->elements[index] = obj.elements[index];")),
                    ]
                    .concat(),
                ),
            ),
            assignment(
                "Copy assignment operator (initializer list)",
                self.initializer_list_param(),
                lines(
                    "// Check that the initializer does not exceed the capacity
                    |FW_ASSERT(il.size() <= CAPACITY, static_cast<FwAssertArgType>(il.size()), static_cast<FwAssertArgType>(CAPACITY));
                    |this->length = static_cast<FwSizeType>(il.size());
                    |FwSizeType i = 0;
                    |for (const auto& e : il) {
                    |  this->elements[i] = e;
                    |  i++;
                    |}",
                ),
            ),
            comparison(
                "Equality operator",
                "operator==",
                [
                    wrap_in_if("this->length != obj.length", lines("return false;")),
                    length_iterator(wrap_in_if(
                        "!((*this)[index] == obj[index])",
                        lines("return false;"),
                    )),
                    lines("return true;"),
                ]
                .concat(),
            ),
            comparison(
                "Inequality operator",
                "operator!=",
                lines("return !(*this == obj);"),
            ),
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
        let format_loop = length_iterator(lines(&format!(
            "// Vector data
            |Fw::String tmp;
            |{}
            |
            |if (index > 0) {{
            |  sb += \", \";
            |}}
            |sb += tmp;",
            fill_tmp_string(self.vector_type.elt_type(), &self.format_str)
        )));
        let body = [
            lines(
                "// Clear the output string
                |sb = \"\";
                |
                |// Vector prefix
                |sb += \"[ \";",
            ),
            vec![Line::blank()],
            format_loop,
            vec![Line::blank()],
            lines(
                "// Vector suffix
                |sb += \" ]\";",
            ),
        ]
        .concat();
        Function {
            is_const: true,
            ..function(
                "Convert vector to string",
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

    fn get_length_functions(&self) -> [Function; 4] {
        let elt_type = self.param_elt_type();
        [
            Function {
                is_const: true,
                ..function(
                    "Get the current length of the vector",
                    "getLength",
                    Vec::new(),
                    "FwSizeType",
                    lines("return this->length;"),
                )
            },
            function(
                "Set the current length of the vector",
                "setLength",
                vec![param("const FwSizeType", "len", "The length")],
                "void",
                lines(
                    "FW_ASSERT(len <= CAPACITY, static_cast<FwAssertArgType>(len), static_cast<FwAssertArgType>(CAPACITY));
                    |this->length = len;",
                ),
            ),
            function(
                "Push an element onto the end of the vector",
                "push",
                vec![param(&format!("const {elt_type}&"), "e", "The element to push")],
                "Fw::Success",
                [
                    wrap_in_if(
                        "this->length >= CAPACITY",
                        lines("return Fw::Success::FAILURE;"),
                    ),
                    lines(
                        "this->elements[this->length] = e;
                        |this->length++;
                        |return Fw::Success::SUCCESS;",
                    ),
                ]
                .concat(),
            ),
            function(
                "Pop the last element off the vector",
                "pop",
                vec![param(&format!("{elt_type}&"), "e", "The popped element")],
                "Fw::Success",
                [
                    wrap_in_if("this->length == 0", lines("return Fw::Success::FAILURE;")),
                    lines(
                        "this->length--;
                        |e = this->elements[this->length];
                        |return Fw::Success::SUCCESS;",
                    ),
                ]
                .concat(),
            ),
        ]
    }

    fn get_serial_functions(&self) -> [Function; 3] {
        let length_type = &self.length_type_name;
        let checked = |statement: &str| {
            let mut checked = vec![line(statement)];
            checked.extend(wrap_in_if(
                "status != Fw::FW_SERIALIZE_OK",
                lines("return status;"),
            ));
            checked
        };
        let serialized_size =
            match &*crate::cpp_writer_state::representation_type(self.vector_type.elt_type()) {
                FppType::String(_)
                | FppType::Array(_)
                | FppType::Struct(_)
                | FppType::Vector(_) => [
                    lines("FwSizeType size = SIZE_PREFIX_SERIALIZED_SIZE;"),
                    length_iterator(lines("size += this->elements[index].serializedSize();")),
                    lines("return size;"),
                ]
                .concat(),
                _ => lines(
                    "return SIZE_PREFIX_SERIALIZED_SIZE + this->length * ELEMENT_SERIALIZED_SIZE;",
                ),
            };
        [
            Function {
                is_const: true,
                ..function(
                    "Serialization",
                    "serializeTo",
                    serial_buffer_params(),
                    "Fw::SerializeStatus",
                    [
                        lines(
                            "Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
                            |// Serialize the length as a prefix",
                        ),
                        checked(&format!(
                            "status = buffer.serializeFrom(static_cast<{length_type}>(this->length), mode);"
                        )),
                        length_iterator(checked(
                            "status = buffer.serializeFrom((*this)[index], mode);",
                        )),
                        lines("return status;"),
                    ]
                    .concat(),
                )
            },
            function(
                "Deserialization",
                "deserializeFrom",
                serial_buffer_params(),
                "Fw::SerializeStatus",
                [
                    lines(&format!(
                        "Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
                        |// Deserialize the length prefix
                        |{length_type} storedLength = 0;"
                    )),
                    checked("status = buffer.deserializeTo(storedLength, mode);"),
                    wrap_in_if(
                        "static_cast<FwSizeType>(storedLength) > static_cast<FwSizeType>(CAPACITY)",
                        lines("return Fw::FW_DESERIALIZE_SIZE_MISMATCH;"),
                    ),
                    lines("this->length = static_cast<FwSizeType>(storedLength);"),
                    length_iterator(checked(
                        "status = buffer.deserializeTo((*this)[index], mode);",
                    )),
                    lines("return status;"),
                ]
                .concat(),
            ),
            Function {
                is_const: true,
                ..function(
                    "Get the dynamic serialized size of the vector",
                    "serializedSize",
                    Vec::new(),
                    "FwSizeType",
                    serialized_size,
                )
            },
        ]
    }

    fn get_public_function_members(&self) -> Vec<ClassMember> {
        let mut members = section_header("public", "Public member functions");
        members.extend(self.get_length_functions().map(ClassMember::Function));
        members.extend(self.get_serial_functions().map(ClassMember::Function));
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
            wrap_in_for_loop(
                "FwSizeType index = 0",
                "index < CAPACITY",
                "index++",
                lines(
                    "this->elements[index].setBuffer(&this->buffers[index][0], sizeof this->buffers[index]);",
                ),
            ),
        )));
        members
    }

    fn get_member_variable_members(&self) -> Vec<ClassMember> {
        let mut content = write_banner_comment("Member variables");
        if self.has_string_elt_type {
            content.extend(add_blank_prefix(lines(
                "//! The char buffers
                |char buffers[CAPACITY][ELEMENT_BUFFER_SIZE];",
            )));
        }
        content.extend(add_blank_prefix(lines(
            "//! The vector elements
            |ElementType elements[CAPACITY];",
        )));
        content.extend(add_blank_prefix(lines(
            "//! The current length of the vector
            |FwSizeType length;",
        )));
        vec![
            lines_class_member(write_access_tag("private"), LinesOutput::Hpp),
            lines_class_member(content, LinesOutput::Hpp),
        ]
    }
}

/// A for loop over the elements that the vector has.
fn length_iterator(body: Vec<Line>) -> Vec<Line> {
    wrap_in_for_loop(
        "FwSizeType index = 0",
        "index < this->length",
        "index++",
        body,
    )
}
