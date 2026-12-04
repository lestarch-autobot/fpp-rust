//! Translates enum XML: ports `codegen/XmlFppWriter/EnumXmlFppWriter.scala`.

use crate::xml::Node;
use crate::xml_fpp_writer::{File, Result, fpp_builder, get_attribute_comment, tu_member_list};
use fpp_ast::{DefEnum, DefEnumConstant, ModuleMember};

/// Translates an enum XML file.
pub fn write_file(file: &File) -> Result<Vec<ModuleMember>> {
    let data = def_enum(file)?;
    Ok(tu_member_list(vec![ModuleMember::DefEnum(data)], file))
}

/// Translates the enum definition. F Prime XML has no annotation, default
/// value or representation type for it.
fn def_enum(file: &File) -> Result<DefEnum> {
    let name = file.get_attribute(&file.elem, "name")?;
    let constants = file
        .elem
        .children_named("item")
        .map(|constant| def_enum_constant(file, constant))
        .collect::<Result<_>>()?;
    Ok(DefEnum {
        node_id: fpp_builder::node(),
        name: fpp_builder::name(name),
        type_name: None,
        constants,
        default: None,
        is_dictionary_def: false,
    })
}

/// Translates an enum constant.
fn def_enum_constant(file: &File, constant: &Node) -> Result<DefEnumConstant> {
    let name = file.get_attribute(constant, "name")?;
    let value = file.get_attribute(constant, "value")?;
    let comment = get_attribute_comment(constant);
    Ok(DefEnumConstant {
        node_id: fpp_builder::annotated_node((Vec::new(), comment)),
        name: fpp_builder::name(name),
        value: Some(fpp_builder::literal_int(value)),
    })
}
