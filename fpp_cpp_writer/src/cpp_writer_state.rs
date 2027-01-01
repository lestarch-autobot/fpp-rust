//! The state of the C++ writer (`CppWriterState.scala`): the analysis, the
//! options of the tool, and the names, namespaces, include guards and include
//! paths that follow from them.

use crate::compute_cpp_files::file_names;
use fpp_analysis::semantics::{StateMachine, Symbol, SymbolInterface, Type, Value};
use fpp_analysis::{Analysis, UsedSymbols};
use fpp_core::{File, Span};
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};
use std::sync::Arc;

/// C++ writer state.
pub struct CppWriterState<'a> {
    /// The result of semantic analysis. It is mutable because resolving used
    /// symbols needs scratch space in the analysis.
    pub a: &'a mut Analysis,
    /// The output directory.
    pub dir: String,
    /// The include guard prefix.
    pub guard_prefix: Option<String>,
    /// The include path prefixes.
    pub path_prefixes: Vec<String>,
    /// The name of the tool using the C++ writer.
    pub tool_name: Option<String>,
    /// The generated files, by name, each with the location of the definition
    /// it is generated from, if it has one.
    pub location_map: BTreeMap<String, Option<Span>>,
}

impl<'a> CppWriterState<'a> {
    /// The state for an analysis, with the default options: output to the
    /// current directory, no guard prefix and no path prefixes.
    pub fn new(a: &'a mut Analysis) -> CppWriterState<'a> {
        CppWriterState {
            a,
            dir: ".".to_string(),
            guard_prefix: None,
            path_prefixes: Vec::new(),
            tool_name: None,
            location_map: BTreeMap::new(),
        }
    }

    /// Remove the longest path prefix from a path.
    pub fn remove_longest_path_prefix(&self, path: &Path) -> PathBuf {
        remove_longest_prefix(&self.path_prefixes, path)
    }

    /// The path of a file, absolute and normalized, with prefixes removed.
    pub fn get_relative_path(&self, file_name: &str) -> PathBuf {
        self.remove_longest_path_prefix(&File::get_path(file_name))
    }

    /// The include guard of the file-level name `name`, from the guard prefix
    /// or else the path of the current directory.
    pub fn include_guard_from_prefix(&self, name: &str) -> String {
        let raw_prefix = match &self.guard_prefix {
            Some(prefix) => prefix.clone(),
            None => path_string(&self.get_relative_path(".")),
        };
        let prefix = ident_from_text(&raw_prefix);
        if prefix.is_empty() {
            format!("{name}_HPP")
        } else {
            format!("{prefix}_{name}_HPP")
        }
    }

    /// The C++ identifier made from the qualified name of a symbol.
    pub fn ident_from_qualified_symbol_name(&self, symbol: &Symbol) -> String {
        ident_from_qualified_name(&self.a.get_qualified_name(symbol))
    }

    /// The include guard `<namespace>_<name>_HPP` of a symbol.
    pub fn include_guard_from_qualified_name(&self, symbol: &Symbol, name: &str) -> String {
        self.include_guard_with_extension(symbol, name, "HPP")
    }

    /// The include guard of a symbol for a header with the given extension,
    /// in upper case (`HPP`, `H`).
    pub fn include_guard_with_extension(
        &self,
        symbol: &Symbol,
        name: &str,
        header_extension: &str,
    ) -> String {
        let names = self.get_namespace_ident_list(symbol);
        if names.is_empty() {
            format!("{name}_{header_extension}")
        } else {
            format!("{}_{name}_{header_extension}", names.join("_"))
        }
    }

    /// The C++ namespace of a symbol, if it is in one.
    pub fn get_namespace(&self, symbol: &Symbol) -> Option<String> {
        let names = self.get_namespace_ident_list(symbol);
        (!names.is_empty()).then(|| names.join("::"))
    }

    /// The identifiers of the C++ namespace of a symbol, outermost first.
    pub fn get_namespace_ident_list(&self, symbol: &Symbol) -> Vec<String> {
        self.qualifying_ident_list(symbol.parent(self.a))
    }

    /// The unqualified C++ name of a symbol. A symbol defined in a component
    /// or a state machine has the name of that definition as a prefix.
    pub fn get_name(&self, symbol: &Symbol) -> String {
        let name = symbol.unqualified_name();
        match symbol.parent(self.a) {
            Some(component @ Symbol::Component(_)) => {
                format!("{}_{name}", component.unqualified_name())
            }
            Some(state_machine @ Symbol::StateMachine(_)) => {
                format!("{}_{name}", self.get_name(state_machine))
            }
            _ => name.to_string(),
        }
    }

    /// Write an FPP symbol as a qualified C++ name.
    pub fn write_symbol(&self, symbol: &Symbol) -> String {
        let mut names = self.qualifying_ident_list(symbol.parent(self.a));
        names.push(self.get_name(symbol));
        names.join("::")
    }

    /// Write an FPP symbol as a C++ identifier.
    pub fn write_symbol_as_ident(&self, symbol: &Symbol) -> String {
        self.write_symbol(symbol).replace("::", "_")
    }

    /// The C++ names that qualify a definition in `symbol`, outermost first.
    /// Components and state machines are not namespaces: their names are
    /// prefixes of the names of their members (see [`Self::get_name`]).
    fn qualifying_ident_list(&self, symbol: Option<&Symbol>) -> Vec<String> {
        let mut names = Vec::new();
        let mut current = symbol;
        while let Some(symbol) = current {
            if !matches!(symbol, Symbol::Component(_) | Symbol::StateMachine(_)) {
                names.push(symbol.unqualified_name().to_string());
            }
            current = symbol.parent(self.a);
        }
        names.reverse();
        names
    }

    /// The path of the file `file_name` in the directory where a symbol is
    /// defined, with prefixes removed.
    pub fn get_neighbor_path(&self, symbol: &Symbol, file_name: &str) -> String {
        let dir = symbol.get_loc().tu_location().get_dir_path();
        path_string(&self.remove_longest_path_prefix(&dir.join(file_name)))
    }

    /// The include path of the hpp file of a symbol, given its base name.
    pub fn get_include_path(&self, symbol: &Symbol, file_name_base: &str) -> String {
        self.get_include_path_with_extension(symbol, file_name_base, "hpp")
    }

    /// The include path of a header of a symbol, given its base name and
    /// extension.
    pub fn get_include_path_with_extension(
        &self,
        symbol: &Symbol,
        file_name_base: &str,
        header_extension: &str,
    ) -> String {
        format!(
            "{}.{header_extension}",
            self.get_neighbor_path(symbol, file_name_base)
        )
    }

    /// The include directives for the headers that define the symbols used
    /// by an autocoded file, in the order of the symbols.
    pub fn write_include_directives<'s>(
        &mut self,
        used_symbols: impl IntoIterator<Item = &'s Symbol>,
    ) -> Vec<String> {
        used_symbols
            .into_iter()
            .flat_map(|symbol| self.get_include_files(symbol))
            .map(|file| header_string(&file))
            .collect()
    }

    /// The headers that define a symbol.
    fn get_include_files(&mut self, symbol: &Symbol) -> Vec<String> {
        let name = self.get_name(symbol);
        let file_name_base = match symbol {
            Symbol::AbsType(_) => name,
            Symbol::AliasType(_) => file_names::get_alias_type(&name),
            Symbol::ArrayType(_) => file_names::get_array(&name),
            Symbol::VectorType(_) => file_names::get_vector(&name),
            Symbol::Component(_) => file_names::get_component(&name),
            Symbol::EnumType(_) => file_names::get_enum(&name),
            Symbol::Port(_) => file_names::get_port(&name),
            Symbol::StateMachine(def) => {
                file_names::get_state_machine(&name, StateMachine::get_symbol_kind(def))
            }
            Symbol::StructType(_) => file_names::get_struct(&name),
            Symbol::Topology(_) => file_names::get_topology(&name),
            // The headers that an interface or a type argument depends on are
            // the ones of the symbols it uses
            Symbol::Interface(_) | Symbol::TemplateTypeArg { .. } => {
                let used = UsedSymbols::shallow_of_symbol(self.a, symbol);
                return self.include_files_of_all(used);
            }
            Symbol::TemplateInterfaceArg { .. } => {
                let represented = self.a.get_represented_symbol(symbol.node()).cloned();
                return self.include_files_of_all(represented);
            }
            Symbol::Constant(_)
            | Symbol::EnumConstant(_)
            | Symbol::Module(_)
            | Symbol::ComponentInstance(_)
            | Symbol::Template(_)
            | Symbol::TemplateConstantArg { .. }
            | Symbol::System(_) => return Vec::new(),
        };
        vec![self.get_include_path(symbol, &file_name_base)]
    }

    fn include_files_of_all(&mut self, symbols: impl IntoIterator<Item = Symbol>) -> Vec<String> {
        symbols
            .into_iter()
            .flat_map(|symbol| self.get_include_files(&symbol))
            .collect()
    }

    /// Whether a type can be defined in a C header: a numeric type, or an
    /// alias outside any namespace of such a type.
    pub fn is_type_supported_in_c(&self, t: &Type) -> bool {
        match t {
            Type::Alias(alias) => {
                let symbol = Symbol::AliasType(alias.node.clone());
                symbol.parent(self.a).is_none() && self.is_type_supported_in_c(&alias.alias_type)
            }
            Type::PrimitiveInt(_) | Type::Float(_) => true,
            _ => false,
        }
    }
}

/// The type that represents the values of `t` in C++: the underlying type,
/// or for a range type that of its base type. The pinned reference writes a
/// range type as a class, which it is not in C++ (`U8::SERIALIZED_SIZE`), so
/// its C++ does not compile (docs/DEVIATIONS.md).
pub fn representation_type(t: &Arc<Type>) -> Arc<Type> {
    match &*Type::underlying_type(t) {
        Type::Range(range) => Type::underlying_type(&range.base_type),
        _ => Type::underlying_type(t),
    }
}

/// The value that value initialization gives an object of type `t` in C++.
/// For a range type that is the default value of its base type, which may not
/// be in the range.
pub fn value_initialized(t: &Arc<Type>) -> Option<Value> {
    match &*Type::underlying_type(t) {
        Type::Range(range) => range.base_type.default_value(),
        _ => t.default_value(),
    }
}

/// Whether `t` is a primitive type, which is not serializable.
pub fn is_primitive(t: &Arc<Type>) -> bool {
    representation_type(t).is_primitive()
}

/// Whether `t` is a string type.
pub fn is_string_type(t: &Arc<Type>) -> bool {
    matches!(*representation_type(t), Type::String(_))
}

/// An include directive for a user header.
pub fn header_string(s: &str) -> String {
    format!("#include \"{s}\"")
}

/// The C++ identifier made from a qualified FPP name (`A.B` is `A_B`).
pub fn ident_from_qualified_name(name: &str) -> String {
    name.replace('.', "_")
}

/// The C++ identifier made from a name qualifier.
pub fn ident_from_qualifier(qualifier: &[String]) -> String {
    qualifier.join("_")
}

/// Write a qualified FPP name as a qualified C++ name (`A.B` is `A::B`).
pub fn write_qualified_name(name: &str) -> String {
    name.replace('.', "::")
}

/// Replace each character that cannot be in an identifier with `_`. As the
/// reference does, this counts characters in UTF-16 code units.
fn ident_from_text(s: &str) -> String {
    s.chars()
        .map(|c| match c {
            'A'..='Z' | 'a'..='z' | '0'..='9' | '_' => c.to_string(),
            _ => "_".repeat(c.len_utf16()),
        })
        .collect()
}

fn path_string(path: &Path) -> String {
    path.to_string_lossy().into_owned()
}

/// Remove from `path` each prefix that it starts with, and keep the shortest
/// result (`File.removeLongestPrefix`).
fn remove_longest_prefix(prefixes: &[String], path: &Path) -> PathBuf {
    prefixes
        .iter()
        // `Paths.get(s)` of the reference
        .inspect(|prefix| fpp_core::require_native_path(prefix))
        .map(|prefix| match path.strip_prefix(prefix) {
            // As in Java, no path starts with the empty path
            Ok(rest) if !prefix.is_empty() => rest.to_path_buf(),
            _ => path.to_path_buf(),
        })
        .reduce(|p1, p2| {
            if name_count(&p1) < name_count(&p2) {
                p1
            } else {
                p2
            }
        })
        .unwrap_or_else(|| path.to_path_buf())
}

/// The number of names in a path, as Java counts them: the empty path has
/// one name.
fn name_count(path: &Path) -> usize {
    if path.as_os_str().is_empty() {
        return 1;
    }
    path.components()
        .filter(|c| matches!(c, std::path::Component::Normal(_)))
        .count()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_longest_matching_prefix_is_removed() {
        let prefixes = ["/a".to_string(), "/a/b/".to_string(), "/x".to_string()];
        let path = remove_longest_prefix(&prefixes, Path::new("/a/b/c/d.hpp"));
        assert_eq!(path, Path::new("c/d.hpp"));
    }

    #[test]
    fn a_path_without_a_matching_prefix_is_unchanged() {
        let prefixes = ["a".to_string(), String::new()];
        let path = remove_longest_prefix(&prefixes, Path::new("/a/b"));
        assert_eq!(path, Path::new("/a/b"));
        assert_eq!(remove_longest_prefix(&[], Path::new("/a")), Path::new("/a"));
    }

    #[test]
    fn a_prefix_equal_to_the_path_leaves_the_empty_path() {
        let prefixes = ["/a/b".to_string(), "/a".to_string()];
        let path = remove_longest_prefix(&prefixes, Path::new("/a/b"));
        assert_eq!(path, Path::new("b"));
    }

    #[test]
    fn identifiers_replace_other_characters() {
        assert_eq!(ident_from_text("/a-b/c_1.d"), "_a_b_c_1_d");
        assert_eq!(ident_from_text("\u{1F600}"), "__");
    }
}
