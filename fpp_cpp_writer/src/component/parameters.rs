//! The parameters of a component base class (`ComponentParameters.scala`).

use super::utils::*;
use crate::annotation_cpp_writer;
use crate::cpp_doc::{ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::type_cpp_writer;
use crate::utils::{
    Radix, add_access_tag_and_comment, add_separated_pre_comment, add_separated_string,
    lines_class_member, wrap_in_if, wrap_in_if_else, wrap_in_named_enum, write_enum_constant,
};
use crate::value_cpp_writer;
use fpp_analysis::semantics::{Param, ParamKind, PortInstance, Value};
use fpp_codegen::{Line, line, lines};

const PARAM_BUFFER_NAME: &str = "_paramBuffer";

/// The parameter identifiers.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_parameters() {
        return vec![];
    }
    let mut content = vec![Line::blank(), line("//! Parameter IDs")];
    content.extend(wrap_in_named_enum(
        "ParamId",
        c.sorted_params
            .iter()
            .flat_map(|(id, param)| {
                write_enum_constant(
                    &param_id_constant_name(param.get_name()),
                    *id,
                    annotation_cpp_writer::as_string_opt(&*param.node).as_deref(),
                    Radix::Hex,
                )
            })
            .collect(),
    ));
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

/// The function that loads the parameters.
pub fn get_public_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_parameters() {
        return vec![];
    }
    add_access_tag_and_comment(
        "public",
        "Parameter loading",
        vec![function_class_member(
            Some(
                "\\brief Load the parameters from a parameter source
                |
                |Connect the parameter first
                |"
                .to_string(),
            ),
            "loadParameters",
            vec![],
            CppType::new("void"),
            write_load_function_body(c),
            SvQualifier::NonSv,
        )],
        LinesOutput::Both,
        None,
    )
}

/// The parameter hooks and getters.
pub fn get_protected_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_parameters() {
        return vec![];
    }
    [
        get_hook_functions(),
        get_getter_functions(c),
        get_external_parameter_functions(c),
    ]
    .concat()
}

/// The parameter set and save functions.
pub fn get_private_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_parameters() {
        return vec![];
    }
    [get_setters(c), get_save_functions(c)].concat()
}

/// The validity flags, the parameter values and the external delegate.
pub fn get_variable_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    [
        get_validity_flags(c),
        get_param_vars(c),
        if c.has_external_parameters() {
            get_param_delegate()
        } else {
            vec![]
        },
    ]
    .concat()
}

fn port_names(port: Option<PortInstance>) -> (String, String) {
    let port = port.expect("parameters require the parameter ports");
    let name = port.get_unqualified_name();
    (
        output_port_is_connected_name(name),
        output_port_invoker_name(name),
    )
}

fn check_validity_flag(param: &Param, flag_value: &str) -> String {
    format!(
        "this->{} == Fw::ParamValid::{flag_value}",
        param_validity_flag_name(param.get_name())
    )
}

fn set_validity_flag(param: &Param, flag_value: &str) -> String {
    format!(
        "this->{} = Fw::ParamValid::{flag_value};",
        param_validity_flag_name(param.get_name())
    )
}

fn param_variable_name(name: &str) -> String {
    format!("m_{name}")
}

fn param_type(c: &ComponentCppWriterUtils, param: &Param) -> String {
    c.write_param_type(&param.param_type, "Fw::ParamString")
}

fn deserialize_param(param: &Param) -> Vec<Line> {
    let param_name = param.get_name();
    if param.is_external {
        flines!(
            "FW_ASSERT(this->paramDelegatePtr != nullptr);
            |_stat = this->paramDelegatePtr->deserializeParam(
            |  _baseId,
            |  {},
            |  this->{},
            |  {PARAM_BUFFER_NAME}
            |);",
            param_id_constant_name(param_name),
            param_validity_flag_name(param_name)
        )
    } else {
        flines!(
            "_stat = {PARAM_BUFFER_NAME}.deserializeTo(this->{});",
            param_variable_name(param_name)
        )
    }
}

fn get_external_parameter_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_external_parameters() {
        return vec![];
    }
    add_access_tag_and_comment(
        "protected",
        "External parameter delegate initialization",
        vec![function_class_member(
            Some("Initialize the external parameter delegate".to_string()),
            "registerExternalParameters",
            vec![param(
                "Fw::ParamExternalDelegate*",
                "paramExternalDelegatePtr",
                "The delegate for externally managed parameters",
            )],
            CppType::new("void"),
            lines(
                "FW_ASSERT(paramExternalDelegatePtr != nullptr);
                |this->paramDelegatePtr = paramExternalDelegatePtr;
                |",
            ),
            SvQualifier::NonSv,
        )],
        LinesOutput::Both,
        None,
    )
}

fn get_getter_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Parameter get functions",
        c.sorted_params
            .iter()
            .map(|(_, param)| {
                let name = param.get_name();
                function_class_member(
                    Some(add_separated_string(
                        &format!("Get parameter {name}\n\n\\return The parameter value"),
                        annotation_cpp_writer::as_string_opt(&*param.node).as_deref(),
                    )),
                    format!("paramGet_{name}"),
                    vec![super::utils::param(
                        "Fw::ParamValid&",
                        "valid",
                        "Whether the parameter is valid",
                    )],
                    CppType::new(param_type(c, param)),
                    write_getter_function_body(c, param),
                    SvQualifier::NonSv,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_hook_functions() -> Vec<ClassMember> {
    let id_param = || param("FwPrmIdType", "id", "The parameter ID");
    add_access_tag_and_comment(
        "protected",
        "Parameter hook functions",
        vec![
            function_class_member(
                Some(
                    "\\brief Called whenever a parameter is updated
                    |
                    |This function does nothing by default. You may override it.
                    |"
                    .to_string(),
                ),
                "parameterUpdated",
                vec![id_param()],
                CppType::new("void"),
                lines("// Do nothing by default"),
                SvQualifier::Virtual,
            ),
            function_class_member(
                Some(
                    "\\brief Called whenever parameters are loaded
                    |
                    |By default this notifies the component of each parameter via
                    |parameterUpdated. You may override it, for example to suppress
                    |notification on load.
                    |"
                    .to_string(),
                ),
                "parametersLoaded",
                vec![],
                CppType::new("void"),
                lines("// Do nothing by default"),
                SvQualifier::Virtual,
            ),
            function_class_member(
                Some(
                    "\\brief Called for each parameter when parameters are loaded
                    |
                    |By default this notifies the component via parameterUpdated when
                    |the parameter loaded successfully (valid or default). You may
                    |override it, for example to distinguish load from update.
                    |"
                    .to_string(),
                ),
                "parameterLoaded",
                vec![
                    id_param(),
                    param(
                        "Fw::ParamValid",
                        "valid",
                        "The parameter validity status",
                    ),
                ],
                CppType::new("void"),
                wrap_in_if("FW_PARAM_OK(valid)", lines("this->parameterUpdated(id);")),
                SvQualifier::Virtual,
            ),
        ],
        LinesOutput::Both,
        None,
    )
}

fn get_param_delegate() -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "Parameter delegate",
        vec![lines_class_member(
            lines(
                "
                |//! Delegate to serialize/deserialize an externally stored parameter
                |Fw::ParamExternalDelegate* paramDelegatePtr = nullptr;
                |",
            ),
            LinesOutput::Hpp,
        )],
        LinesOutput::Hpp,
        None,
    )
}

fn get_param_from_component(param: &Param) -> Vec<Line> {
    if param.is_external {
        flines!(
            "Fw::ParamBuffer {PARAM_BUFFER_NAME};
            |FW_ASSERT(this->paramDelegatePtr != nullptr);
            |Fw::SerializeStatus _stat = this->paramDelegatePtr->serializeParam(
            |  static_cast<FwPrmIdType>(this->getIdBase()),
            |  {},
            |  {PARAM_BUFFER_NAME}
            |);
            |if(_stat == Fw::FW_SERIALIZE_OK) {{
            |  _stat = {PARAM_BUFFER_NAME}.deserializeTo(_local);
            |  FW_ASSERT(_stat == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(_stat));
            |}} else {{
            |  valid = Fw::ParamValid::INVALID;
            |}}",
            param_id_constant_name(param.get_name())
        )
    } else {
        flines!("_local = this->{};", param_variable_name(param.get_name()))
    }
}

fn get_param_from_port(c: &ComponentCppWriterUtils, param: &Param) -> Vec<Line> {
    let param_name = param.get_name();
    let (_, prm_get_port_invoker_name) = port_names(c.prm_get_port());
    flines!(
        "
        |_id = _baseId + {};
        |
        |// Get serialized parameter {param_name}
        |this->{} = this->{prm_get_port_invoker_name}(
        |  0,
        |  _id,
        |  {PARAM_BUFFER_NAME}
        |);",
        param_id_constant_name(param_name),
        param_validity_flag_name(param_name)
    )
}

fn get_param_vars(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    // Only internal parameters need storage for their values
    let vars = c
        .sorted_params
        .iter()
        .filter(|(_, param)| !param.is_external)
        .map(|(_, param)| {
            let name = param.get_name();
            let mut content = add_separated_pre_comment(
                &format!("Parameter {name}"),
                annotation_cpp_writer::as_string_opt(&*param.node).as_deref(),
            );
            content.push(line(format!(
                "{} {};",
                param_type(c, param),
                param_variable_name(name)
            )));
            lines_class_member(content, LinesOutput::Hpp)
        })
        .collect();
    add_access_tag_and_comment(
        "private",
        "Parameter variables",
        vars,
        LinesOutput::Hpp,
        None,
    )
}

fn get_save_functions(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "Parameter save functions",
        c.sorted_params
            .iter()
            .map(|(_, param)| {
                let name = param.get_name();
                function_class_member(
                    Some(format!(
                        "Save parameter {name}
                        |
                        |\\return The command response
                        |"
                    )),
                    param_handler_name(name, &ParamKind::Save),
                    vec![],
                    CppType::new("Fw::CmdResponse"),
                    write_save_function_body_for_param(c, param),
                    SvQualifier::NonSv,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_setters(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "Parameter set functions",
        c.sorted_params
            .iter()
            .map(|(_, param)| {
                let name = param.get_name();
                function_class_member(
                    Some(format!(
                        "Set parameter {name}
                        |
                        |\\return The command response
                        |"
                    )),
                    param_handler_name(name, &ParamKind::Set),
                    vec![super::utils::param(
                        "Fw::SerialBufferBase&",
                        "val",
                        "The serialization buffer",
                    )],
                    CppType::new("Fw::CmdResponse"),
                    if param.is_external {
                        write_setter_body_for_external_param(param)
                    } else {
                        write_setter_body_for_internal_param(c, param)
                    },
                    SvQualifier::NonSv,
                )
            })
            .collect(),
        LinesOutput::Both,
        None,
    )
}

fn get_validity_flags(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "Parameter validity flags",
        c.sorted_params
            .iter()
            .map(|(_, param)| get_validity_flag_for_param(param))
            .collect(),
        LinesOutput::Hpp,
        None,
    )
}

fn set_default_value(c: &ComponentCppWriterUtils, param: &Param, value: &Value) -> Vec<Line> {
    let param_name = param.get_name();
    let cpp_value = value_cpp_writer::write(c.s, value);
    if !param.is_external {
        return flines!("this->{} = {cpp_value};", param_variable_name(param_name));
    }
    let cpp_type = type_cpp_writer::get_name_with_string_type(c.s, &value.get_type(), "Fw::String");
    [
        flines!(
            "{cpp_type} _val = {cpp_value};
            |{PARAM_BUFFER_NAME}.resetSer();
            |_stat = {PARAM_BUFFER_NAME}.serializeFrom(_val);
            |FW_ASSERT(_stat == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(_stat));"
        ),
        deserialize_param(param),
        wrap_in_if(
            "_stat != Fw::FW_SERIALIZE_OK",
            lines(&set_validity_flag(param, "INVALID")),
        ),
    ]
    .concat()
}

fn write_getter_function_body(c: &ComponentCppWriterUtils, param: &Param) -> Vec<Line> {
    [
        flines!(
            "{} _local{{}};
            |this->m_paramLock.lock();
            |valid = this->{};",
            param_type(c, param),
            param_validity_flag_name(param.get_name())
        ),
        wrap_in_if(
            "(valid == Fw::ParamValid::VALID) || (valid == Fw::ParamValid::DEFAULT)",
            get_param_from_component(param),
        ),
        lines(
            "this->m_paramLock.unlock();
            |return _local;",
        ),
    ]
    .concat()
}

fn write_load_for_param(c: &ComponentCppWriterUtils, param: &Param) -> Vec<Line> {
    let has_default = param.default.is_some();
    let or_use_default_value = if has_default {
        " or use default value"
    } else {
        ""
    };
    let condition = check_validity_flag(param, "VALID");
    let mut if_block = deserialize_param(param);
    if_block.extend(wrap_in_if(
        "_stat != Fw::FW_SERIALIZE_OK",
        lines(&set_validity_flag(
            param,
            if has_default { "DEFAULT" } else { "INVALID" },
        )),
    ));
    // A block, an if statement, or an if-else statement
    let deserialize = if has_default {
        wrap_in_if_else(
            &condition,
            if_block,
            lines(&set_validity_flag(param, "DEFAULT")),
        )
    } else if param.is_external {
        if_block
    } else {
        wrap_in_if(&condition, if_block)
    };
    let use_default = match &param.default {
        Some(value) => wrap_in_if(
            &check_validity_flag(param, "DEFAULT"),
            set_default_value(c, param, value),
        ),
        None => vec![],
    };
    [
        get_param_from_port(c, param),
        flines!(
            "
            |this->m_paramLock.lock();
            |
            |// Deserialize parameter{or_use_default_value}"
        ),
        deserialize,
        use_default,
        lines(
            "
            |this->m_paramLock.unlock();",
        ),
        flines!(
            "this->parameterLoaded({}, this->{});",
            param_id_constant_name(param.get_name()),
            param_validity_flag_name(param.get_name())
        ),
    ]
    .concat()
}

fn write_load_function_body(c: &ComponentCppWriterUtils) -> Vec<Line> {
    let (prm_get_is_connected, _) = port_names(c.prm_get_port());
    [
        flines!(
            "Fw::SerializeStatus _stat = Fw::FW_SERIALIZE_OK;
            |const FwPrmIdType _baseId = static_cast<FwPrmIdType>(this->getIdBase());
            |FW_ASSERT(this->{prm_get_is_connected}(0));
            |
            |FwPrmIdType _id{{}};
            |Fw::ParamBuffer {PARAM_BUFFER_NAME};
            |"
        ),
        c.sorted_params
            .iter()
            .flat_map(|(_, param)| write_load_for_param(c, param))
            .collect(),
        lines(
            "
            |// Call notifier
            |this->parametersLoaded();
            |",
        ),
    ]
    .concat()
}

fn write_save_function_body_for_param(c: &ComponentCppWriterUtils, param: &Param) -> Vec<Line> {
    let id_constant_name = param_id_constant_name(param.get_name());
    let (prm_set_is_connected, prm_set_port_invoker_name) = port_names(c.prm_set_port());
    let condition = format!(
        "({}) || ({})",
        check_validity_flag(param, "VALID"),
        check_validity_flag(param, "DEFAULT")
    );
    [
        flines!(
            "if (!this->{prm_set_is_connected}(0)) {{
            |  return Fw::CmdResponse::EXECUTION_ERROR;
            |}}
            |Fw::ParamBuffer {PARAM_BUFFER_NAME};
            |const FwIdType idBase = this->getIdBase();
            |Fw::SerializeStatus _stat = Fw::FW_SERIALIZE_FORMAT_ERROR;
            |// Serialize the parameter
            |this->m_paramLock.lock();"
        ),
        wrap_in_if(
            &condition,
            if param.is_external {
                flines!(
                    "FW_ASSERT(this->paramDelegatePtr != nullptr);
                    |_stat = this->paramDelegatePtr->serializeParam(
                    |  static_cast<FwPrmIdType>(idBase),
                    |  {id_constant_name},
                    |  {PARAM_BUFFER_NAME}
                    |);"
                )
            } else {
                flines!(
                    "_stat = {PARAM_BUFFER_NAME}.serializeFrom({});",
                    param_variable_name(param.get_name())
                )
            },
        ),
        flines!(
            "this->m_paramLock.unlock();
            |if (_stat != Fw::FW_SERIALIZE_OK) {{
            |  return Fw::CmdResponse::VALIDATION_ERROR;
            |}}
            |// Save the parameter
            |this->{prm_set_port_invoker_name}(
            |  0,
            |  static_cast<FwPrmIdType>(idBase + {id_constant_name}),
            |  {PARAM_BUFFER_NAME}
            |);
            |// Return the command response
            |return Fw::CmdResponse::OK;"
        ),
    ]
    .concat()
}

fn write_setter_body_for_external_param(param: &Param) -> Vec<Line> {
    let id_constant_name = param_id_constant_name(param.get_name());
    flines!(
        "Fw::CmdResponse _response{{}};
        |
        |this->m_paramLock.lock();
        |// Update the external parameter
        |FW_ASSERT(this->paramDelegatePtr != nullptr);
        |const Fw::SerializeStatus _stat = this->paramDelegatePtr->deserializeParam(
        |  static_cast<FwPrmIdType>(this->getIdBase()),
        |  {id_constant_name},
        |  Fw::ParamValid::VALID,
        |  val
        |);
        |// Set response and update component state
        |if (_stat == Fw::FW_SERIALIZE_OK) {{
        |  {}
        |  _response = Fw::CmdResponse::OK;
        |}}
        |else {{
        |  {}
        |  _response = Fw::CmdResponse::VALIDATION_ERROR;
        |}}
        |this->m_paramLock.unlock();
        |
        |// Call notifier
        |if (_response == Fw::CmdResponse::OK) {{
        |  this->parameterUpdated({id_constant_name});
        |}}
        |return _response;",
        set_validity_flag(param, "VALID"),
        set_validity_flag(param, "INVALID")
    )
}

fn write_setter_body_for_internal_param(c: &ComponentCppWriterUtils, param: &Param) -> Vec<Line> {
    let name = param.get_name();
    flines!(
        "{} _localVal{{}};
        |const Fw::SerializeStatus _stat = val.deserializeTo(_localVal);
        |if (_stat != Fw::FW_SERIALIZE_OK) {{
        |  return Fw::CmdResponse::VALIDATION_ERROR;
        |}}
        |
        |// Assign value only if successfully deserialized
        |this->m_paramLock.lock();
        |this->{} = _localVal;
        |this->{} = Fw::ParamValid::VALID;
        |this->m_paramLock.unlock();
        |
        |// Call notifier
        |this->parameterUpdated({});
        |return Fw::CmdResponse::OK;
        |",
        param_type(c, param),
        param_variable_name(name),
        param_validity_flag_name(name),
        param_id_constant_name(name)
    )
}
