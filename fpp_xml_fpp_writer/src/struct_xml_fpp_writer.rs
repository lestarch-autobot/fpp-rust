//! Translates serializable XML: ports
//! `codegen/XmlFppWriter/StructXmlFppWriter.scala`.

use crate::formal_params_xml_fpp_writer::translate_type;
use crate::xml::Node;
use crate::xml_fpp_writer::{
    File, Result, fpp_builder, get_attribute_comment, get_attribute_opt, tu_member_list,
};
use fpp_ast::{DefEnum, DefStruct, ModuleMember, StructTypeMember};

/// Translates a serializable XML file: the enums that its members define
/// inline, then the struct.
pub fn write_file(file: &File) -> Result<Vec<ModuleMember>> {
    let enums = def_enum_list(file)?;
    let def_struct = def_struct(file)?;
    let mut members: Vec<ModuleMember> = enums.into_iter().map(ModuleMember::DefEnum).collect();
    members.push(ModuleMember::DefStruct(def_struct));
    Ok(tu_member_list(members, file))
}

/// Extracts a struct type member.
fn struct_type_member(file: &File, node: &Node) -> Result<StructTypeMember> {
    file.get_attribute(&file.elem, "name")?;
    let member_name = file.get_attribute(node, "name")?;
    let member_type = translate_type(file, node)?;
    let size = get_attribute_opt(node, "array_size");
    let xml_format = get_attribute_opt(node, "format");
    let (format, pre) = fpp_builder::translate_format_opt(xml_format.as_deref());
    let post = get_attribute_comment(node);
    Ok(StructTypeMember {
        node_id: fpp_builder::annotated_node((pre, post)),
        name: fpp_builder::name(member_name),
        size: size.map(fpp_builder::literal_int),
        type_name: member_type,
        format: format.map(fpp_builder::lit_string),
    })
}

/// Extracts enum definitions from struct members.
fn def_enum_list(file: &File) -> Result<Vec<DefEnum>> {
    let child = file.get_single_child(&file.elem, "members")?;
    let enums: Vec<Option<DefEnum>> = child
        .children_named("member")
        .map(|member| fpp_builder::def_enum_opt(file, member))
        .collect::<Result<_>>()?;
    Ok(enums.into_iter().flatten().collect())
}

/// Translates the struct type.
fn def_struct(file: &File) -> Result<DefStruct> {
    let comment = file.get_comment(&file.elem)?;
    let struct_name = file.get_attribute(&file.elem, "name")?;
    let members = file
        .get_single_child(&file.elem, "members")?
        .children_named("member")
        .map(|member| struct_type_member(file, member))
        .collect::<Result<_>>()?;
    Ok(DefStruct {
        node_id: fpp_builder::annotated_node((comment, Vec::new())),
        name: fpp_builder::name(struct_name),
        members,
        default: None,
        is_dictionary_def: false,
    })
}
