//! Writes C++ for the unit test harness of a component
//! (`ComponentCppWriter/TestWriter`, `TestCppWriter.scala`,
//! `TestImplCppWriter.scala`, `ComputeTestCppFiles.scala` and
//! `ComputeTestImplCppFiles.scala`).

pub mod external_parameter_delegate;
pub mod gtest_base_writer;
pub mod history;
pub mod impl_writer;
pub mod main_writer;
pub mod tester_base_functions;
pub mod tester_base_static_functions;
pub mod tester_base_writer;
pub mod utils;

use super::for_each_component;
use super::utils::ComponentCppWriterUtils;
use crate::compute_cpp_files::{add_cpp_mapping, add_mappings, file_names, symbol_of};
use crate::cpp_writer::{self, CppWriterResult, TestHelperMode};
use crate::cpp_writer_state::CppWriterState;
use fpp_ast::{DefComponent, TransUnit};
use fpp_core::Spanned;

fn component_name(s: &CppWriterState, def: &DefComponent) -> String {
    s.get_name(&symbol_of(s, def))
}

/// Computes the files that [`write_tu_list`] writes
/// (`ComputeTestCppFiles`).
pub fn compute_files(
    s: &mut CppWriterState,
    tul: &[TransUnit],
    test_helper_mode: TestHelperMode,
) -> CppWriterResult {
    for_each_component(s, tul, &mut |s, def| {
        let name = component_name(s, def);
        let loc = Some(def.span());
        add_mappings(s, &file_names::get_component_gtest_base(&name), loc)?;
        add_mappings(s, &file_names::get_component_tester_base(&name), loc)?;
        match test_helper_mode {
            // In auto mode, the test helpers are part of the autocode
            TestHelperMode::Auto => {
                add_cpp_mapping(s, &file_names::get_component_test_helper(&name), loc, "cpp")
            }
            TestHelperMode::Manual => Ok(()),
        }
    })
}

/// Writes the unit test harness of the components in a list of translation
/// units (`TestCppWriter`).
pub fn write_tu_list(
    s: &mut CppWriterState,
    tul: &[TransUnit],
    test_helper_mode: TestHelperMode,
) -> CppWriterResult {
    for_each_component(s, tul, &mut |s, def| {
        let c = ComponentCppWriterUtils::new(s, def);
        cpp_writer::write_cpp_doc(s, &tester_base_writer::write(&c), &[])?;
        cpp_writer::write_cpp_doc(s, &gtest_base_writer::write(&c), &[])?;
        match test_helper_mode {
            TestHelperMode::Auto => cpp_writer::write_cpp_file(
                s,
                &impl_writer::write(&c),
                Some(&impl_writer::helper_file_name(&c)),
            ),
            TestHelperMode::Manual => Ok(()),
        }
    })
}

/// Computes the files that [`write_impl_tu_list`] writes
/// (`ComputeTestImplCppFiles`).
pub fn compute_impl_files(
    s: &mut CppWriterState,
    tul: &[TransUnit],
    test_helper_mode: TestHelperMode,
) -> CppWriterResult {
    for_each_component(s, tul, &mut |s, def| {
        let name = component_name(s, def);
        let loc = Some(def.span());
        add_mappings(s, &file_names::get_component_test_impl(&name), loc)?;
        match test_helper_mode {
            TestHelperMode::Auto => Ok(()),
            // In manual mode, the test helpers are part of the implementation
            TestHelperMode::Manual => {
                add_cpp_mapping(s, &file_names::get_component_test_helper(&name), loc, "cpp")
            }
        }?;
        add_cpp_mapping(s, &file_names::get_component_test_main(&name), loc, "cpp")
    })
}

/// Writes the unit test implementation templates of the components in a
/// list of translation units (`TestImplCppWriter`).
pub fn write_impl_tu_list(
    s: &mut CppWriterState,
    tul: &[TransUnit],
    test_helper_mode: TestHelperMode,
) -> CppWriterResult {
    for_each_component(s, tul, &mut |s, def| {
        let c = ComponentCppWriterUtils::new(s, def);
        let helper_file_name = impl_writer::helper_file_name(&c);
        let cpp_file_name_bases: &[&str] = match test_helper_mode {
            TestHelperMode::Auto => &[],
            TestHelperMode::Manual => &[&helper_file_name],
        };
        cpp_writer::write_cpp_doc(s, &impl_writer::write(&c), cpp_file_name_bases)?;
        cpp_writer::write_cpp_file(s, &main_writer::write(&c), None)
    })
}
