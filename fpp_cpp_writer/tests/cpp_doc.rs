//! The hpp and cpp files of a small C++ document. The golden files were
//! reviewed against the layout rules of the Scala `CppDocHppWriter` and
//! `CppDocCppWriter`; byte identity with the reference is established by the
//! conformance suites of the generators built on this layer.

use fpp_codegen::{Line, line, write_lines};
use fpp_cpp_writer::cpp_doc::{
    Class, ClassMember, Constructor, CppDoc, Destructor, Function, HppFile, LinesOutput, Member,
    Namespace, Param, SvQualifier, Type, cpp_writer, hpp_writer,
};
use fpp_cpp_writer::utils::{add_access_tag_and_comment, lines_member, write_ostream_operator};

fn text(lines: &[Line]) -> String {
    let mut out = Vec::new();
    write_lines(&mut out, lines).unwrap();
    String::from_utf8(out).unwrap()
}

fn document() -> CppDoc {
    let constructor = ClassMember::Constructor(Constructor {
        comment: Some("Constructor".to_string()),
        params: vec![
            Param::new(Type::new("U32"), "a").with_comment("The a value"),
            Param {
                default: Some("0".to_string()),
                ..Param::new(Type::with_cpp_type("T", "C::T"), "b")
            },
        ],
        initializers: vec!["m_a(a)".to_string(), "m_b(b)".to_string()],
        body: Vec::new(),
        is_explicit: false,
        cpp_file_name_base: None,
    });
    let destructor = ClassMember::Destructor(Destructor {
        comment: Some("Destructor".to_string()),
        body: Vec::new(),
        is_virtual: true,
        cpp_file_name_base: None,
    });
    let get = ClassMember::Function(Function {
        comment: Some("Get a".to_string()),
        name: "get".to_string(),
        params: Vec::new(),
        ret_type: Type::new("U32"),
        body: vec![line("return this->m_a;")],
        sv_qualifier: SvQualifier::NonSv,
        is_const: true,
        cpp_file_name_base: None,
    });
    let pure = ClassMember::Function(Function {
        comment: None,
        name: "handler".to_string(),
        params: vec![Param::new(Type::new("U8"), "x")],
        ret_type: Type::new("void"),
        body: Vec::new(),
        sv_qualifier: SvQualifier::PureVirtual,
        is_const: false,
        cpp_file_name_base: None,
    });
    let mut members = add_access_tag_and_comment(
        "public",
        "Public member functions",
        vec![constructor, destructor, get, pure],
        LinesOutput::Both,
        None,
    );
    members.extend(write_ostream_operator("C", vec![line("return os;")]));
    let class = Member::Class(Class {
        comment: Some("A class".to_string()),
        name: "C".to_string(),
        superclass_decls: Some("public Base".to_string()),
        members,
        is_final: false,
    });
    CppDoc {
        description: "C class".to_string(),
        hpp_file: HppFile {
            name: "C.hpp".to_string(),
            include_guard: "M_C_HPP".to_string(),
        },
        cpp_file_name: "C.cpp".to_string(),
        members: vec![
            lines_member(
                vec![Line::blank(), line("#include \"Base.hpp\"")],
                LinesOutput::Hpp,
            ),
            lines_member(
                vec![Line::blank(), line("#include \"C.hpp\"")],
                LinesOutput::Cpp,
            ),
            Member::Namespace(Namespace {
                name: "M".to_string(),
                members: vec![class],
            }),
        ],
        tool_name: Some("fpp-to-cpp".to_string()),
        file_banner: None,
    }
}

#[test]
fn hpp_file() {
    let expected = include_str!("cpp_doc/C.hpp");
    assert_eq!(text(&hpp_writer::write(&document())), expected);
}

#[test]
fn cpp_file() {
    let expected = include_str!("cpp_doc/C.cpp");
    assert_eq!(text(&cpp_writer::write(&document(), None)), expected);
}
