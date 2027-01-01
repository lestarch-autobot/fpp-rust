//! Writes location specifiers for the definitions of a model (`fpp-locate-defs`).
//!
//! Ports `codegen/LocateDefsFppWriter.scala` of the Scala implementation, and
//! the part of `codegen/FppWriter.scala` that writes a location specifier,
//! which `fpp-locate-uses` shares.

use fpp_ast::{
    ComponentMember, DefComponent, DefStateMachine, ModuleMember, SpecLocKind, StateMachineMember,
    TransUnit,
};
use fpp_codegen::{IndentMode, Line, line, lines};
use fpp_core::{Span, Spanned};
use std::path::{Component, Path, PathBuf};

/// A location specifier to write: `locate <kind> <symbol> at "<path>"`
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LocationSpecifier<'a> {
    /// The kind of definition located
    pub kind: SpecLocKind,
    /// The identifiers of the qualified name of the definition
    pub name: Vec<&'a str>,
    /// Whether the name is written in absolute form, with a leading dot
    pub is_absolute: bool,
    /// The location of the definition
    pub span: Span,
    /// Whether the definition is a dictionary definition
    pub is_dictionary_def: bool,
}

impl LocationSpecifier<'_> {
    /// Write the specifier as FPP source, with the path of the file of the
    /// definition relative to `base_dir`, or to the current directory if there
    /// is no base directory. A definition read from standard input has no
    /// location specifier.
    pub fn write(&self, base_dir: Option<&str>) -> Vec<Line> {
        let uri = self.span.file().uri();
        if !Path::new(&uri).is_absolute() {
            return Vec::new();
        }
        let base_dir_path = fpp_core::File::get_path(base_dir.unwrap_or(""));
        let relative_path = relativize(&base_dir_path, Path::new(&uri));
        let name = self
            .name
            .iter()
            .map(|id| ident(id))
            .collect::<Vec<_>>()
            .join(".");
        let dot = if self.is_absolute { "." } else { "" };
        let dictionary = if self.is_dictionary_def {
            "dictionary "
        } else {
            ""
        };
        Line::join_lists(
            IndentMode::Indent,
            lines(&format!("locate {dictionary}{} {dot}{name}", self.kind)),
            " at ",
            string(&relative_path.to_string_lossy()),
        )
    }
}

/// Write an identifier, escaping it if it is a reserved word
fn ident(id: &str) -> String {
    fpp_lexer::escaped_identifier(id)
}

/// Write a string literal: on one line if the string has one line
fn string(s: &str) -> Vec<Line> {
    let escaped = s.replace('\\', "\\\\").replace('"', "\\\"");
    // As `String.split` in Java does, drop the trailing empty strings
    let mut parts: Vec<&str> = escaped.split('\n').collect();
    while parts.last() == Some(&"") {
        parts.pop();
    }
    match parts.as_slice() {
        [] => lines("\"\""),
        [s] => vec![line(format!("\"{s}\""))],
        ss => {
            let mut out = lines("\"\"\"");
            out.extend(ss.iter().map(|s| line(*s)));
            out.extend(lines("\"\"\""));
            out
        }
    }
}

/// The path of `path` relative to the directory `base`, as
/// `java.nio.file.Path.relativize` computes it for two absolute, normalized
/// paths
fn relativize(base: &Path, path: &Path) -> PathBuf {
    let base: Vec<Component> = base.components().collect();
    let target: Vec<Component> = path.components().collect();
    let common = base.iter().zip(&target).take_while(|(a, b)| a == b).count();
    let mut out = PathBuf::new();
    for _ in common..base.len() {
        out.push("..");
    }
    for component in &target[common..] {
        out.push(component);
    }
    out
}

/// The state of the writer
struct State<'a> {
    /// The base directory for constructing location specifiers
    base_dir: Option<&'a str>,
    /// The names of the enclosing definitions, outermost first
    scope_name_list: Vec<&'a str>,
}

/// Write the location specifiers of the definitions of a translation unit,
/// one per line, with paths relative to `base_dir`
pub fn trans_unit(base_dir: Option<&str>, tu: &TransUnit) -> Vec<Line> {
    let mut s = State {
        base_dir,
        scope_name_list: Vec::new(),
    };
    let mut out = Vec::new();
    module_members(&mut s, &tu.0, &mut out);
    out
}

fn module_members<'a>(s: &mut State<'a>, members: &'a [ModuleMember], out: &mut Vec<Line>) {
    use SpecLocKind::*;
    for member in members {
        match member {
            ModuleMember::DefAbsType(d) => write(s, Type, &d.name.data, d, false, out),
            ModuleMember::DefAliasType(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            ModuleMember::DefArray(d) => write(s, Type, &d.name.data, d, d.is_dictionary_def, out),
            ModuleMember::DefVector(d) => write(s, Type, &d.name.data, d, d.is_dictionary_def, out),
            ModuleMember::DefComponent(d) => def_component(s, d, out),
            ModuleMember::DefComponentInstance(d) => {
                write(s, Instance, &d.name.data, d, false, out)
            }
            ModuleMember::DefConstant(d) => {
                write(s, Constant, &d.name.data, d, d.is_dictionary_def, out)
            }
            ModuleMember::DefEnum(d) => write(s, Type, &d.name.data, d, d.is_dictionary_def, out),
            ModuleMember::DefInterface(d) => write(s, Interface, &d.name.data, d, false, out),
            ModuleMember::DefModule(d) => {
                s.scope_name_list.push(&d.name.data);
                module_members(s, &d.members, out);
                s.scope_name_list.pop();
            }
            ModuleMember::DefModuleTemplate(d) => write(s, Template, &d.name.data, d, false, out),
            ModuleMember::DefPort(d) => write(s, Port, &d.name.data, d, false, out),
            ModuleMember::DefStateMachine(d) => def_state_machine(s, d, out),
            ModuleMember::DefStruct(d) => write(s, Type, &d.name.data, d, d.is_dictionary_def, out),
            ModuleMember::DefSystem(d) => write(s, System, &d.name.data, d, false, out),
            ModuleMember::DefTopology(d) => write(s, Instance, &d.name.data, d, false, out),
            // The definitions that an expansion generates are members of the
            // enclosing scope
            ModuleMember::SpecTemplateExpand(e) => {
                if let Some(members) = &e.members {
                    module_members(s, members, out);
                }
            }
            ModuleMember::SpecInclude(_) | ModuleMember::SpecLoc(_) => {}
        }
    }
}

fn def_component<'a>(s: &mut State<'a>, d: &'a DefComponent, out: &mut Vec<Line>) {
    use SpecLocKind::*;
    write(s, Component, &d.name.data, d, false, out);
    s.scope_name_list.push(&d.name.data);
    for member in &d.members {
        match member {
            ComponentMember::DefAbsType(d) => write(s, Type, &d.name.data, d, false, out),
            ComponentMember::DefAliasType(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            ComponentMember::DefArray(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            ComponentMember::DefVector(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            ComponentMember::DefConstant(d) => {
                write(s, Constant, &d.name.data, d, d.is_dictionary_def, out)
            }
            ComponentMember::DefEnum(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            ComponentMember::DefStateMachine(d) => def_state_machine(s, d, out),
            ComponentMember::DefStruct(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            _ => {}
        }
    }
    s.scope_name_list.pop();
}

fn def_state_machine<'a>(s: &mut State<'a>, d: &'a DefStateMachine, out: &mut Vec<Line>) {
    use SpecLocKind::*;
    write(s, StateMachine, &d.name.data, d, false, out);
    s.scope_name_list.push(&d.name.data);
    for member in d.members.iter().flatten() {
        match member {
            StateMachineMember::DefAbsType(d) => write(s, Type, &d.name.data, d, false, out),
            StateMachineMember::DefAliasType(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            StateMachineMember::DefArray(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            StateMachineMember::DefVector(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            StateMachineMember::DefConstant(d) => {
                write(s, Constant, &d.name.data, d, d.is_dictionary_def, out)
            }
            StateMachineMember::DefEnum(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            StateMachineMember::DefStruct(d) => {
                write(s, Type, &d.name.data, d, d.is_dictionary_def, out)
            }
            _ => {}
        }
    }
    s.scope_name_list.pop();
}

/// Write the location specifier of the definition `node`, named `name`, in
/// the scope of `s`
fn write<'a>(
    s: &State<'a>,
    kind: SpecLocKind,
    name: &'a str,
    node: &impl Spanned,
    is_dictionary_def: bool,
    out: &mut Vec<Line>,
) {
    let mut qualified_name = s.scope_name_list.clone();
    qualified_name.push(name);
    let spec = LocationSpecifier {
        kind,
        name: qualified_name,
        is_absolute: true,
        span: node.span().tu_location(),
        is_dictionary_def,
    };
    out.extend(spec.write(s.base_dir));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn relativize_matches_java() {
        let rel = |base: &str, path: &str| {
            relativize(Path::new(base), Path::new(path))
                .to_string_lossy()
                .into_owned()
        };
        assert_eq!(rel("/a/b", "/a/b/c.fpp"), "c.fpp");
        assert_eq!(rel("/a/b", "/a/c/d.fpp"), "../c/d.fpp");
        assert_eq!(rel("/a/b", "/x.fpp"), "../../x.fpp");
        assert_eq!(rel("/a/b", "/a/b"), "");
    }

    #[test]
    fn strings_are_escaped() {
        let text = |s: &str| {
            string(s)
                .iter()
                .map(|l| l.to_string())
                .collect::<Vec<_>>()
                .join("\n")
        };
        assert_eq!(text("a/b.fpp"), "\"a/b.fpp\"");
        assert_eq!(text("a\"b\\c"), "\"a\\\"b\\\\c\"");
        assert_eq!(text(""), "\"\"");
        assert_eq!(text("a\nb"), "\"\"\"\na\nb\n\"\"\"");
    }

    #[test]
    fn reserved_words_are_escaped() {
        assert_eq!(ident("topology"), "$topology");
        assert_eq!(ident("T"), "T");
    }
}
