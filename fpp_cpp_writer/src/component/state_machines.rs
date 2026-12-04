//! The state machine instances of a component base class
//! (`ComponentStateMachines.scala`).

use super::utils::*;
use super::{external_state_machines, internal_state_machines};
use crate::cpp_doc::writer::write_doxygen_comment;
use crate::cpp_doc::{ClassMember, LinesOutput};
use crate::utils::{add_access_tag_and_comment, lines_class_member, wrap_in_enum_class};
use fpp_analysis::semantics::StateMachineInstance;
use fpp_codegen::{Line, line};

/// The lines for the anonymous namespace of the implementation file.
pub fn get_anonymous_namespace_lines(c: &ComponentCppWriterUtils) -> Vec<Line> {
    internal_state_machines::get_anonymous_namespace_lines(c)
}

/// The state machine identifiers.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_state_machine_instances() {
        return vec![];
    }
    let enum_lines = c
        .state_machine_instances
        .iter()
        .map(|smi| line(format!("{},", smi.get_name())))
        .collect();
    let member_lines = [
        write_doxygen_comment("State machine identifiers"),
        wrap_in_enum_class("SmId", enum_lines, Some("FwEnumStoreType")),
    ]
    .concat();
    vec![lines_class_member(member_lines, LinesOutput::Hpp)]
}

/// The private member functions.
pub fn get_private_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    internal_state_machines::get_private_function_members(c)
}

/// The protected member functions.
pub fn get_protected_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        external_state_machines::get_function_members(c),
        internal_state_machines::get_protected_function_members(c),
    ]
    .concat()
}

/// The member types.
pub fn get_type_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    internal_state_machines::get_type_members(c)
}

/// The member variables.
pub fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "State machine instances",
        c.state_machine_instances
            .iter()
            .map(|smi| get_sm_instance_member(c, smi))
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

/// The dispatch cases, if any, for state machine instances.
pub fn write_dispatch_cases(c: &ComponentCppWriterUtils) -> Vec<Line> {
    [
        external_state_machines::write_dispatch_case(c),
        internal_state_machines::write_dispatch_case(c),
    ]
    .concat()
}

fn get_sm_instance_member(c: &ComponentCppWriterUtils, smi: &StateMachineInstance) -> ClassMember {
    let name = smi.get_name();
    let type_name = c.write_state_machine_impl_type(&sm_symbol(smi));
    lines_class_member(
        flines!(
            "
            |//! State machine {name}
            |{type_name} m_stateMachine_{name};
            |"
        ),
        LinesOutput::Hpp,
    )
}
