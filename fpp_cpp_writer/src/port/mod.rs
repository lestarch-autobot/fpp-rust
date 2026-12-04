//! C++ for ports (`PortCppWriter/*.scala`).
//!
//! A port has an input port class and an output port class. A port without
//! a return type can also be serialized: it has a buffer class and, if it
//! has parameters, a serializer class.

mod input_port_class_writer;
mod output_port_class_writer;
mod port_buffer_class_writer;
mod port_cpp_writer_utils;
mod port_serializer_class_writer;

pub use port_cpp_writer_utils::{
    get_input_port_class_name, get_output_port_class_name, get_param_names_with_prefix,
    get_port_buffer_name, get_port_serializer_name, get_serializer_param_names, write_param_names,
    write_param_names_with_prefix,
};

use crate::cpp_doc::{CppDoc, LinesOutput, Member};
use crate::cpp_writer::{self, CppWriterResult, header_line};
use crate::cpp_writer_state::{CppWriterState, header_string};
use crate::utils::{lines_member, wrap_in_namespaces, wrap_members_in_if_directive};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::Symbol;
use fpp_ast::DefPort;
use fpp_codegen::{Line, line, lines};
use port_cpp_writer_utils::PortCppWriterUtils;

/// Writes the files of a port.
pub fn write(s: &mut CppWriterState, def: &DefPort) -> CppWriterResult {
    let used_symbols: Vec<Symbol> = UsedSymbols::shallow(s.a, def).into_iter().collect();
    let symbol_headers = s.write_include_directives(&used_symbols);
    let utils = PortCppWriterUtils::new(s, def);
    let include_guard =
        s.include_guard_from_qualified_name(&utils.port_symbol, &utils.port_file_name);
    let cpp_doc: CppDoc = cpp_writer::create_cpp_doc(
        &format!("{} port", utils.port_name),
        &utils.port_file_name,
        &include_guard,
        get_members(&utils, symbol_headers),
        s.tool_name.as_deref(),
    );
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

fn get_classes(u: &PortCppWriterUtils) -> Vec<Member> {
    let mut classes = Vec::new();
    if u.needs_serialization() {
        classes.push(Member::Class(port_buffer_class_writer::write(u)));
        if u.has_params() {
            classes.push(Member::Class(port_serializer_class_writer::write(u)));
        }
    }
    classes.extend(wrap_members_in_if_directive(
        "#if !FW_DIRECT_PORT_CALLS",
        vec![
            Member::Class(input_port_class_writer::write(u)),
            Member::Class(output_port_class_writer::write(u)),
        ],
        LinesOutput::Both,
    ));
    classes
}

fn get_members(u: &PortCppWriterUtils, symbol_headers: Vec<String>) -> Vec<Member> {
    let namespaces = u.s.get_namespace_ident_list(&u.port_symbol);
    let mut members = vec![get_hpp_includes(u, symbol_headers), get_cpp_includes(u)];
    members.extend(wrap_in_namespaces(&namespaces, get_classes(u)));
    members
}

fn get_hpp_includes(u: &PortCppWriterUtils, symbol_headers: Vec<String>) -> Member {
    let mut unconditional = vec![header_string("Fw/FPrimeBasicTypes.hpp")];
    if u.has_string_params {
        unconditional.push(header_string("Fw/Types/ExternalString.hpp"));
    }
    if u.needs_serialization() {
        unconditional.push(header_string("Fw/Types/Serializable.hpp"));
    }
    if u.has_string_return_type {
        unconditional.push(header_string("Fw/Types/String.hpp"));
    }
    unconditional.extend(symbol_headers);
    unconditional.sort();
    let mut content = vec![Line::blank()];
    content.extend(unconditional.into_iter().map(line));
    content.extend(lines("#if !FW_DIRECT_PORT_CALLS"));
    content.extend(
        [
            "Fw/Comp/PassiveComponentBase.hpp",
            "Fw/Port/InputPortBase.hpp",
            "Fw/Port/OutputPortBase.hpp",
        ]
        .iter()
        .map(|header| header_line(header)),
    );
    content.extend(lines("#endif"));
    lines_member(content, LinesOutput::Hpp)
}

fn get_cpp_includes(u: &PortCppWriterUtils) -> Member {
    let mut headers = [
        "Fw/Types/Assert.hpp".to_string(),
        u.s.get_include_path(&u.port_symbol, &u.port_file_name),
    ];
    headers.sort();
    let mut content = vec![Line::blank()];
    content.extend(headers.iter().map(|header| header_line(header)));
    lines_member(content, LinesOutput::Cpp)
}

#[cfg(test)]
mod tests {
    use crate::test_support::{assert_has_lines, generate};

    const MODEL: &str = "type FwSizeStoreType = U16
        port P(a: string size 3, ref b: U32)
        port R(a: U8) -> U32";

    #[test]
    fn a_string_parameter_is_serialized_with_its_size() {
        let files = generate(MODEL);
        assert_has_lines(
            &files["PPortAc.hpp"],
            "Fw::StringBase::STATIC_SERIALIZED_SIZE(3) +\nsizeof(U32);",
        );
        assert_has_lines(
            &files["PPortAc.hpp"],
            "char m___fprime_ac_a_buffer[Fw::StringBase::BUFFER_SIZE(3)];",
        );
    }

    #[test]
    fn a_port_with_a_return_type_is_not_serialized() {
        let files = generate(MODEL);
        assert!(!files["RPortAc.hpp"].contains("SERIALIZED_SIZE"));
        assert_has_lines(&files["RPortAc.hpp"], "typedef U32 (*CompFuncPtr)(");
    }
}
