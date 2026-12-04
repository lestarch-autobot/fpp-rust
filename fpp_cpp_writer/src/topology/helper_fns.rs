//! Writes C++ for topology helper functions
//! (`TopologyCppWriter/TopHelperFns.scala`).

use super::utils::{Context, get_code_for_phase, qualifier};
use super::{config_objects, constants};
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{Function, LinesOutput, Member, Param, Type};
use crate::cpp_writer::phases;
use crate::cpp_writer_state::{ident_from_qualified_name, write_qualified_name};
use crate::utils::{add_comment, lines_member, wrap_in_block, wrap_in_scope};
use fpp_analysis::semantics::{ComponentInstance, Connection, PortInstanceIdentifier};
use fpp_codegen::{Line, indent_in, line, lines};
use std::collections::HashSet;

/// The parameter that carries the topology state.
pub fn state_params() -> Vec<Param> {
    vec![Param::new(Type::new("const TopologyState&"), "state").with_comment("The topology state")]
}

/// The names of the helper functions, and the members that define them.
pub fn get_members(c: &Context) -> (HashSet<&'static str>, Vec<Member>) {
    let fns = [
        get_init_components_fn(c),
        get_config_components_fn(c),
        get_set_base_ids_fn(c),
        get_connect_components_fn(c),
        get_reg_commands_fn(c),
        get_read_parameters_fn(c),
        get_load_parameters_fn(c),
        get_start_tasks_fn(c),
        get_stop_tasks_fn(c),
        get_free_threads_fn(c),
        get_tear_down_components_fn(c),
        get_deinit_fn(c),
    ];
    let fn_names = fns.iter().map(|(name, _)| *name).collect();
    let banner_comment = lines_member(write_banner_comment("Helper functions"), LinesOutput::Both);
    let members = std::iter::once(banner_comment)
        .chain(fns.into_iter().map(|(_, member)| member))
        .collect();
    (fn_names, members)
}

/// The code of an init specifier of an instance for a phase. Nonblank code
/// is put in a block that uses the namespaces of the instance and of its
/// configuration, so that their names stay local to the code.
fn get_code_lines_for_phase(c: &Context, phase: i32, ci: &ComponentInstance) -> Option<Vec<Line>> {
    let code_string = get_code_for_phase(phase, ci)?;
    let code = lines(code_string);
    let name = ident_from_qualified_name(&ci.qualified_name);
    let instance_qualifier = qualifier(&ci.qualified_name);
    let mut namespaces = Vec::new();
    if !instance_qualifier.is_empty() {
        namespaces.push(instance_qualifier.join("::"));
    }
    if constants::get_instance_config_constant_lines(ci).is_some() {
        namespaces.push(format!("ConfigConstants::{name}"));
    }
    if config_objects::get_instance_config_object_lines(c, ci).is_some() {
        namespaces.push(format!("ConfigObjects::{name}"));
    }
    if namespaces.is_empty() || is_blank(code_string) {
        return Some(code);
    }
    let mut ll: Vec<Line> = namespaces
        .iter()
        .map(|namespace| line(format!("using namespace {namespace};")))
        .collect();
    ll.push(Line::blank());
    ll.extend(code);
    Some(wrap_in_block(ll))
}

/// Whether a string is empty after Java's `String.trim`, which removes the
/// characters up to U+0020.
fn is_blank(s: &str) -> bool {
    s.chars().all(|c| c <= ' ')
}

/// The lines of all instances: for each one, the code of its init specifier
/// for the phase if it has one, and the default code otherwise.
fn instance_lines(
    c: &Context,
    phase: i32,
    default: impl Fn(&ComponentInstance) -> Vec<Line>,
) -> Vec<Line> {
    c.instances
        .iter()
        .flat_map(|ci| get_code_lines_for_phase(c, phase, ci).unwrap_or_else(|| default(ci)))
        .collect()
}

type HelperFn = (&'static str, Member);

fn get_init_components_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::INIT_COMPONENTS, |ci| {
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        let name = ident_from_qualified_name(&ci.qualified_name);
        if c.is_passive(ci) {
            lines(&format!("{cpp_qualified_name}.init(InstanceIds::{name});"))
        } else {
            lines(&format!(
                "{cpp_qualified_name}.init(QueueSizes::{name}, InstanceIds::{name});"
            ))
        }
    });
    get_fn_member(
        "Initialize components",
        "initComponents",
        state_params(),
        body,
    )
}

fn get_config_components_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::CONFIG_COMPONENTS, |_| Vec::new());
    get_fn_member(
        "Configure components",
        "configComponents",
        state_params(),
        body,
    )
}

fn get_set_base_ids_fn(c: &Context) -> HelperFn {
    let body = c
        .instances_by_base_id
        .iter()
        .map(|ci| {
            let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
            let name = ident_from_qualified_name(&ci.qualified_name);
            line(format!("{cpp_qualified_name}.setIdBase(BaseIds::{name});"))
        })
        .collect();
    get_fn_member("Set component base Ids", "setBaseIds", Vec::new(), body)
}

fn get_connect_components_fn(c: &Context) -> HelperFn {
    let get_port_info = |pii: &PortInstanceIdentifier, connection: &Connection| {
        let cpp_qualified_name = write_qualified_name(&pii.interface_instance.qualified_name());
        let port_name = pii.port_instance.get_unqualified_name().to_string();
        let port_number =
            c.t.get_port_number(&pii.port_instance, connection)
                .expect("a connection has port numbers");
        (cpp_qualified_name, port_name, port_number)
    };
    let write_connection = |connection: Connection| {
        let (out_name, out_port, out_number) = get_port_info(&connection.from.port, &connection);
        let (in_name, in_port, in_number) = get_port_info(&connection.to.port, &connection);
        wrap_in_scope(
            &format!("{out_name}.set_{out_port}_OutputPort("),
            vec![
                indent_in(line(format!("{out_number},"))),
                indent_in(line(format!(
                    "{in_name}.get_{in_port}_InputPort({in_number})"
                ))),
            ],
            ");",
        )
    };
    let mut graphs: Vec<_> = c.t.connection_map.iter().collect();
    graphs.sort_by(|a, b| a.0.cmp(b.0));
    let connections: Vec<Line> = graphs
        .into_iter()
        .flat_map(|(name, cs)| {
            let cs: Vec<Connection> = cs.iter().cloned().collect();
            let ll =
                c.t.sort_connections(&cs)
                    .into_iter()
                    .flat_map(write_connection)
                    .collect();
            add_comment(name, ll)
        })
        .collect();
    let mut body = Vec::new();
    if !connections.is_empty() {
        body.extend([Line::blank(), line("#if !FW_DIRECT_PORT_CALLS")]);
        body.extend(connections);
        body.extend([Line::blank(), line("#endif"), Line::blank()]);
    }
    get_fn_member("Connect components", "connectComponents", Vec::new(), body)
}

fn get_reg_commands_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::REG_COMMANDS, |ci| {
        if c.component(ci).command_map.is_empty() {
            return Vec::new();
        }
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        lines(&format!("{cpp_qualified_name}.regCommands();"))
    });
    get_fn_member("Register commands", "regCommands", Vec::new(), body)
}

fn get_read_parameters_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::READ_PARAMETERS, |_| Vec::new());
    get_fn_member("Read parameters", "readParameters", Vec::new(), body)
}

fn get_load_parameters_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::LOAD_PARAMETERS, |ci| {
        if c.component(ci).param_map.is_empty() {
            return Vec::new();
        }
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        lines(&format!("{cpp_qualified_name}.loadParameters();"))
    });
    get_fn_member("Load parameters", "loadParameters", Vec::new(), body)
}

fn get_start_tasks_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::START_TASKS, |ci| {
        if !c.is_active(ci) {
            return Vec::new();
        }
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        let name = ident_from_qualified_name(&ci.qualified_name);
        let priority = match ci.priority {
            Some(_) => format!("static_cast<FwTaskPriorityType>(Priorities::{name}),"),
            None => "Os::Task::TASK_PRIORITY_DEFAULT, // Default priority".to_string(),
        };
        let stack_size = match ci.stack_size {
            Some(_) => format!("static_cast<Os::Task::ParamType>(StackSizes::{name}),"),
            None => "Os::Task::TASK_DEFAULT, // Default stack size".to_string(),
        };
        let cpu = match ci.cpu {
            Some(_) => format!("static_cast<Os::Task::ParamType>(CPUs::{name}),"),
            None => "Os::Task::TASK_DEFAULT, // Default CPU".to_string(),
        };
        let task_id = format!("static_cast<Os::Task::ParamType>(TaskIds::{name})");
        wrap_in_scope(
            &format!("{cpp_qualified_name}.start("),
            [priority, stack_size, cpu, task_id]
                .into_iter()
                .map(line)
                .collect(),
            ");",
        )
    });
    get_fn_member("Start tasks", "startTasks", state_params(), body)
}

fn get_stop_tasks_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::STOP_TASKS, |ci| {
        if !c.is_active(ci) {
            return Vec::new();
        }
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        lines(&format!("{cpp_qualified_name}.exit();"))
    });
    get_fn_member("Stop tasks", "stopTasks", state_params(), body)
}

fn get_free_threads_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::FREE_THREADS, |ci| {
        if !c.is_active(ci) {
            return Vec::new();
        }
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        lines(&format!(
            "(void) {cpp_qualified_name}.ActiveComponentBase::join();"
        ))
    });
    get_fn_member("Free threads", "freeThreads", state_params(), body)
}

fn get_tear_down_components_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::TEAR_DOWN_COMPONENTS, |_| Vec::new());
    get_fn_member(
        "Tear down components",
        "tearDownComponents",
        state_params(),
        body,
    )
}

fn get_deinit_fn(c: &Context) -> HelperFn {
    let body = instance_lines(c, phases::DEINIT_COMPONENTS, |ci| {
        let cpp_qualified_name = write_qualified_name(&ci.qualified_name);
        lines(&format!("{cpp_qualified_name}.deinit();"))
    });
    get_fn_member(
        "Deinitialize components",
        "deinitComponents",
        state_params(),
        body,
    )
}

/// A helper function. A function with nothing to do is still generated, to
/// support manual topology setup (fprime-community/fpp#239).
fn get_fn_member(
    comment: &str,
    name: &'static str,
    params: Vec<Param>,
    body: Vec<Line>,
) -> HelperFn {
    let body = if body.is_empty() {
        lines("// Nothing to do")
    } else {
        body
    };
    let member = Member::Function(Function {
        comment: Some(comment.to_string()),
        name: name.to_string(),
        params,
        ret_type: Type::new("void"),
        body,
        ..Function::default()
    });
    (name, member)
}
