//! Writes C++ for topology constants (`TopologyCppWriter/TopConstants.scala`).

use super::utils::{Context, get_code_lines_for_phase};
use crate::cpp_writer::{phases, write_id};
use crate::cpp_writer_state::ident_from_qualified_name;
use crate::utils::{add_banner_comment, wrap_in_enum, wrap_in_namespace};
use fpp_analysis::semantics::ComponentInstance;
use fpp_codegen::{Line, flatten_with_blank_prefix, line};
use num_bigint::BigInt;

/// The lines that define the constants of a topology.
pub fn get_lines(c: &Context) -> Vec<Line> {
    let ident = |ci: &ComponentInstance| ident_from_qualified_name(&ci.qualified_name);
    let with_value = |ci: &ComponentInstance, value: &Option<BigInt>| {
        value
            .as_ref()
            .map(|value| format!("{} = {value}", ident(ci)))
    };
    add_banner_comment(
        "Constants",
        flatten_with_blank_prefix(vec![
            get_component_config_lines(c),
            generate_enum("BaseIds", &c.instances_by_base_id, |ci| {
                Some(format!("{} = {}", ident(ci), write_id(&ci.base_id)))
            }),
            generate_enum("CPUs", &c.instances, |ci| with_value(ci, &ci.cpu)),
            generate_enum("InstanceIds", &c.instances, |ci| Some(ident(ci))),
            generate_enum("Priorities", &c.instances, |ci| {
                with_value(ci, &ci.priority)
            }),
            generate_enum("QueueSizes", &c.instances, |ci| {
                with_value(ci, &ci.queue_size)
            }),
            generate_enum("StackSizes", &c.instances, |ci| {
                with_value(ci, &ci.stack_size)
            }),
            generate_enum("TaskIds", &c.instances, |ci| {
                c.is_active(ci).then(|| ident(ci))
            }),
        ]),
    )
}

/// The configuration constants of an instance, if it has any.
pub fn get_instance_config_constant_lines(ci: &ComponentInstance) -> Option<Vec<Line>> {
    get_code_lines_for_phase(phases::CONFIG_CONSTANTS, ci)
}

fn get_component_config_lines(c: &Context) -> Vec<Line> {
    let ll = c
        .instances
        .iter()
        .filter_map(|ci| Some((ci, get_instance_config_constant_lines(ci)?)))
        .flat_map(|(ci, code)| {
            wrap_in_namespace(&ident_from_qualified_name(&ci.qualified_name), code)
        })
        .collect();
    wrap_in_namespace("ConfigConstants", ll)
}

fn generate_enum(
    namespace: &str,
    instances: &[ComponentInstance],
    f: impl Fn(&ComponentInstance) -> Option<String>,
) -> Vec<Line> {
    let constants = instances
        .iter()
        .filter_map(f)
        .map(|s| line(format!("{s},")))
        .collect();
    wrap_in_namespace(namespace, wrap_in_enum(constants))
}
