//! Writes C++ for the main function of a component test
//! (`ComponentTestMainWriter.scala`).

use super::utils::test_impl_class_name;
use crate::component::utils::ComponentCppWriterUtils;
use crate::compute_cpp_files::file_names;
use crate::cpp_doc::{CppDoc, LinesOutput, Member};
use crate::cpp_writer::{self, header_line};
use crate::utils::lines_member;
use fpp_codegen::{Line, add_blank_prefix, lines};

/// The document of the test main file of a component.
pub fn write(c: &ComponentCppWriterUtils) -> CppDoc {
    let file_name = file_names::get_component_test_main(&c.component_name);
    let include_guard =
        c.s.include_guard_from_qualified_name(&c.component_symbol, &file_name);
    cpp_writer::create_cpp_doc(
        &format!("{} component test main function", c.component_name),
        &file_name,
        &include_guard,
        get_members(c),
        c.s.tool_name.as_deref(),
    )
}

fn get_members(c: &ComponentCppWriterUtils) -> Vec<Member> {
    let test_impl_class_name = test_impl_class_name(c);
    let tester_type = match c.s.get_namespace(&c.component_symbol) {
        Some(namespace) => format!("{namespace}::{test_impl_class_name}"),
        None => test_impl_class_name,
    };
    let mut content = vec![Line::blank()];
    content.extend(lines(&format!(
        "TEST(Nominal, toDo) {{
        |  {tester_type} tester;
        |  tester.toDo();
        |}}
        |
        |int main(int argc, char** argv) {{
        |  ::testing::InitGoogleTest(&argc, argv);
        |  return RUN_ALL_TESTS();
        |}}
        |"
    )));
    vec![get_includes(c), lines_member(content, LinesOutput::Cpp)]
}

fn get_includes(c: &ComponentCppWriterUtils) -> Member {
    let file_name = file_names::get_component_test_impl(&c.component_name);
    lines_member(
        add_blank_prefix(vec![header_line(&format!("{file_name}.hpp"))]),
        LinesOutput::Cpp,
    )
}
