//! Translates array XML: ports `codegen/XmlFppWriter/ArrayXmlFppWriter.scala`.

use crate::xml::Node;
use crate::xml_fpp_writer::{File, Result, construct_note, fpp_builder, tu_member_list};
use fpp_ast::{DefArray, Expr, ExprKind, ModuleMember, TypeName};

/// Translates an array XML file.
pub fn write_file(file: &File) -> Result<Vec<ModuleMember>> {
    let array = def_array(file)?;
    Ok(tu_member_list(vec![ModuleMember::DefArray(array)], file))
}

/// Translates a block of default values from XML to FPP.
fn translate_defaults(
    file: &File,
    node: &Node,
    tn: &TypeName,
) -> Result<(Option<Expr>, Vec<String>)> {
    let values: Vec<String> = node.children_named("value").map(Node::text).collect();
    // The reference translates the values from the last one to the first one
    // and stops at one that it cannot translate
    let mut elements = Some(Vec::new());
    for value in values.iter().rev() {
        match (
            fpp_builder::translate_value(file, value, tn)?,
            &mut elements,
        ) {
            (Some(element), Some(elements)) => elements.push(element),
            _ => {
                elements = None;
                break;
            }
        }
    }
    Ok(match elements {
        Some(mut elements) => {
            elements.reverse();
            let array = fpp_builder::expr(ExprKind::Array(elements));
            (Some(array), Vec::new())
        }
        None => {
            let s = format!("could not translate array value [ {} ]", values.join(", "));
            (None, vec![construct_note(&s)])
        }
    })
}

/// Translates the array definition.
fn def_array(file: &File) -> Result<DefArray> {
    let name = file.get_attribute(&file.elem, "name")?;
    let comment = file.get_comment(&file.elem)?;
    let xml_size = file.get_single_child(&file.elem, "size")?;
    let xml_elt_type = file.get_single_child(&file.elem, "type")?;
    let elt_type = file.translate_type(&xml_elt_type.text(), xml_elt_type)?;
    let xml_default = file.get_single_child(&file.elem, "default")?;
    let xml_format = file.get_single_child(&file.elem, "format")?;
    let (default, mut note) = translate_defaults(file, xml_default, &elt_type)?;
    let (format, note2) = fpp_builder::translate_format_opt(Some(&xml_format.text()));
    note.extend(note2);
    note.extend(comment);
    Ok(DefArray {
        node_id: fpp_builder::annotated_node((note, Vec::new())),
        name: fpp_builder::name(name),
        size: fpp_builder::literal_int(xml_size.text()),
        elt_type,
        default,
        format: format.map(fpp_builder::lit_string),
        is_dictionary_def: false,
    })
}
