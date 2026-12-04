//! The static functions for the from ports of a component test harness
//! base class (`getPortStaticFunctions` in
//! `ComponentTesterBaseWriter.scala`).

use super::utils::*;
use crate::component::internal_error::internal_error;
use crate::component::utils::*;
use crate::cpp_doc::{ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::utils::{
    add_access_tag_and_comment, wrap_in_scope, wrap_in_switch, write_function_call,
};
use fpp_analysis::semantics::{Param as FppParam, PortInstance};
use fpp_ast::SpecialPortInstanceKind;
use fpp_codegen::{Line, add_blank_prefix, intersperse_blank_lines, line, lines};

fn tester_base_decl(c: &ComponentCppWriterUtils) -> String {
    let name = tester_base_class_name(c);
    format!("{name}* _testerBase = static_cast<{name}*>(callComp);")
}

/// The variable and the validity flag of a parameter, as members of the
/// tester base.
fn param_members(prm: &FppParam) -> (String, String) {
    let delegate = if prm.is_external {
        "paramTesterDelegate."
    } else {
        ""
    };
    (
        format!("{delegate}{}", param_variable_name(prm.get_name())),
        format!("{delegate}{}", param_validity_flag_name(prm.get_name())),
    )
}

/// The assertion that the identifier `id` is not less than the base
/// identifier.
fn write_id_base_assertion(id: &str) -> Vec<Line> {
    lines(&format!(
        "const U32 idBase = _testerBase->getIdBase();
        |FW_ASSERT(
        |  {id} >= idBase,
        |  static_cast<FwAssertArgType>({id}),
        |  static_cast<FwAssertArgType>(idBase)
        |);
        |"
    ))
}

/// A switch over the parameters, with a default case that fails for
/// `default_id`.
fn write_param_switch(
    c: &ComponentCppWriterUtils,
    id: &str,
    default_id: &str,
    write_case: impl Fn(&FppParam) -> Vec<Line>,
) -> Vec<Line> {
    let mut cases: Vec<Vec<Line>> = c
        .sorted_params
        .iter()
        .map(|(_, prm)| {
            wrap_in_scope(
                &format!(
                    "case {}::{}: {{",
                    c.component_class_name,
                    param_id_constant_name(prm.get_name())
                ),
                write_case(prm),
                "};",
            )
        })
        .collect();
    cases.push(lines(&format!(
        "default:
        |  FW_ASSERT(false, static_cast<FwAssertArgType>({default_id}));
        |  break;
        |"
    )));
    wrap_in_switch(&format!("{id} - idBase"), intersperse_blank_lines(cases))
}

fn write_status_decl(c: &ComponentCppWriterUtils) -> Vec<Line> {
    if c.has_parameters() {
        vec![line("Fw::SerializeStatus _status;")]
    } else {
        vec![]
    }
}

fn param_get_body(c: &ComponentCppWriterUtils, id: &str, value: &str) -> Vec<Line> {
    let mut reset = lines(&format!(
        "Fw::ParamValid _ret = Fw::ParamValid::VALID;
        |{value}.resetSer();
        |"
    ));
    reset.push(Line::blank());
    reset.extend(write_id_base_assertion(id));
    intersperse_blank_lines(vec![
        vec![line(tester_base_decl(c))],
        write_status_decl(c),
        reset,
        // The reference writes `id` in the default case, whatever the name
        // of the parameter is
        write_param_switch(c, id, "id", |prm| {
            let (var_name, validity_flag_name) = param_members(prm);
            lines(&format!(
                "_status = {value}.serializeFrom(_testerBase->{var_name});
                |_ret = _testerBase->{validity_flag_name};
                |FW_ASSERT(
                |  _status == Fw::FW_SERIALIZE_OK,
                |  static_cast<FwAssertArgType>(_status)
                |);
                |break;
                |"
            ))
        }),
        vec![line("return _ret;")],
    ])
}

fn param_set_body(c: &ComponentCppWriterUtils, id: &str, value: &str) -> Vec<Line> {
    let mut body = vec![line(tester_base_decl(c))];
    body.extend(write_status_decl(c));
    body.push(Line::blank());
    body.extend(write_id_base_assertion(id));
    body.extend(add_blank_prefix(write_param_switch(c, id, id, |prm| {
        let param_name_val = format!("{}Val", prm.get_name());
        let (param_var_name, _) = param_members(prm);
        let param_type = c.write_param_type(&prm.param_type, "Fw::ParamString");
        lines(&format!(
            "{param_type} {param_name_val};
            |_status = {value}.deserializeTo({param_name_val});
            |FW_ASSERT(
            |  _status == Fw::FW_SERIALIZE_OK,
            |  static_cast<FwAssertArgType>(_status)
            |);
            |FW_ASSERT(
            |  {param_name_val} ==
            |  _testerBase->{param_var_name}
            |);
            |break;
            |"
        ))
    })));
    body
}

fn get_special_port_body(
    c: &ComponentCppWriterUtils,
    kind: &SpecialPortInstanceKind,
    param_names: &[String],
) -> Vec<Line> {
    use SpecialPortInstanceKind::*;
    let get_param_name = |i: usize| {
        param_names
            .get(i)
            .cloned()
            .unwrap_or_else(|| format!("missingParam{i}"))
    };
    let args = param_names.join(", ");
    let call = |statement: String| vec![line(tester_base_decl(c)), line(statement)];
    match kind {
        CommandRecv | CommandReg | ProductRecv => vec![],
        CommandResp => call(format!("_testerBase->cmdResponseIn({args});")),
        Event => call(format!("_testerBase->dispatchEvents({args});")),
        ParamGet => param_get_body(c, &get_param_name(0), &get_param_name(1)),
        ParamSet => param_set_body(c, &get_param_name(0), &get_param_name(1)),
        Telemetry => call(format!("_testerBase->dispatchTlm({args});")),
        TextEvent => call(format!("_testerBase->textLogIn({args});")),
        TimeGet => call(format!("{} = _testerBase->m_testTime;", get_param_name(0))),
        ProductGet => call(format!("return _testerBase->productGet_handler({args});")),
        ProductRequest => call(format!("_testerBase->productRequest_handler({args});")),
        ProductSend => call(format!("_testerBase->productSend_handler({args});")),
    }
}

fn get_port_function(c: &ComponentCppWriterUtils, p: &PortInstance) -> Vec<ClassMember> {
    if !port_instance_is_used(c, p) {
        return vec![];
    }
    let port_params = c.get_port_function_params(p);
    let body = match p {
        PortInstance::General(_) => {
            let base_name = from_port_handler_base_name(p.get_unqualified_name());
            let mut body = vec![
                line("FW_ASSERT(callComp != nullptr);"),
                line(tester_base_decl(c)),
            ];
            body.extend(write_function_call(
                &c.add_return_to_invocation(p, &format!("_testerBase->{base_name}")),
                &["portNum".to_string()],
                &c.get_port_param_names(p),
            ));
            body
        }
        PortInstance::Special(special) => {
            get_special_port_body(c, &special.node.kind, &param_names(&port_params))
        }
        PortInstance::Internal(_) => vec![],
        PortInstance::Topology(_) => internal_error("topology port not flattened"),
    };
    let mut params = vec![
        param(
            "Fw::PassiveComponentBase* const",
            "callComp",
            "The component instance",
        ),
        port_num_param(),
    ];
    params.extend(port_params);
    vec![function_class_member(
        Some(format!("Static function for port {}", tester_port_name(p))),
        from_port_callback_name(p.get_unqualified_name()),
        params,
        CppType::new(c.get_port_return_type_as_string(p)),
        body,
        SvQualifier::Static,
    )]
}

/// The static functions for the from ports.
pub fn get_port_static_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "Static functions for output ports",
        c.get_port_members_with_guard(
            &output_ports(c),
            |p| get_port_function(c, p),
            LinesOutput::Both,
        ),
        LinesOutput::Both,
        None,
    )
}
