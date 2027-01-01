//! The C++ constants file (`ConstantCppWriter.scala`).
//!
//! Only constants with a Boolean, numeric, enumerated or string value have a
//! C++ definition; array and struct constants have none.

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::{LinesOutput, Member, Namespace};
use crate::cpp_writer::{self, CppWriterResult, header_line};
use crate::cpp_writer_state::CppWriterState;
use crate::utils::lines_member;
use fpp_analysis::semantics::{Value, java_double_to_string};
use fpp_ast::{AstNode, ComponentMember, DefConstant, ModuleMember, StateMachineMember, TransUnit};
use fpp_codegen::{Line, indent_in, line, lines};

/// Writes the constants file `FppConstantsAc` for the constant definitions of
/// a list of translation units; nothing if there are none.
pub fn write(s: &mut CppWriterState, tul: &[TransUnit]) -> CppWriterResult {
    let constant_members: Vec<Member> =
        tul.iter().flat_map(|tu| module_members(s, &tu.0)).collect();
    if constant_members.is_empty() {
        return Ok(());
    }
    let file_name = file_names::CONSTANTS;
    let hpp_header_lines = vec![Line::blank(), header_line("Fw/Types/BasicTypes.hpp")];
    let path = s.get_relative_path(&format!("{file_name}.hpp"));
    let cpp_header_lines = vec![Line::blank(), header_line(&path.to_string_lossy())];
    let mut members = vec![
        lines_member(hpp_header_lines, LinesOutput::Hpp),
        lines_member(cpp_header_lines, LinesOutput::Cpp),
    ];
    members.extend(constant_members);
    let cpp_doc = cpp_writer::create_cpp_doc(
        "FPP constants",
        file_name,
        &s.include_guard_from_prefix(file_name),
        members,
        s.tool_name.as_deref(),
    );
    cpp_writer::write_cpp_doc(s, &cpp_doc, &[])
}

fn module_members(s: &CppWriterState, members: &[ModuleMember]) -> Vec<Member> {
    fpp_core::stack::grow(|| {
        members
            .iter()
            .flat_map(|member| match member {
                ModuleMember::DefConstant(def) => def_constant(s, def),
                ModuleMember::DefModule(def) => {
                    let members = module_members(s, &def.members);
                    if members.is_empty() {
                        Vec::new()
                    } else {
                        vec![Member::Namespace(Namespace {
                            name: def.name.data.clone(),
                            members,
                        })]
                    }
                }
                ModuleMember::SpecTemplateExpand(spec) => match &spec.members {
                    Some(members) => module_members(s, members),
                    None => Vec::new(),
                },
                ModuleMember::DefComponent(def) => def
                    .members
                    .iter()
                    .flat_map(|member| match member {
                        ComponentMember::DefConstant(def) => def_constant(s, def),
                        ComponentMember::DefStateMachine(def) => state_machine_members(s, def),
                        _ => Vec::new(),
                    })
                    .collect(),
                ModuleMember::DefStateMachine(def) => state_machine_members(s, def),
                _ => Vec::new(),
            })
            .collect()
    })
}

fn state_machine_members(s: &CppWriterState, def: &fpp_ast::DefStateMachine) -> Vec<Member> {
    def.members
        .iter()
        .flatten()
        .flat_map(|member| match member {
            StateMachineMember::DefConstant(def) => def_constant(s, def),
            _ => Vec::new(),
        })
        .collect()
}

/// The declaration of a constant in the hpp file and its definition, if it
/// needs one, in the cpp file.
fn def_constant(s: &CppWriterState, def: &DefConstant) -> Vec<Member> {
    let name = s.get_name(&symbol_of(s, def));
    let (hpp_lines, cpp_lines) = match &s.a.value_map[&def.id()] {
        Value::Boolean(b) => write_boolean_constant(&name, b.0),
        Value::EnumConstant(e) => write_int_constant(&name, &e.value.1.to_string()),
        Value::Integer(i) => write_int_constant(&name, &i.0.to_string()),
        Value::Float(f) => write_float_constant(&name, &java_double_to_string(f.decimal_value())),
        Value::String(string) => write_string_constant(&name, &string.0),
        Value::PrimitiveInteger(i) => write_int_constant(&name, &i.value.to_string()),
        _ => return Vec::new(),
    };
    let mut members = Vec::new();
    let mut hpp_content = vec![Line::blank()];
    hpp_content.extend(annotation_cpp_writer::write_pre_comment(def));
    hpp_content.extend(hpp_lines);
    members.push(lines_member(hpp_content, LinesOutput::Hpp));
    if !cpp_lines.is_empty() {
        let mut cpp_content = vec![Line::blank()];
        cpp_content.extend(cpp_lines);
        members.push(lines_member(cpp_content, LinesOutput::Cpp));
    }
    members
}

fn write_boolean_constant(name: &str, value: bool) -> (Vec<Line>, Vec<Line>) {
    (
        lines(&format!("extern const bool {name};")),
        lines(&format!("const bool {name} = {value};")),
    )
}

fn write_int_constant(name: &str, value: &str) -> (Vec<Line>, Vec<Line>) {
    let hpp_lines = vec![
        line("enum {"),
        indent_in(line(format!("{name} = {value}"))),
        line("};"),
    ];
    (hpp_lines, Vec::new())
}

fn write_float_constant(name: &str, value: &str) -> (Vec<Line>, Vec<Line>) {
    (
        lines(&format!("extern const F64 {name};")),
        lines(&format!("const F64 {name} = {value};")),
    )
}

fn write_string_constant(name: &str, value: &str) -> (Vec<Line>, Vec<Line>) {
    let value = value
        .replace('\\', "\\\\")
        .replace('"', "\\\"")
        .replace('\n', "\\n");
    (
        lines(&format!("extern const char *const {name};")),
        lines(&format!("const char *const {name} = \"{value}\";")),
    )
}

#[cfg(test)]
mod tests {
    use crate::test_support::{assert_has_lines, generate};

    #[test]
    fn integer_and_enumerated_constants_are_enumerators() {
        let files = generate(
            "enum E { A = 1 }
             constant c = 1
             constant g = E.A",
        );
        let hpp = &files["FppConstantsAc.hpp"];
        assert_has_lines(hpp, "enum {\nc = 1\n};");
        assert_has_lines(hpp, "enum {\ng = 1\n};");
    }

    #[test]
    fn other_constants_are_declared_and_defined() {
        let files = generate(
            "constant d = 1.5
             constant e = \"a\\\"b\"
             constant f = true",
        );
        assert_has_lines(
            &files["FppConstantsAc.hpp"],
            "extern const F64 d;\n\nextern const char *const e;\n\nextern const bool f;",
        );
        assert_has_lines(
            &files["FppConstantsAc.cpp"],
            "const F64 d = 1.5;\n\nconst char *const e = \"a\\\"b\";\n\nconst bool f = true;",
        );
    }

    #[test]
    fn no_constant_gives_no_file() {
        let files = generate("enum E { A }");
        assert!(!files.contains_key("FppConstantsAc.hpp"));
    }
}
