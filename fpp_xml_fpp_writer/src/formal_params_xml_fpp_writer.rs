//! Translates formal parameters: ports
//! `codegen/XmlFppWriter/FormalParamsXmlFppWriter.scala`.

use crate::xml::Node;
use crate::xml_fpp_writer::{File, Result, fpp_builder, get_attribute_opt};
use fpp_ast::{DefEnum, FormalParam, FormalParamKind, FormalParamList, TypeName};

/// Translates the XML type in the attribute `type` of `node` to an FPP type
/// name.
pub fn translate_type(file: &File, node: &Node) -> Result<TypeName> {
    let xml_type = file.get_attribute(node, "type")?;
    file.translate_type(&xml_type, node)
}

/// Extracts a formal parameter.
fn formal_param(file: &File, node: &Node) -> Result<FormalParam> {
    let name = file.get_attribute(node, "name")?;
    let kind = match get_attribute_opt(node, "pass_by").as_deref() {
        Some("value") | None => FormalParamKind::Value,
        Some("reference") => FormalParamKind::Ref,
        Some(_) => return Err(file.invalid_attribute("pass_by", node)),
    };
    let type_name = translate_type(file, node)?;
    let comment = file.get_comment(node)?;
    Ok(FormalParam {
        node_id: fpp_builder::annotated_node((Vec::new(), comment)),
        kind,
        name: fpp_builder::name(name),
        type_name,
    })
}

/// Extracts enum definitions from argument and return types.
pub fn def_enum_list(file: &File, node: &Node) -> Result<Vec<DefEnum>> {
    let mut nodes: Vec<&Node> = match file.get_single_child_opt(node, "args")? {
        Some(args) => args.children_named("arg").collect(),
        None => Vec::new(),
    };
    nodes.extend(file.get_single_child_opt(node, "return")?);
    let enums: Vec<Option<DefEnum>> = nodes
        .into_iter()
        .map(|node| fpp_builder::def_enum_opt(file, node))
        .collect::<Result<_>>()?;
    Ok(enums.into_iter().flatten().collect())
}

/// Extracts formal parameters.
pub fn formal_param_list(file: &File, node: &Node) -> Result<FormalParamList> {
    match file.get_single_child_opt(node, "args")? {
        Some(child) => child
            .children_named("arg")
            .map(|arg| formal_param(file, arg))
            .collect(),
        None => Ok(Vec::new()),
    }
}
