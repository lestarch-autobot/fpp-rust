//! C++ for type aliases (`AliasCppWriter.scala`).
//!
//! An alias has a C++ header. An alias of a numeric type outside any
//! namespace also has a C header, which holds the definition; the C++ header
//! then includes it.

use crate::annotation_cpp_writer;
use crate::compute_cpp_files::{file_names, symbol_of};
use crate::cpp_doc::{CppDoc, LinesOutput, Member};
use crate::cpp_writer::{self, CppWriterResult};
use crate::cpp_writer_state::{CppWriterState, header_string};
use crate::type_cpp_writer;
use crate::utils::{lines_member, wrap_in_namespaces};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::{AliasType, Symbol, Type};
use fpp_ast::{AstNode, DefAliasType};
use fpp_codegen::{Line, add_blank_prefix, line, lines};
use std::sync::Arc;

/// Writes the headers of a type alias.
pub fn write(s: &mut CppWriterState, def: &DefAliasType) -> CppWriterResult {
    let used_symbols: Vec<Symbol> = UsedSymbols::shallow(s.a, def).into_iter().collect();
    let hpp_symbol_headers = s.write_include_directives(&used_symbols);
    let writer = AliasCppWriter::new(s, def, used_symbols, hpp_symbol_headers);
    cpp_writer::write_hpp_file(s, &writer.write_hpp())?;
    match writer.write_h() {
        Some(h_doc) => cpp_writer::write_hpp_file(s, &h_doc),
        None => Ok(()),
    }
}

struct AliasCppWriter<'a> {
    s: &'a CppWriterState<'a>,
    def: &'a DefAliasType,
    symbol: Symbol,
    name: String,
    file_name: String,
    /// The type that the alias names.
    alias_type: Arc<Type>,
    supported_c_header: bool,
    /// The symbols that the definition uses.
    used_symbols: Vec<Symbol>,
    /// The include directives of the C++ headers of the used symbols.
    hpp_symbol_headers: Vec<String>,
}

impl<'a> AliasCppWriter<'a> {
    fn new(
        s: &'a CppWriterState<'a>,
        def: &'a DefAliasType,
        used_symbols: Vec<Symbol>,
        hpp_symbol_headers: Vec<String>,
    ) -> AliasCppWriter<'a> {
        let symbol = symbol_of(s, def);
        let name = s.get_name(&symbol);
        let t = &s.a.type_map[&def.id()];
        let Type::Alias(AliasType { alias_type, .. }) = &**t else {
            panic!("internal error: the type of an alias definition is an alias type")
        };
        AliasCppWriter {
            s,
            def,
            file_name: file_names::get_alias_type(&name),
            symbol,
            name,
            alias_type: alias_type.clone(),
            supported_c_header: s.is_type_supported_in_c(t),
            used_symbols,
            hpp_symbol_headers,
        }
    }

    fn alias_type_name(&self) -> String {
        type_cpp_writer::get_name_with_string_type(self.s, &self.alias_type, "Fw::String")
    }

    fn create_cpp_doc(&self, members: Vec<Member>, extension: &str) -> CppDoc {
        let include_guard = self.s.include_guard_with_extension(
            &self.symbol,
            &self.file_name,
            &extension.to_ascii_uppercase(),
        );
        cpp_writer::create_cpp_doc_with_extensions(
            &format!("{} alias", self.name),
            &self.file_name,
            &include_guard,
            members,
            self.s.tool_name.as_deref(),
            extension,
            "cpp",
        )
    }

    fn write_hpp(&self) -> CppDoc {
        let namespaces = self.s.get_namespace_ident_list(&self.symbol);
        let mut members = vec![self.get_hpp_includes()];
        members.extend(wrap_in_namespaces(
            &namespaces,
            vec![self.get_hpp_definition()],
        ));
        self.create_cpp_doc(members, "hpp")
    }

    fn write_h(&self) -> Option<CppDoc> {
        self.supported_c_header.then(|| {
            let members = vec![self.get_h_includes(), self.get_h_definition()];
            self.create_cpp_doc(members, "h")
        })
    }

    /// The include directives of the C headers of the used symbols. In a C
    /// header every used symbol is a numeric type or an alias of one, and
    /// only an alias has a header.
    fn write_h_include_directives(&self) -> Vec<String> {
        self.used_symbols
            .iter()
            .filter(|symbol| matches!(symbol, Symbol::AliasType(_)))
            .map(|symbol| {
                let file_name = file_names::get_alias_type(&self.s.get_name(symbol));
                let path = self
                    .s
                    .get_include_path_with_extension(symbol, &file_name, "h");
                header_string(&path)
            })
            .collect()
    }

    fn get_h_includes(&self) -> Member {
        // Fw/FPrimeBasicTypes.hpp would be an include cycle
        let mut headers = vec![header_string("Fw/Types/BasicTypes.h")];
        headers.extend(self.write_h_include_directives());
        includes_member(headers)
    }

    fn get_hpp_includes(&self) -> Member {
        // Fw/Types/String.hpp includes Fw/Types/BasicTypes.h;
        // Fw/FPrimeBasicTypes.hpp would be an include cycle
        let standard_header = match &*self.alias_type {
            Type::String(_) => "Fw/Types/String.hpp",
            _ => "Fw/Types/BasicTypes.hpp",
        };
        let mut headers = vec![header_string(standard_header)];
        headers.extend(self.hpp_symbol_headers.iter().cloned());
        includes_member(headers)
    }

    fn get_hpp_definition(&self) -> Member {
        let name = &self.name;
        let content = if self.supported_c_header {
            // The C header defines the alias, with a typedef
            let path = self
                .s
                .get_include_path_with_extension(&self.symbol, &self.file_name, "h");
            lines(&format!("extern \"C\" {{\n{}\n}}", header_string(&path)))
        } else {
            let mut content = annotation_cpp_writer::write_pre_comment(self.def);
            content.push(line(format!("using {name} = {};", self.alias_type_name())));
            content
        };
        lines_member(add_blank_prefix(content), LinesOutput::Hpp)
    }

    fn get_h_definition(&self) -> Member {
        let name = &self.name;
        let type_name = self.alias_type_name();
        let mut content = annotation_cpp_writer::write_pre_comment(self.def);
        content.push(line(format!("typedef {type_name} {name};")));
        // The C format of a floating-point type is the same on all
        // platforms; the format of an integer type is a PRI macro
        if !matches!(&*self.alias_type, Type::Float(_)) {
            content.push(line(format!("#define PRI_{name} PRI_{type_name}")));
        }
        lines_member(add_blank_prefix(content), LinesOutput::Hpp)
    }
}

/// Include directives, sorted and without duplicates, after a blank line.
fn includes_member(mut headers: Vec<String>) -> Member {
    headers.sort();
    headers.dedup();
    let content: Vec<Line> = headers.into_iter().map(line).collect();
    lines_member(add_blank_prefix(content), LinesOutput::Hpp)
}

#[cfg(test)]
mod tests {
    use crate::test_support::{assert_has_lines, generate};

    #[test]
    fn an_alias_of_a_primitive_type_has_a_c_header() {
        let files = generate("type X = U16");
        assert_has_lines(
            &files["XAliasAc.h"],
            "typedef U16 X;\n#define PRI_X PRI_U16",
        );
        assert_has_lines(&files["XAliasAc.hpp"], "extern \"C\" {");
    }

    #[test]
    fn an_alias_of_a_string_type_has_no_c_header() {
        let files = generate(
            "type FwSizeStoreType = U16
             type Y = string size 4",
        );
        assert!(!files.contains_key("YAliasAc.h"));
        assert_has_lines(
            &files["YAliasAc.hpp"],
            "#include \"Fw/Types/String.hpp\"\n\nusing Y = Fw::String;",
        );
    }

    #[test]
    fn an_alias_of_a_struct_type_includes_its_header() {
        let files = generate(
            "struct T { x: U32 }
             type Z = T",
        );
        assert!(!files.contains_key("ZAliasAc.h"));
        assert!(files["ZAliasAc.hpp"].contains("TSerializableAc.hpp\"\n"));
        assert_has_lines(&files["ZAliasAc.hpp"], "using Z = T;");
    }
}
