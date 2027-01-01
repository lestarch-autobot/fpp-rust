//! Writing C++ documents to files, and the autocode pass over a model
//! (`CppWriter.scala`, `AutocodeCppWriter.scala`).

use crate::compute_cpp_files::file_names;
use crate::cpp_doc::{self, CppDoc, DefaultFileBanner, FileBanner, HppFile, Member};
use crate::cpp_writer_state::CppWriterState;
use fpp_ast::{ComponentMember, ModuleMember, StateMachineMember, TopologyMember, TransUnit};
use fpp_codegen::{Line, line, write_lines};
use num_bigint::BigInt;
use std::path::Path;

/// Why writing C++ failed.
#[derive(Debug, PartialEq, Eq)]
pub enum CppWriterError {
    /// The error was reported as a diagnostic.
    Reported,
    /// An output file cannot be opened or written; holds its path.
    CannotOpen(String),
    /// Generation for a kind of definition is not implemented yet.
    NotImplemented(&'static str),
    /// An invariant of the analyzed model does not hold (`InternalError`);
    /// holds what was expected.
    Internal(String),
}

/// The result of a step of the C++ writer.
pub type CppWriterResult<T = ()> = Result<T, CppWriterError>;

/// What `fpp-to-cpp` generates.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mode {
    /// Autocoded types, ports, components and topologies.
    Autocode,
    /// Component implementation templates.
    ImplTemplate,
    /// Autocoded unit test harnesses.
    UnitTest,
    /// Unit test implementation templates.
    UnitTestTemplate,
}

impl Mode {
    /// The mode selected by the `--template` and `--unit-test` options.
    pub fn get(template: bool, unit_test: bool) -> Mode {
        match (template, unit_test) {
            (false, false) => Mode::Autocode,
            (true, false) => Mode::ImplTemplate,
            (false, true) => Mode::UnitTest,
            (true, true) => Mode::UnitTestTemplate,
        }
    }
}

/// Whether unit test helper code is generated or handcoded.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TestHelperMode {
    /// Generated (`--auto-test-helpers`).
    Auto,
    /// Handcoded.
    Manual,
}

impl TestHelperMode {
    /// The mode selected by the `--auto-test-helpers` option.
    pub fn get(auto: bool) -> TestHelperMode {
        if auto {
            TestHelperMode::Auto
        } else {
            TestHelperMode::Manual
        }
    }
}

/// The phases of topology code generation.
pub mod phases {
    /// Configuration constants.
    pub const CONFIG_CONSTANTS: i32 = 0;
    /// Configuration objects.
    pub const CONFIG_OBJECTS: i32 = 1;
    /// Component instances.
    pub const INSTANCES: i32 = 2;
    /// Initialize components.
    pub const INIT_COMPONENTS: i32 = 3;
    /// Configure components.
    pub const CONFIG_COMPONENTS: i32 = 4;
    /// Register commands.
    pub const REG_COMMANDS: i32 = 5;
    /// Read parameters.
    pub const READ_PARAMETERS: i32 = 6;
    /// Load parameters.
    pub const LOAD_PARAMETERS: i32 = 7;
    /// Start tasks.
    pub const START_TASKS: i32 = 8;
    /// Stop tasks.
    pub const STOP_TASKS: i32 = 9;
    /// Free threads.
    pub const FREE_THREADS: i32 = 10;
    /// Tear down components.
    pub const TEAR_DOWN_COMPONENTS: i32 = 11;
    /// Deinitialize components.
    pub const DEINIT_COMPONENTS: i32 = 12;
}

/// The file banner of the C++ writer. A template file is titled as the
/// handcoded file it becomes and is authored by the user, who owns the code
/// once the template is copied.
struct WriterFileBanner {
    default: DefaultFileBanner,
}

impl FileBanner for WriterFileBanner {
    fn title(&self, file_name: &str) -> String {
        file_names::convert_template_to_actual(file_name)
    }

    fn author(&self, file_name: &str) -> String {
        if file_names::is_template(file_name) {
            user_name()
        } else {
            self.default.author(file_name)
        }
    }

    fn description(&self, file_name: &str, generic_description: &str) -> String {
        let description = self.default.description(file_name, generic_description);
        if file_names::is_tester_helpers(file_name) {
            description.replace("implementation class", "helper functions")
        } else {
            description
        }
    }
}

/// The name of the user, as the Java property `user.name` gives it: the JVM
/// looks up the real user id (`getpwuid(getuid())`) in the password database and ignores the
/// environment (`USER`, `LOGNAME`); it yields `?` when the lookup fails.
#[cfg(unix)]
fn user_name() -> String {
    nix::unistd::User::from_uid(nix::unistd::getuid())
        .ok()
        .flatten()
        .map_or_else(|| "?".to_string(), |user| user.name)
}

/// The name of the user on a platform without a password database.
#[cfg(not(unix))]
fn user_name() -> String {
    std::env::var("USERNAME").unwrap_or_else(|_| "?".to_string())
}

/// A C++ document for the files `<file_name_base>.hpp` and
/// `<file_name_base>.cpp`.
pub fn create_cpp_doc(
    description: &str,
    file_name_base: &str,
    include_guard: &str,
    members: Vec<Member>,
    tool_name: Option<&str>,
) -> CppDoc {
    create_cpp_doc_with_extensions(
        description,
        file_name_base,
        include_guard,
        members,
        tool_name,
        "hpp",
        "cpp",
    )
}

/// A C++ document for files with the given extensions.
pub fn create_cpp_doc_with_extensions(
    description: &str,
    file_name_base: &str,
    include_guard: &str,
    members: Vec<Member>,
    tool_name: Option<&str>,
    hpp_file_extension: &str,
    cpp_file_extension: &str,
) -> CppDoc {
    let tool_name = tool_name.map(str::to_string);
    CppDoc {
        description: description.to_string(),
        hpp_file: HppFile {
            name: format!("{file_name_base}.{hpp_file_extension}"),
            include_guard: include_guard.to_string(),
        },
        cpp_file_name: format!("{file_name_base}.{cpp_file_extension}"),
        members,
        tool_name: tool_name.clone(),
        file_banner: Some(Box::new(WriterFileBanner {
            default: DefaultFileBanner { tool_name },
        })),
    }
}

/// An include directive for a system header.
pub fn system_header_string(s: &str) -> String {
    format!("#include <{s}>")
}

/// A line with an include directive for a user header.
pub fn header_line(s: &str) -> Line {
    line(crate::cpp_writer_state::header_string(s))
}

/// Write an identifier of a dictionary element (`0x1F`).
pub fn write_id(id: &BigInt) -> String {
    format!("0x{id:X}")
}

/// Write the hpp file and the default cpp file of a document, and the cpp
/// files with the given base names.
pub fn write_cpp_doc(
    s: &CppWriterState,
    cpp_doc: &CppDoc,
    cpp_file_name_bases: &[&str],
) -> CppWriterResult {
    write_hpp_file(s, cpp_doc)?;
    write_cpp_file(s, cpp_doc, None)?;
    cpp_file_name_bases
        .iter()
        .try_for_each(|base| write_cpp_file(s, cpp_doc, Some(base)))
}

/// Write a cpp file of a document: the default one, or the one with the
/// given base name.
pub fn write_cpp_file(
    s: &CppWriterState,
    cpp_doc: &CppDoc,
    cpp_file_name_base: Option<&str>,
) -> CppWriterResult {
    let lines = cpp_doc::cpp_writer::write(cpp_doc, cpp_file_name_base);
    let file_name = match cpp_file_name_base {
        Some(base) => format!("{base}.cpp"),
        None => cpp_doc.cpp_file_name.clone(),
    };
    write_lines_to_file(s, &file_name, &lines)
}

/// Write the hpp file of a document.
pub fn write_hpp_file(s: &CppWriterState, cpp_doc: &CppDoc) -> CppWriterResult {
    let lines = cpp_doc::hpp_writer::write(cpp_doc);
    write_lines_to_file(s, &cpp_doc.hpp_file.name, &lines)
}

fn write_lines_to_file(s: &CppWriterState, file_name: &str, lines: &[Line]) -> CppWriterResult {
    let path = Path::new(&s.dir).join(file_name);
    // `Paths.get(dir, fileName)` of the reference
    fpp_core::require_native_path(&path.to_string_lossy());
    let cannot_open = |_| CppWriterError::CannotOpen(path.to_string_lossy().into_owned());
    fpp_core::write_reference_file(&path, |mut file| write_lines(&mut file, lines))
        .map_err(cannot_open)
}

/// Write the autocode for a list of translation units
/// (`AutocodeCppWriter`): the constants file, then the files of each
/// definition.
pub fn autocode_tu_list(s: &mut CppWriterState, tul: &[TransUnit]) -> CppWriterResult {
    crate::constant::write(s, tul)?;
    tul.iter().try_for_each(|tu| module_members(s, &tu.0))
}

fn module_members(s: &mut CppWriterState, members: &[ModuleMember]) -> CppWriterResult {
    members.iter().try_for_each(|member| match member {
        ModuleMember::DefAliasType(def) => crate::alias::write(s, def),
        ModuleMember::DefArray(def) => crate::array::write(s, def),
        ModuleMember::DefVector(def) => crate::vector::write(s, def),
        ModuleMember::DefComponent(def) => {
            crate::component::write(s, def)?;
            def.members.iter().try_for_each(|member| match member {
                ComponentMember::DefAliasType(def) => crate::alias::write(s, def),
                ComponentMember::DefArray(def) => crate::array::write(s, def),
                ComponentMember::DefVector(def) => crate::vector::write(s, def),
                ComponentMember::DefEnum(def) => crate::enumeration::write(s, def),
                ComponentMember::DefStateMachine(def) => state_machine(s, def),
                ComponentMember::DefStruct(def) => crate::structure::write(s, def),
                _ => Ok(()),
            })
        }
        ModuleMember::DefEnum(def) => crate::enumeration::write(s, def),
        ModuleMember::DefModule(def) => module_members(s, &def.members),
        ModuleMember::DefPort(def) => crate::port::write(s, def),
        ModuleMember::DefStateMachine(def) => state_machine(s, def),
        ModuleMember::DefStruct(def) => crate::structure::write(s, def),
        ModuleMember::DefTopology(def) if def.is_deployment => {
            crate::topology::write(s, def)?;
            def.members.iter().try_for_each(|member| match member {
                TopologyMember::SpecTlmPacketSet(set) => {
                    crate::topology::write_tlm_packet_set(s, def, set)
                }
                _ => Ok(()),
            })
        }
        ModuleMember::SpecTemplateExpand(spec) => match &spec.members {
            Some(members) => module_members(s, members),
            None => Ok(()),
        },
        _ => Ok(()),
    })
}

fn state_machine(s: &mut CppWriterState, def: &fpp_ast::DefStateMachine) -> CppWriterResult {
    // An external state machine is handcoded
    let Some(members) = &def.members else {
        return Ok(());
    };
    crate::state_machine::write(s, def)?;
    members.iter().try_for_each(|member| match member {
        StateMachineMember::DefAliasType(def) => crate::alias::write(s, def),
        StateMachineMember::DefArray(def) => crate::array::write(s, def),
        StateMachineMember::DefVector(def) => crate::vector::write(s, def),
        StateMachineMember::DefEnum(def) => crate::enumeration::write(s, def),
        StateMachineMember::DefStruct(def) => crate::structure::write(s, def),
        _ => Ok(()),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn identifiers_are_upper_case_hexadecimal() {
        assert_eq!(write_id(&0.into()), "0x0");
        assert_eq!(write_id(&0x1f.into()), "0x1F");
    }

    #[test]
    fn modes_follow_the_options() {
        assert_eq!(Mode::get(false, false), Mode::Autocode);
        assert_eq!(Mode::get(true, true), Mode::UnitTestTemplate);
        assert_eq!(TestHelperMode::get(true), TestHelperMode::Auto);
    }
}
