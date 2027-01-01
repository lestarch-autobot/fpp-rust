//! The names of the C++ files to generate, with a check for name collisions
//! (`ComputeCppFiles.scala`, `ComputeAutocodeCppFiles.scala`).

use crate::cpp_writer::{CppWriterError, CppWriterResult};
use crate::cpp_writer_state::CppWriterState;
use fpp_analysis::semantics::Symbol;
use fpp_analysis::semantics::state_machine::Kind as StateMachineKind;
use fpp_ast::{
    AstNode, ComponentMember, DefComponent, DefStateMachine, DefTopology, ModuleMember,
    StateMachineMember, TopologyMember, TransUnit,
};
use fpp_core::{Span, Spanned};

/// The base names of the generated C++ files.
pub mod file_names {
    use super::StateMachineKind;

    /// The file for generated constants.
    pub const CONSTANTS: &str = "FppConstantsAc";

    /// The header of a type alias; also the C header, if the alias has one.
    pub fn get_alias_type(base_name: &str) -> String {
        format!("{base_name}AliasAc")
    }

    /// The files of an array.
    pub fn get_array(base_name: &str) -> String {
        format!("{base_name}ArrayAc")
    }

    /// The files of a vector.
    pub fn get_vector(base_name: &str) -> String {
        format!("{base_name}VectorAc")
    }

    /// The files of a component.
    pub fn get_component(base_name: &str) -> String {
        format!("{base_name}ComponentAc")
    }

    /// The files of a component implementation template.
    pub fn get_component_impl(base_name: &str) -> String {
        base_name.to_string()
    }

    /// The files of an enum.
    pub fn get_enum(base_name: &str) -> String {
        format!("{base_name}EnumAc")
    }

    /// The files of a port.
    pub fn get_port(base_name: &str) -> String {
        format!("{base_name}PortAc")
    }

    /// The files of a state machine.
    pub fn get_state_machine(base_name: &str, kind: StateMachineKind) -> String {
        match kind {
            StateMachineKind::External => base_name.to_string(),
            StateMachineKind::Internal => format!("{base_name}StateMachineAc"),
        }
    }

    /// The files of a struct.
    pub fn get_struct(base_name: &str) -> String {
        format!("{base_name}SerializableAc")
    }

    /// The files of a telemetry packet set.
    pub fn get_tlm_packet_set(base_name: &str) -> String {
        format!("{base_name}TlmPacketsAc")
    }

    /// The files of a topology.
    pub fn get_topology(base_name: &str) -> String {
        format!("{base_name}TopologyAc")
    }

    /// The files of the Google Test harness base class of a component.
    pub fn get_component_gtest_base(base_name: &str) -> String {
        format!("{base_name}GTestBase")
    }

    /// The files of the test harness base class of a component.
    pub fn get_component_tester_base(base_name: &str) -> String {
        format!("{base_name}TesterBase")
    }

    /// The files of the test harness implementation class of a component.
    pub fn get_component_test_impl(base_name: &str) -> String {
        format!("{base_name}Tester")
    }

    /// The file of the test harness helpers of a component.
    pub fn get_component_test_helper(base_name: &str) -> String {
        format!("{base_name}TesterHelpers")
    }

    /// The file of the test main function of a component.
    pub fn get_component_test_main(base_name: &str) -> String {
        format!("{base_name}TestMain")
    }

    /// Whether a file is a tester helpers file.
    pub fn is_tester_helpers(file_name: &str) -> bool {
        file_name.ends_with("TesterHelpers.cpp")
    }

    /// The endings of generated template files and of the handcoded files
    /// they become.
    const TEMPLATE_MAP: [(&str, &str); 5] = [
        ("TestMain.cpp", "TestMain.cpp"),
        ("Tester.cpp", "Tester.cpp"),
        ("Tester.hpp", "Tester.hpp"),
        (".template.cpp", ".cpp"),
        (".template.hpp", ".hpp"),
    ];

    /// Whether a file is a template for a handcoded file.
    pub fn is_template(file_name: &str) -> bool {
        TEMPLATE_MAP
            .iter()
            .any(|(template, _)| file_name.ends_with(template))
    }

    /// The name of the handcoded file that a template file becomes.
    pub fn convert_template_to_actual(file_name: &str) -> String {
        for (template, actual) in TEMPLATE_MAP {
            if let Some(stem) = file_name.strip_suffix(template) {
                return format!("{stem}{actual}");
            }
        }
        file_name.to_string()
    }
}

/// Record that the files `<file_name>.hpp` and `<file_name>.cpp` are
/// generated from the definition at `loc`.
pub fn add_mappings(s: &mut CppWriterState, file_name: &str, loc: Option<Span>) -> CppWriterResult {
    add_hpp_mapping(s, file_name, loc, "hpp")?;
    add_cpp_mapping(s, file_name, loc, "cpp")
}

/// Record a generated header file.
pub fn add_hpp_mapping(
    s: &mut CppWriterState,
    file_name: &str,
    loc: Option<Span>,
    extension: &str,
) -> CppWriterResult {
    add_mapping(s, format!("{file_name}.{extension}"), loc)
}

/// Record a generated implementation file.
pub fn add_cpp_mapping(
    s: &mut CppWriterState,
    file_name: &str,
    loc: Option<Span>,
    extension: &str,
) -> CppWriterResult {
    add_mapping(s, format!("{file_name}.{extension}"), loc)
}

/// Record a generated file. Two definitions that generate the same file are
/// an error; a file without a location, like the constants file, may be
/// recorded any number of times.
fn add_mapping(s: &mut CppWriterState, file_name: String, loc: Option<Span>) -> CppWriterResult {
    if let (Some(Some(prev_loc)), Some(loc)) = (s.location_map.get(&file_name), loc) {
        loc.error(format!("duplicate C++ file {file_name}"))
            .span_note(*prev_loc, "previous file would be generated here")
            .emit();
        return Err(CppWriterError::Reported);
    }
    s.location_map.insert(file_name, loc);
    Ok(())
}

/// Compute the files that autocode generation writes for a list of
/// translation units (`ComputeAutocodeCppFiles`).
pub fn autocode_files(s: &mut CppWriterState, tul: &[TransUnit]) -> CppWriterResult {
    tul.iter()
        .try_for_each(|tu| autocode::module_members(s, &tu.0))
}

/// The symbol of a definition that passed semantic analysis.
pub(crate) fn symbol_of<N: AstNode>(s: &CppWriterState, node: &N) -> Symbol {
    s.a.get_symbol(node)
        .expect("a definition has a symbol after semantic analysis")
}

mod autocode {
    use super::*;

    pub fn module_members(s: &mut CppWriterState, members: &[ModuleMember]) -> CppWriterResult {
        members
            .iter()
            .try_for_each(|member| module_member(s, member))
    }

    fn module_member(s: &mut CppWriterState, member: &ModuleMember) -> CppWriterResult {
        match member {
            ModuleMember::DefAliasType(def) => definition(s, def, Kind::Alias),
            ModuleMember::DefArray(def) => definition(s, def, Kind::Array),
            ModuleMember::DefVector(def) => definition(s, def, Kind::Vector),
            ModuleMember::DefComponent(def) => component(s, def),
            ModuleMember::DefConstant(_) => constants(s),
            ModuleMember::DefEnum(def) => definition(s, def, Kind::Enum),
            ModuleMember::DefModule(def) => module_members(s, &def.members),
            ModuleMember::DefPort(def) => definition(s, def, Kind::Port),
            ModuleMember::DefStateMachine(def) => state_machine(s, def),
            ModuleMember::DefStruct(def) => definition(s, def, Kind::Struct),
            ModuleMember::DefTopology(def) => topology(s, def),
            ModuleMember::SpecTemplateExpand(spec) => match &spec.members {
                Some(members) => module_members(s, members),
                None => Ok(()),
            },
            _ => Ok(()),
        }
    }

    /// The kinds of definitions that generate one hpp file and at most one
    /// cpp file each.
    enum Kind {
        Alias,
        Array,
        Enum,
        Port,
        Struct,
        Vector,
    }

    fn definition<N: AstNode + Spanned>(
        s: &mut CppWriterState,
        def: &N,
        kind: Kind,
    ) -> CppWriterResult {
        let name = s.get_name(&symbol_of(s, def));
        let loc = Some(def.span());
        match kind {
            Kind::Alias => add_hpp_mapping(s, &file_names::get_alias_type(&name), loc, "hpp"),
            Kind::Array => add_mappings(s, &file_names::get_array(&name), loc),
            Kind::Vector => add_mappings(s, &file_names::get_vector(&name), loc),
            Kind::Enum => add_mappings(s, &file_names::get_enum(&name), loc),
            Kind::Port => add_mappings(s, &file_names::get_port(&name), loc),
            Kind::Struct => add_mappings(s, &file_names::get_struct(&name), loc),
        }
    }

    fn constants(s: &mut CppWriterState) -> CppWriterResult {
        add_mappings(s, file_names::CONSTANTS, None)
    }

    fn component(s: &mut CppWriterState, def: &DefComponent) -> CppWriterResult {
        let name = s.get_name(&symbol_of(s, def));
        add_mappings(s, &file_names::get_component(&name), Some(def.span()))?;
        def.members.iter().try_for_each(|member| match member {
            ComponentMember::DefAliasType(def) => definition(s, def, Kind::Alias),
            ComponentMember::DefArray(def) => definition(s, def, Kind::Array),
            ComponentMember::DefVector(def) => definition(s, def, Kind::Vector),
            ComponentMember::DefConstant(_) => constants(s),
            ComponentMember::DefEnum(def) => definition(s, def, Kind::Enum),
            ComponentMember::DefStateMachine(def) => state_machine(s, def),
            ComponentMember::DefStruct(def) => definition(s, def, Kind::Struct),
            _ => Ok(()),
        })
    }

    fn state_machine(s: &mut CppWriterState, def: &DefStateMachine) -> CppWriterResult {
        // An external state machine is handcoded
        let Some(members) = &def.members else {
            return Ok(());
        };
        let name = s.get_name(&symbol_of(s, def));
        let file_name = file_names::get_state_machine(&name, StateMachineKind::Internal);
        add_mappings(s, &file_name, Some(def.span()))?;
        members.iter().try_for_each(|member| match member {
            StateMachineMember::DefAliasType(def) => definition(s, def, Kind::Alias),
            StateMachineMember::DefArray(def) => definition(s, def, Kind::Array),
            StateMachineMember::DefVector(def) => definition(s, def, Kind::Vector),
            StateMachineMember::DefConstant(_) => constants(s),
            StateMachineMember::DefEnum(def) => definition(s, def, Kind::Enum),
            StateMachineMember::DefStruct(def) => definition(s, def, Kind::Struct),
            _ => Ok(()),
        })
    }

    fn topology(s: &mut CppWriterState, def: &DefTopology) -> CppWriterResult {
        if !def.is_deployment {
            return Ok(());
        }
        let name = &def.name.data;
        add_mappings(s, &file_names::get_topology(name), Some(def.span()))?;
        def.members.iter().try_for_each(|member| match member {
            TopologyMember::SpecTlmPacketSet(set) => {
                let file_name = format!("{name}_{}", set.name.data);
                add_mappings(
                    s,
                    &file_names::get_tlm_packet_set(&file_name),
                    Some(set.span()),
                )
            }
            _ => Ok(()),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::file_names::*;

    #[test]
    fn template_files_become_handcoded_files() {
        assert!(is_template("C.template.hpp"));
        assert!(is_template("CTester.cpp"));
        assert!(!is_template("CComponentAc.cpp"));
        assert_eq!(convert_template_to_actual("C.template.cpp"), "C.cpp");
        assert_eq!(convert_template_to_actual("CTestMain.cpp"), "CTestMain.cpp");
        assert_eq!(convert_template_to_actual("CArrayAc.hpp"), "CArrayAc.hpp");
    }

    #[test]
    fn tester_helpers_are_recognized() {
        assert!(is_tester_helpers("CTesterHelpers.cpp"));
        assert!(!is_tester_helpers("CTesterHelpers.hpp"));
    }
}
