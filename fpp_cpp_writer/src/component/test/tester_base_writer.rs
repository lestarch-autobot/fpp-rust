//! Writes C++ for component test harness base classes
//! (`ComponentTesterBaseWriter.scala`).

use super::utils::*;
use super::{
    external_parameter_delegate, history, tester_base_functions, tester_base_static_functions,
};
use crate::component::internal_error::internal_error;
use crate::component::ports::InternalOrExternal;
use crate::component::utils::*;
use crate::component::{self, input_ports, output_ports, ports};
use crate::compute_cpp_files::file_names;
use crate::cpp_doc::{
    ClassMember, CppDoc, LinesOutput, Member, Param, SvQualifier, Type as CppType,
};
use crate::cpp_writer::{self, header_line, system_header_string};
use crate::utils::{
    add_access_tag_and_comment, lines_class_member, lines_member, wrap_in_namespaces,
    write_function_call,
};
use crate::value_cpp_writer;
use fpp_analysis::semantics::{Direction, PortInstance, PortInstanceType};
use fpp_ast::ComponentKind;
use fpp_codegen::{Line, intersperse_blank_lines, line, lines};

fn file_name(c: &ComponentCppWriterUtils) -> String {
    file_names::get_component_tester_base(&c.component_name)
}

/// The document of the test harness base class of a component.
pub fn write(c: &ComponentCppWriterUtils) -> CppDoc {
    let file_name = file_name(c);
    let include_guard =
        c.s.include_guard_from_qualified_name(&c.component_symbol, &file_name);
    cpp_writer::create_cpp_doc(
        &format!("{} component test harness base class", c.component_name),
        &file_name,
        &include_guard,
        get_members(c),
        c.s.tool_name.as_deref(),
    )
}

fn protected_members(comment: &str, members: Vec<ClassMember>) -> Vec<ClassMember> {
    add_access_tag_and_comment("protected", comment, members, LinesOutput::Both, None)
}

fn private_hpp_members(comment: &str, members: Vec<ClassMember>) -> Vec<ClassMember> {
    add_access_tag_and_comment("private", comment, members, LinesOutput::Hpp, None)
}

fn return_or_empty_string(c: &ComponentCppWriterUtils, p: &PortInstance) -> &'static str {
    match c.get_port_return_type_as_string_option(p) {
        Some(_) => "return ",
        None => "",
    }
}

fn get_members(c: &ComponentCppWriterUtils) -> Vec<Member> {
    let tester_base_class_name = tester_base_class_name(c);
    let cls = class_member(
        Some(format!(
            "\\class {tester_base_class_name}\n\\brief Auto-generated base for {} component test harness",
            c.component_name
        )),
        tester_base_class_name,
        Some("public Fw::PassiveComponentBase".to_string()),
        get_class_members(c),
    );
    let mut members = vec![get_hpp_includes(c), get_cpp_includes(c)];
    members.extend(wrap_in_namespaces(
        &c.component_namespace_ident_list,
        vec![cls],
    ));
    members
}

fn get_hpp_includes(c: &ComponentCppWriterUtils) -> Member {
    let component_file_name = file_names::get_component(&c.component_name);
    let mut user_headers = vec![
        c.s.get_include_path(&c.component_symbol, &component_file_name),
        "Fw/Comp/PassiveComponentBase.hpp".to_string(),
        "Fw/Port/InputSerializePort.hpp".to_string(),
        "Fw/Types/Assert.hpp".to_string(),
        "Fw/Types/ExternalString.hpp".to_string(),
    ];
    if c.has_data_products() {
        user_headers.push("Fw/Dp/test/util/DpContainerHeader.hpp".to_string());
    }
    if c.has_external_parameters() {
        user_headers.push("Fw/Prm/PrmExternalTypes.hpp".to_string());
    }
    user_headers.sort();
    let mut content = vec![
        Line::blank(),
        line(system_header_string("cstdio")),
        Line::blank(),
    ];
    content.extend(user_headers.iter().map(|h| header_line(h)));
    lines_member(content, LinesOutput::Hpp)
}

fn get_cpp_includes(c: &ComponentCppWriterUtils) -> Member {
    let user_header = c.s.get_include_path(&c.component_symbol, &file_name(c));
    lines_member(
        vec![
            Line::blank(),
            line(system_header_string("cstdlib")),
            line(system_header_string("cstring")),
            Line::blank(),
            header_line(&user_header),
        ],
        LinesOutput::Cpp,
    )
}

fn get_class_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let guarded = |condition: bool, members: &dyn Fn() -> Vec<ClassMember>| {
        if condition { members() } else { vec![] }
    };
    [
        // Types
        history::get_class_member(c),
        history::get_type_members(c),
        guarded(c.has_external_parameters(), &|| {
            external_parameter_delegate::get_class_member(c)
        }),
        // Public function members
        get_init_function(c),
        get_port_connectors(c),
        get_port_getters(c),
        // Protected function members
        get_constructor_members(c),
        get_port_handlers(c),
        get_port_handler_bases(c),
        get_port_invocation_functions(c),
        get_port_num_getters(c),
        get_port_connection_status_queries(c),
        guarded(c.has_commands(), &|| {
            tester_base_functions::get_cmd_functions(c)
        }),
        guarded(c.has_events(), &|| {
            tester_base_functions::get_event_functions(c)
        }),
        guarded(c.has_telemetry(), &|| {
            tester_base_functions::get_tlm_functions(c)
        }),
        guarded(c.has_parameters(), &|| {
            tester_base_functions::get_prm_functions(c)
        }),
        guarded(c.has_time_get_port(), &|| {
            tester_base_functions::get_time_functions()
        }),
        guarded(c.has_data_products(), &|| {
            tester_base_functions::get_dp_functions(c)
        }),
        history::get_function_members(c),
        guarded(matches!(c.kind(), ComponentKind::Active), &|| {
            get_dispatcher_functions(c)
        }),
        // Private function members
        tester_base_static_functions::get_port_static_functions(c),
        // Member variables
        history::get_variable_members(c),
        get_variable_members(c),
    ]
    .concat()
}

fn get_init_function(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let write_port_connections = |ports: &[PortInstance]| {
        intersperse_blank_lines(
            ports
                .iter()
                .map(|port| {
                    if !port_instance_is_used(c, port) {
                        return vec![];
                    }
                    component::write_port_connections(
                        port,
                        tester_port_num_getter_name,
                        tester_port_variable_name,
                        from_port_callback_name,
                        tester_port_name,
                        component::Mode::TesterBase,
                    )
                })
                .collect(),
        )
    };
    let body = intersperse_blank_lines(vec![
        lines(
            "// Initialize base class
            |Fw::PassiveComponentBase::init(instance);
            |",
        ),
        write_port_connections(&c.special_output_ports),
        write_port_connections(&c.typed_output_ports),
        write_port_connections(&c.serial_output_ports),
        write_port_connections(&c.special_input_ports),
        write_port_connections(&c.typed_input_ports),
        write_port_connections(&c.serial_input_ports),
    ]);
    add_access_tag_and_comment(
        "public",
        "Component initialization",
        vec![function_class_member(
            Some(format!("Initialize object {}", tester_base_class_name(c))),
            "init",
            vec![Param {
                t: CppType::new("FwEnumStoreType"),
                name: "instance".to_string(),
                comment: Some("The instance number".to_string()),
                default: Some("0".to_string()),
            }],
            CppType::new("void"),
            body,
            SvQualifier::Virtual,
        )],
        LinesOutput::Both,
        None,
    )
}

/// The lines that create or destroy the histories with entries: `write`
/// maps the name of a history and the name of its entry type to a line.
fn write_histories(
    c: &ComponentCppWriterUtils,
    verb: &str,
    write: &dyn Fn(&str, &str) -> Line,
) -> Vec<Vec<Line>> {
    let mut groups = vec![];
    if has_typed_output_ports(c) {
        let mut group = vec![line(format!("// {verb} port histories"))];
        group.extend(
            c.typed_output_ports
                .iter()
                .filter(|p| c.has_port_params(p))
                .map(|p| {
                    let name = p.get_unqualified_name();
                    write(&from_port_history_name(name), &from_port_entry_name(name))
                }),
        );
        groups.push(group);
    }
    if c.has_commands() {
        groups.push(vec![
            line(format!("// {verb} command history")),
            write("cmdResponseHistory", "CmdResponse"),
        ]);
    }
    if c.has_events() {
        let mut group = vec![
            line(format!("// {verb} event histories")),
            line("#if FW_ENABLE_TEXT_LOGGING"),
            write("textLogHistory", "TextLogEntry"),
            line("#endif"),
        ];
        group.extend(
            c.sorted_events
                .iter()
                .filter(|(id, _)| !c.event_param_type_map[id].is_empty())
                .map(|(_, event)| {
                    let name = event.get_name();
                    write(&event_history_name(name), &event_entry_name(name))
                }),
        );
        groups.push(group);
    }
    groups
}

fn write_tlm_histories(
    c: &ComponentCppWriterUtils,
    verb: &str,
    write: &dyn Fn(&str, &str) -> Line,
) -> Vec<Line> {
    let mut group = vec![line(format!("// {verb} telemetry histories"))];
    group.extend(c.sorted_channels.iter().map(|(_, channel)| {
        let name = channel.get_name();
        write(&tlm_history_name(name), &tlm_entry_name(name))
    }));
    group
}

fn write_dp_histories(
    c: &ComponentCppWriterUtils,
    verb: &str,
    write: &dyn Fn(&str, &str) -> Line,
) -> Vec<Line> {
    let mut group = vec![line(format!("// {verb} data product histories"))];
    if c.has_product_get_port() {
        group.push(write("productGetHistory", "DpGet"));
    }
    if c.has_product_request_port() {
        group.push(write("productRequestHistory", "DpRequest"));
    }
    group.push(write("productSendHistory", "DpSend"));
    group
}

fn get_constructor_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let tester_base_class_name = tester_base_class_name(c);
    let create = |history: &str, entry: &str| {
        line(format!(
            "this->{history} = new History<{entry}>(maxHistorySize);"
        ))
    };
    let destroy = |history: &str, _: &str| line(format!("delete this->{history};"));
    let mut constructor_body = write_histories(c, "Initialize", &create);
    if c.has_telemetry() {
        constructor_body.push(write_tlm_histories(c, "Initialize", &create));
    }
    if c.has_data_products() {
        constructor_body.push(write_dp_histories(c, "Initialize", &create));
    }
    if has_histories(c) {
        constructor_body.push(lines(
            "// Clear history
            |this->clearHistory();
            |",
        ));
    }
    let mut destructor_body = write_histories(c, "Destroy", &destroy);
    if c.has_channels() {
        destructor_body.push(write_tlm_histories(c, "Destroy", &destroy));
    }
    if c.has_data_products() {
        destructor_body.push(write_dp_histories(c, "Destroy", &destroy));
    }
    protected_members(
        "Component construction and destruction",
        vec![
            constructor_class_member(
                Some(format!("Construct object {tester_base_class_name}")),
                constructor_params(),
                vec!["Fw::PassiveComponentBase(compName)".to_string()],
                intersperse_blank_lines(constructor_body),
            ),
            destructor_class_member(
                Some(format!("Destroy object {tester_base_class_name}")),
                intersperse_blank_lines(destructor_body),
                true,
            ),
        ],
    )
}

fn get_port_connectors(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    output_ports::generate_connectors(
        c,
        &input_ports(c),
        "Connectors for to ports",
        &to_port_connector_name,
        &tester_port_num_getter_name,
        &tester_port_variable_name,
    )
}

fn get_port_getters(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    input_ports::generate_getters(
        c,
        &output_ports(c),
        "from",
        &input_port_name,
        &from_port_getter_name,
        &tester_port_num_getter_name,
        &tester_port_variable_name,
    )
}

fn get_port_handlers(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_port_handler_group(c, &c.typed_output_ports),
        get_port_handler_group(c, &c.serial_output_ports),
    ]
    .concat()
}

fn get_port_handler_group(c: &ComponentCppWriterUtils, ports: &[PortInstance]) -> Vec<ClassMember> {
    protected_members(
        &format!(
            "Default handler implementations for {} from ports\n\
             You can override these implementation with more specific behavior",
            get_port_list_type_string(ports)
        ),
        ports.iter().map(|p| get_port_handler(c, p)).collect(),
    )
}

fn port_function_params(c: &ComponentCppWriterUtils, p: &PortInstance) -> Vec<Param> {
    let mut params = vec![port_num_param()];
    params.extend(c.get_port_function_params(p));
    params
}

fn get_port_handler(c: &ComponentCppWriterUtils, p: &PortInstance) -> ClassMember {
    let port_name = p.get_unqualified_name();
    // Push the arguments of a typed port on the history
    let mut body = match c.port_param_type_map.get(port_name) {
        Some(params) => {
            let args: Vec<&str> = params.iter().map(|p| p.0.as_str()).collect();
            vec![line(format!(
                "this->{}({});",
                from_port_push_entry_name(port_name),
                args.join(", ")
            ))]
        }
        None => vec![line("// Default behavior is to do nothing")],
    };
    // The default implementation returns the default value of the return type
    if let Some(t) = c.get_port_return_type_semantic(p) {
        let default_value = t
            .default_value()
            .unwrap_or_else(|| internal_error("return type has a default value"));
        body.push(line(format!(
            "return {};",
            value_cpp_writer::write(c.s, &default_value)
        )));
    }
    function_class_member(
        Some(format!(
            "Default handler implementation for {}",
            input_port_name(port_name)
        )),
        from_port_handler_name(port_name),
        port_function_params(c, p),
        CppType::new(c.get_port_return_type_as_string(p)),
        body,
        SvQualifier::Virtual,
    )
}

/// The assertion that `portNum` is a valid number of the port.
fn write_port_num_assertion(p: &PortInstance) -> Vec<Line> {
    lines(&format!(
        "// Make sure port number is valid
        |FW_ASSERT(
        |  (0 <= portNum) && (portNum < this->{}()),
        |  static_cast<FwAssertArgType>(portNum)
        |);
        |",
        tester_port_num_getter_name(p)
    ))
}

fn get_port_handler_bases(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = c
        .typed_output_ports
        .iter()
        .chain(&c.serial_output_ports)
        .map(|p| {
            let port_name = p.get_unqualified_name();
            let mut body = write_port_num_assertion(p);
            body.extend(write_function_call(
                &format!(
                    "{}this->{}",
                    return_or_empty_string(c, p),
                    from_port_handler_name(port_name)
                ),
                &["portNum".to_string()],
                &c.get_port_param_names(p),
            ));
            function_class_member(
                Some(format!(
                    "Handler base-class function for {}",
                    input_port_name(port_name)
                )),
                from_port_handler_base_name(port_name),
                port_function_params(c, p),
                CppType::new(c.get_port_return_type_as_string(p)),
                body,
                SvQualifier::NonSv,
            )
        })
        .collect();
    protected_members("Handler base-class functions for from ports", members)
}

fn get_port_invocation_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let members = c
        .typed_input_ports
        .iter()
        .chain(&c.serial_input_ports)
        .map(|p| {
            let port_name = p.get_unqualified_name();
            let invoke_function = match p.get_type() {
                Some(PortInstanceType::Serial) => "invokeSerial",
                _ => "invoke",
            };
            let mut body = write_port_num_assertion(p);
            body.extend(write_function_call(
                &format!(
                    "{}this->{}[portNum].{invoke_function}",
                    return_or_empty_string(c, p),
                    tester_port_variable_name(p)
                ),
                &[],
                &c.get_port_param_names(p),
            ));
            function_class_member(
                Some(format!("Invoke the to port connected to {port_name}")),
                to_port_invoker_name(port_name),
                port_function_params(c, p),
                CppType::new(c.get_port_return_type_as_string(p)),
                body,
                SvQualifier::NonSv,
            )
        })
        .collect();
    protected_members("Invocation functions for to ports", members)
}

fn get_port_num_getters(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Getters for port counts",
        ports::generate_num_getters(
            c,
            &[input_ports(c), output_ports(c)].concat(),
            &tester_port_name,
            &tester_port_num_getter_name,
            InternalOrExternal::External,
        ),
        LinesOutput::Hpp,
        None,
    )
}

fn get_port_connection_status_queries(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    protected_members(
        "Connection status queries for to ports",
        output_ports::generate_connection_status_queries(
            c,
            &input_ports(c),
            &output_port_name,
            &to_port_is_connected_name,
            &tester_port_num_getter_name,
            &tester_port_variable_name,
        ),
    )
}

fn get_dispatcher_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let class_name = &c.component_class_name;
    let dispatcher = |comment: &str, name: &str, body: Vec<Line>| {
        function_class_member(
            Some(comment.to_string()),
            name,
            vec![param(
                &format!("{class_name}&"),
                "component",
                "The component to dispatch",
            )],
            CppType::new(format!("{class_name}::MsgDispatchStatus")),
            body,
            SvQualifier::Static,
        )
    };
    add_access_tag_and_comment(
        "public",
        "Dispatching helper functions",
        vec![
            dispatcher(
                "Calls component's doDispatch on behalf of the caller",
                "dispatchOne",
                lines(
                    "    // Dispatch one message returning status
                    |    return component.doDispatch();
                    |",
                ),
            ),
            dispatcher(
                "Call component's doDispatch for all current messages unless ERROR, or EXIT",
                "dispatchCurrentMessages",
                lines(&format!(
                    "    // Dispatch all current messages unless ERROR or EXIT occur
                    |    const FwSizeType currentMessageCount = component.m_queue.getMessagesAvailable();
                    |    {class_name}::MsgDispatchStatus messageStatus = {class_name}::MsgDispatchStatus::MSG_DISPATCH_EMPTY;
                    |    for (FwSizeType i = 0; i < currentMessageCount; i++) {{
                    |        messageStatus = component.doDispatch();
                    |        if (messageStatus != {class_name}::MSG_DISPATCH_OK) {{
                    |            break;
                    |        }}
                    |    }}
                    |    return messageStatus;
                    |"
                )),
            ),
        ],
        LinesOutput::Both,
        None,
    )
}

/// The variable of the tester port connected to a port.
fn get_port_variable(
    c: &ComponentCppWriterUtils,
    p: &PortInstance,
    kind: &str,
    direction: Direction,
) -> ClassMember {
    lines_class_member(
        lines(&format!(
            "
            |//! {kind} port connected to {}
            |{} {}[{}];
            |",
            p.get_unqualified_name(),
            c.get_qualified_port_type_name(p, direction),
            tester_port_variable_name(p),
            p.get_array_size()
        )),
        LinesOutput::Hpp,
    )
}

fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let to_ports = input_ports(c)
        .iter()
        .map(|p| get_port_variable(c, p, "To", Direction::Output))
        .collect();
    let from_ports = c.get_port_members_with_guard(
        &output_ports(c),
        |p| vec![get_port_variable(c, p, "From", Direction::Input)],
        LinesOutput::Hpp,
    );
    let delegates = if c.has_external_parameters() {
        protected_members(
            "Parameter delegates",
            vec![lines_class_member(
                lines(&format!(
                    "
                    |//! Delegate to serialize/deserialize an externally stored parameter
                    |{} paramTesterDelegate;
                    |",
                    external_parameter_delegate::class_name(c)
                )),
                LinesOutput::Hpp,
            )],
        )
    } else {
        vec![]
    };
    let time_variables = if c.has_time_get_port() {
        vec![lines_class_member(
            lines(
                "
                |//! Test time stamp
                |Fw::Time m_testTime;
                |",
            ),
            LinesOutput::Hpp,
        )]
    } else {
        vec![]
    };
    [
        private_hpp_members("To ports", to_ports),
        private_hpp_members("From ports", from_ports),
        external_parameter_delegate::get_param_variable_members(c, "private", false),
        delegates,
        private_hpp_members("Time variables", time_variables),
    ]
    .concat()
}
