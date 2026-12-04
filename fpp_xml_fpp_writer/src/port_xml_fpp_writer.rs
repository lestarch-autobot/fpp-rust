//! Translates port XML: ports `codegen/XmlFppWriter/PortXmlFppWriter.scala`.

use crate::formal_params_xml_fpp_writer as formal_params;
use crate::xml_fpp_writer::{File, Result, fpp_builder, tu_member_list};
use fpp_ast::{DefPort, ModuleMember};

/// Translates a port XML file: the enums that its types define inline, then
/// the port.
pub fn write_file(file: &File) -> Result<Vec<ModuleMember>> {
    let enums = formal_params::def_enum_list(file, &file.elem)?;
    let port = def_port(file)?;
    let mut members: Vec<ModuleMember> = enums.into_iter().map(ModuleMember::DefEnum).collect();
    members.push(ModuleMember::DefPort(port));
    Ok(tu_member_list(members, file))
}

/// Translates the port.
fn def_port(file: &File) -> Result<DefPort> {
    let comment = file.get_comment(&file.elem)?;
    let name = file.get_attribute(&file.elem, "name")?;
    let params = formal_params::formal_param_list(file, &file.elem)?;
    let return_type = file
        .get_single_child_opt(&file.elem, "return")?
        .map(|child| formal_params::translate_type(file, child))
        .transpose()?;
    Ok(DefPort {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        name: fpp_builder::name(name),
        params,
        return_type,
    })
}
