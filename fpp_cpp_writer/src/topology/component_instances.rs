//! Writes C++ for topology component instances
//! (`TopologyCppWriter/TopComponentInstances.scala`).

use super::utils::{Context, get_code_lines_for_phase, qualifier};
use crate::cpp_doc::{LinesOutput, Member};
use crate::cpp_writer::phases;
use crate::utils::{add_member_comment, lines_member, wrap_in_namespaces};
use fpp_analysis::semantics::ComponentInstance;
use fpp_codegen::lines;

/// The declarations and definitions of the component instances.
pub fn get_members(c: &Context) -> Vec<Member> {
    let members = c
        .instances
        .iter()
        .flat_map(|ci| get_instance_members(c, ci))
        .collect();
    add_member_comment("Component instances", members, LinesOutput::Both, None)
}

fn get_instance_members(c: &Context, ci: &ComponentInstance) -> Vec<Member> {
    let impl_type = match &ci.node.impl_type {
        Some(impl_type) => impl_type.data.clone(),
        None => c.get_component_name_as_qual_ident(ci),
    };
    let instance_name = ci.get_unqualified_name();
    let object_name = &ci.qualified_name;
    let hpp_member = lines_member(
        lines(&format!(
            "\n//! {instance_name}\nextern {impl_type} {instance_name};"
        )),
        LinesOutput::Hpp,
    );
    let inst_lines = get_code_lines_for_phase(phases::INSTANCES, ci).unwrap_or_else(|| {
        lines(&format!(
            "\n{impl_type} {instance_name}(FW_OPTIONAL_NAME(\"{object_name}\"));"
        ))
    });
    let cpp_member = lines_member(inst_lines, LinesOutput::Cpp);
    wrap_in_namespaces(&qualifier(&ci.qualified_name), vec![hpp_member, cpp_member])
}
