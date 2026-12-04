//! Writes C++ for component test harness implementation classes
//! (`ComponentTestImplWriter.scala`).

use super::utils::*;
use crate::component::utils::*;
use crate::compute_cpp_files::file_names;
use crate::cpp_doc::{Class, ClassMember, CppDoc, Function, Lines, LinesOutput, Member};
use crate::cpp_writer::{self, header_line};
use crate::utils::{
    add_access_tag_and_comment, lines_class_member, lines_member, wrap_in_for_loop,
    wrap_in_namespaces,
};
use fpp_analysis::semantics::{Direction, PortInstance};
use fpp_codegen::{Line, add_blank_prefix, intersperse_blank_lines, line, lines};

fn file_name(c: &ComponentCppWriterUtils) -> String {
    file_names::get_component_test_impl(&c.component_name)
}

/// The base name of the cpp file with the test helpers.
pub fn helper_file_name(c: &ComponentCppWriterUtils) -> String {
    file_names::get_component_test_helper(&c.component_name)
}

/// The document of the test implementation of a component.
pub fn write(c: &ComponentCppWriterUtils) -> CppDoc {
    let file_name = file_name(c);
    let include_guard =
        c.s.include_guard_from_qualified_name(&c.component_symbol, &file_name);
    cpp_writer::create_cpp_doc(
        &format!(
            "{} component test harness implementation class",
            c.component_name
        ),
        &file_name,
        &include_guard,
        get_members(c),
        c.s.tool_name.as_deref(),
    )
}

fn get_members(c: &ComponentCppWriterUtils) -> Vec<Member> {
    let cls = Member::Class(Class {
        comment: None,
        name: test_impl_class_name(c),
        superclass_decls: Some(format!("public {}", gtest_class_name(c))),
        members: get_class_members(c),
        is_final: true,
    });
    let mut members = vec![get_hpp_includes(c)];
    members.extend(get_cpp_includes(c));
    members.extend(wrap_in_namespaces(
        &c.component_namespace_ident_list,
        vec![cls],
    ));
    members
}

fn get_hpp_includes(c: &ComponentCppWriterUtils) -> Member {
    let headers = [
        file_names::get_component_gtest_base(&c.component_name),
        file_names::get_component_impl(&c.component_name),
    ]
    .iter()
    .map(|name| header_line(&c.s.get_include_path(&c.component_symbol, name)))
    .collect();
    lines_member(add_blank_prefix(headers), LinesOutput::Hpp)
}

fn get_cpp_includes(c: &ComponentCppWriterUtils) -> Vec<Member> {
    let header_lines = add_blank_prefix(vec![header_line(&format!("{}.hpp", file_name(c)))]);
    vec![
        lines_member(header_lines.clone(), LinesOutput::Cpp),
        Member::Lines(Lines {
            content: header_lines,
            output: LinesOutput::Cpp,
            cpp_file_name_base: Some(helper_file_name(c)),
        }),
    ]
}

fn get_class_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_constant_members(c),
        get_constructor_members(c),
        get_test_members(),
        get_helpers(c),
        get_variable_members(c),
    ]
    .concat()
}

fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut content = vec![Line::blank()];
    content.extend(lines(&format!(
        "// Maximum size of histories storing events, telemetry, and port outputs
        |static const FwSizeType {HISTORY_SIZE_CONSTANT_NAME} = 10;
        |
        |// Instance ID supplied to the component instance under test
        |static const FwEnumStoreType {ID_CONSTANT_NAME} = 0;
        |"
    )));
    if !c.is_passive() {
        content.extend(lines(&format!(
            "
            |// Queue depth supplied to the component instance under test
            |static const FwSizeType {QUEUE_DEPTH_CONSTANT_NAME} = 10;
            |"
        )));
    }
    add_access_tag_and_comment(
        "public",
        "Constants",
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}

fn get_constructor_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let test_impl_class_name = test_impl_class_name(c);
    let mut body = lines(
        "this->initComponents();
        |this->connectPorts();
        |",
    );
    if c.has_external_parameters() {
        body.push(line(
            "this->component.registerExternalParameters(&this->paramTesterDelegate);",
        ));
    }
    add_access_tag_and_comment(
        "public",
        "Construction and destruction",
        vec![
            constructor_class_member(
                Some(format!("Construct object {test_impl_class_name}")),
                vec![],
                vec![
                    format!(
                        "{}(\"{test_impl_class_name}\", {test_impl_class_name}::MAX_HISTORY_SIZE)",
                        gtest_class_name(c)
                    ),
                    format!("component(\"{}\")", c.component_impl_class_name()),
                ],
                body,
            ),
            destructor_class_member(
                Some(format!("Destroy object {test_impl_class_name}")),
                lines("this->component.deinit();"),
                false,
            ),
        ],
        LinesOutput::Both,
        None,
    )
}

fn get_test_members() -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        "Tests",
        vec![function("To do", "toDo", vec![], "void", lines("// TODO"))],
        LinesOutput::Both,
        None,
    )
}

fn write_connection(p: &PortInstance, port_num: &str) -> Vec<Line> {
    let name = p.get_unqualified_name();
    match p.get_direction() {
        Some(Direction::Input) => lines(&format!(
            "this->{}(
            |  {port_num},
            |  this->component.{}({port_num})
            |);
            |",
            to_port_connector_name(name),
            input_port_getter_name(name)
        )),
        _ => lines(&format!(
            "this->component.{}(
            |  {port_num},
            |  this->{}({port_num})
            |);
            |",
            output_port_connector_name(name),
            from_port_getter_name(name)
        )),
    }
}

fn write_connection_array(p: &PortInstance) -> Vec<Line> {
    add_blank_prefix(match p.get_array_size() {
        1 => write_connection(p, "0"),
        size => wrap_in_for_loop(
            "FwIndexType i = 0",
            &format!("i < {size}"),
            "i++",
            write_connection(p, "i"),
        ),
    })
}

fn write_connections(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<Line> {
    let connections: Vec<Line> = ports
        .iter()
        .filter(|p| port_instance_is_used(c, p))
        .flat_map(|p| add_guard_for_port(p, write_connection_array(p)))
        .collect();
    let comment = line(format!(
        "// Connect {} {} ports",
        get_port_list_type_string(ports),
        get_port_list_direction_string(ports)
    ));
    Line::add_prefix_line(comment, connections)
}

fn helper_function(
    c: &ComponentCppWriterUtils,
    comment: &str,
    name: &str,
    body: Vec<Line>,
) -> ClassMember {
    match function(comment, name, vec![], "void", body) {
        ClassMember::Function(f) => ClassMember::Function(Function {
            cpp_file_name_base: Some(helper_file_name(c)),
            ..f
        }),
        member => member,
    }
}

fn get_helpers(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let test_impl_class_name = test_impl_class_name(c);
    let mut init_args = vec![];
    if !c.is_passive() {
        init_args.push(format!(
            "{test_impl_class_name}::{QUEUE_DEPTH_CONSTANT_NAME}"
        ));
    }
    init_args.push(format!("{test_impl_class_name}::{ID_CONSTANT_NAME}"));
    let init_args = init_args.join(", ");
    add_access_tag_and_comment(
        "private",
        "Helper functions",
        vec![
            helper_function(
                c,
                "Connect ports",
                "connectPorts",
                intersperse_blank_lines(vec![
                    write_connections(c, &c.special_input_ports),
                    write_connections(c, &c.special_output_ports),
                    write_connections(c, &c.typed_input_ports),
                    write_connections(c, &c.typed_output_ports),
                    write_connections(c, &c.serial_input_ports),
                    write_connections(c, &c.serial_output_ports),
                ]),
            ),
            helper_function(
                c,
                "Initialize components",
                "initComponents",
                lines(&format!(
                    "this->init();
                    |this->component.init({init_args});
                    |"
                )),
            ),
        ],
        LinesOutput::Both,
        Some(&helper_file_name(c)),
    )
}

fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut content = vec![Line::blank()];
    content.extend(lines(&format!(
        "//! The component under test
        |{} component;
        |",
        c.component_impl_class_name()
    )));
    add_access_tag_and_comment(
        "private",
        "Member variables",
        vec![lines_class_member(content, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}
