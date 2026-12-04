//! Writes C++ for the external parameter delegate of a component test
//! harness (`ExternalParameterDelegate` in
//! `ComponentTesterBaseWriter.scala`).

use super::utils::*;
use crate::annotation_cpp_writer;
use crate::component::utils::*;
use crate::cpp_doc::{Class, ClassMember, LinesOutput, SvQualifier, Type as CppType};
use crate::utils::{add_access_tag_and_comment, add_separated_pre_comment, lines_class_member};
use fpp_analysis::semantics::Param as FppParam;
use fpp_codegen::{Line, line, lines};

/// The name of the delegate class.
pub fn class_name(c: &ComponentCppWriterUtils) -> String {
    format!("{}ParamExternalDelegate", c.component_class_name)
}

/// The delegate class.
pub fn get_class_member(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    vec![ClassMember::Class(Class {
        comment: Some("External Parameter Delegate".to_string()),
        name: class_name(c),
        superclass_decls: Some("public Fw::ParamExternalDelegate".to_string()),
        members: [
            get_param_variable_members(c, "public", true),
            get_function_members(c),
        ]
        .concat(),
        is_final: false,
    })]
}

/// The validity flags and the variables of the external parameters, or of
/// the parameters that are not external.
pub fn get_param_variable_members(
    c: &ComponentCppWriterUtils,
    access_tag: &str,
    external: bool,
) -> Vec<ClassMember> {
    let params = || {
        c.sorted_params
            .iter()
            .map(|(_, param)| param)
            .filter(|param| param.is_external == external)
    };
    [
        add_access_tag_and_comment(
            access_tag,
            "Parameter validity flags",
            params().map(get_validity_flag_for_param).collect(),
            LinesOutput::Hpp,
            None,
        ),
        add_access_tag_and_comment(
            access_tag,
            "Parameter variables",
            params().map(|param| get_param_variable(c, param)).collect(),
            LinesOutput::Hpp,
            None,
        ),
    ]
    .concat()
}

fn get_param_variable(c: &ComponentCppWriterUtils, param: &FppParam) -> ClassMember {
    let param_type = c.write_param_type(&param.param_type, "Fw::ParamString");
    let mut content = add_separated_pre_comment(
        &format!("Parameter {}", param.get_name()),
        annotation_cpp_writer::as_string_opt(&*param.node).as_deref(),
    );
    content.push(line(format!(
        "{param_type} {};",
        param_variable_name(param.get_name())
    )));
    lines_class_member(content, LinesOutput::Hpp)
}

/// The body of a function that serializes or deserializes the external
/// parameter with the identifier `localId`.
fn switch_on_local_id(
    c: &ComponentCppWriterUtils,
    unused_params: &[&str],
    operation: &str,
) -> Vec<Line> {
    let mut body = vec![line("Fw::SerializeStatus stat;")];
    body.extend(unused_params.iter().map(|p| line(format!("(void) {p};"))));
    body.extend(lines(
        "
        |// Serialize the parameter based on ID
        |switch(localId)
        |{
        |",
    ));
    for (_, prm) in c.sorted_params.iter().filter(|(_, prm)| prm.is_external) {
        let name = prm.get_name();
        body.extend(lines(&format!(
            "  // {name}
            |  case {}::{}:
            |    stat = buff.{operation}(this->{});
            |    break;
            |",
            c.component_class_name,
            param_id_constant_name(name),
            param_variable_name(name)
        )));
    }
    body.extend(lines(
        "  default:
        |    // Unknown ID; should not have gotten here
        |    FW_ASSERT(false, static_cast<FwAssertArgType>(localId));
        |}
        |
        |return stat;
        |",
    ));
    body
}

fn get_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let deserialize_param = function_class_member(
        Some("Parameter deserialization function for external parameter unit testing".to_string()),
        "deserializeParam",
        vec![
            param(
                "const FwPrmIdType",
                "baseId",
                "The component base parameter ID to deserialize",
            ),
            param(
                "const FwPrmIdType",
                "localId",
                "The parameter local ID to deserialize",
            ),
            param(
                "const Fw::ParamValid",
                "prmStat",
                "The parameter validity status",
            ),
            param(
                "Fw::SerialBufferBase&",
                "buff",
                "The buffer containing the parameter to deserialize",
            ),
        ],
        CppType::new("Fw::SerializeStatus"),
        switch_on_local_id(c, &["baseId", "prmStat"], "deserializeTo"),
        SvQualifier::Override,
    );
    let serialize_param = const_function_class_member(
        Some("Parameter serialization function for external parameter unit testing".to_string()),
        "serializeParam",
        vec![
            param(
                "const FwPrmIdType",
                "baseId",
                "The component base parameter ID to serialize",
            ),
            param(
                "const FwPrmIdType",
                "localId",
                "The parameter local ID to serialize",
            ),
            param(
                "Fw::SerialBufferBase&",
                "buff",
                "The buffer to serialize the parameter into",
            ),
        ],
        CppType::new("Fw::SerializeStatus"),
        switch_on_local_id(c, &["baseId"], "serializeFrom"),
        SvQualifier::Override,
    );
    add_access_tag_and_comment(
        "public",
        "Unit test implementation of external parameter delegate serialization/deserialization",
        vec![deserialize_param, serialize_param],
        LinesOutput::Both,
        None,
    )
}
