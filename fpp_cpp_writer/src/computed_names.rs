//! The names of the generated files (`fpp-filenames`, `fpp-depend -g`,
//! `fpp-to-cpp -n`).
//!
//! Ports `codegen/ComputeGeneratedFiles.scala`,
//! `codegen/CppWriter/Compute*CppFiles.scala` and
//! `codegen/DictionaryJsonWriter/ComputeDictionaryFiles.scala` of the Scala
//! implementation. Each computation walks the definitions of the translation
//! units and maps the name of each file to generate to the location of the
//! definition that generates it; two definitions that generate the same file
//! are an error.

use fpp_ast::{
    ComponentMember, DefComponent, DefStateMachine, ModuleMember, StateMachineMember,
    TopologyMember, TransUnit,
};
use fpp_core::{Span, Spanned};
use std::collections::BTreeMap;

/// The names of the generated C++ files (`ComputeCppFiles.FileNames`)
pub mod file_names {
    /// The C++ file name for generated constants
    pub const CONSTANTS: &str = "FppConstantsAc";

    /// The file name of the C++ type alias header. Also the name of the C
    /// header, if the alias supports being defined in one.
    pub fn alias_type(base_name: &str) -> String {
        format!("{base_name}AliasAc")
    }

    /// The C++ file name for a generated array
    pub fn array(base_name: &str) -> String {
        format!("{base_name}ArrayAc")
    }

    /// The C++ file name for a generated vector
    pub fn vector(base_name: &str) -> String {
        format!("{base_name}VectorAc")
    }

    /// The C++ file name for a generated component
    pub fn component(base_name: &str) -> String {
        format!("{base_name}ComponentAc")
    }

    /// The C++ file name for a generated component implementation template
    pub fn component_impl(base_name: &str) -> String {
        base_name.to_string()
    }

    /// The C++ file name for a generated enum
    pub fn enumeration(base_name: &str) -> String {
        format!("{base_name}EnumAc")
    }

    /// The C++ file name for a generated port
    pub fn port(base_name: &str) -> String {
        format!("{base_name}PortAc")
    }

    /// The C++ file name for an internal state machine: one that FPP defines
    pub fn internal_state_machine(base_name: &str) -> String {
        format!("{base_name}StateMachineAc")
    }

    /// The C++ file name for an external state machine: one defined outside
    /// of FPP
    pub fn external_state_machine(base_name: &str) -> String {
        base_name.to_string()
    }

    /// The C++ file name for a generated struct
    pub fn structure(base_name: &str) -> String {
        format!("{base_name}SerializableAc")
    }

    /// The C++ file name for a telemetry packet set
    pub fn tlm_packet_set(base_name: &str) -> String {
        format!("{base_name}TlmPacketsAc")
    }

    /// The C++ file name for a generated topology
    pub fn topology(base_name: &str) -> String {
        format!("{base_name}TopologyAc")
    }

    /// The C++ file name for a generated component Google Test harness base
    /// class
    pub fn component_gtest_base(base_name: &str) -> String {
        format!("{base_name}GTestBase")
    }

    /// The C++ file name for a generated component test harness base class
    pub fn component_tester_base(base_name: &str) -> String {
        format!("{base_name}TesterBase")
    }

    /// The C++ file name for a generated component test harness
    /// implementation class
    pub fn component_test_impl(base_name: &str) -> String {
        format!("{base_name}Tester")
    }

    /// The C++ file name for generated component test harness helpers
    pub fn component_test_helper(base_name: &str) -> String {
        format!("{base_name}TesterHelpers")
    }

    /// The C++ file name for a generated component main test harness class
    pub fn component_test_main(base_name: &str) -> String {
        format!("{base_name}TestMain")
    }

    /// The JSON file name for the dictionary of a topology
    pub fn topology_dictionary(base_name: &str) -> String {
        format!("{base_name}TopologyDictionary.json")
    }

    /// The JSON file name for the dictionary of a system
    pub fn system_dictionary(base_name: &str) -> String {
        format!("{base_name}SystemDictionary.json")
    }

    /// Whether the file name is the name of a tester helpers file
    pub fn is_tester_helpers(file_name: &str) -> bool {
        file_name.ends_with("TesterHelpers.cpp")
    }

    /// The endings of the names of generated templates, and the endings of
    /// the hand-coded files that the templates become
    const TEMPLATE_MAP: [(&str, &str); 5] = [
        ("TestMain.cpp", "TestMain.cpp"),
        ("Tester.cpp", "Tester.cpp"),
        ("Tester.hpp", "Tester.hpp"),
        (".template.cpp", ".cpp"),
        (".template.hpp", ".hpp"),
    ];

    /// Whether the file name is the name of a generated template
    pub fn is_template(file_name: &str) -> bool {
        TEMPLATE_MAP
            .iter()
            .any(|(template, _)| file_name.ends_with(template))
    }

    /// Convert the name of a file template to the name of the actual file
    pub fn convert_template_to_actual(file_name: &str) -> String {
        for (template, actual) in TEMPLATE_MAP {
            if let Some(stem) = file_name.strip_suffix(template) {
                return format!("{stem}{actual}");
            }
        }
        file_name.to_string()
    }
}

/// Whether the test helpers of a component are generated code or part of
/// the hand-coded test implementation (`CppWriter.TestHelperMode`)
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TestHelperMode {
    /// The test helpers are part of the autocode
    Auto,
    /// The test helpers are part of the implementation
    Manual,
}

impl TestHelperMode {
    /// The mode that the `--auto-test-helpers` option selects
    pub fn new(auto_test_helpers: bool) -> TestHelperMode {
        if auto_test_helpers {
            TestHelperMode::Auto
        } else {
            TestHelperMode::Manual
        }
    }
}

/// The kind of generated files to name
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Mode {
    /// Autocoded files: C++ and JSON dictionaries
    Autocode,
    /// Component implementation templates
    ImplTemplate,
    /// Autocoded C++ files for unit tests
    UnitTest(TestHelperMode),
    /// Unit test implementation templates
    UnitTestTemplate(TestHelperMode),
}

impl Mode {
    /// The mode that the `--template` and `--unit-test` options select
    /// (`CppWriter.getMode`)
    pub fn new(template: bool, unit_test: bool, test_helper_mode: TestHelperMode) -> Mode {
        match (template, unit_test) {
            (false, false) => Mode::Autocode,
            (true, false) => Mode::ImplTemplate,
            (false, true) => Mode::UnitTest(test_helper_mode),
            (true, true) => Mode::UnitTestTemplate(test_helper_mode),
        }
    }
}

/// The error of two definitions that generate the same file. It has been
/// reported as a diagnostic.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct DuplicateFile;

/// Compute the names of the files that `mode` generates for the translation
/// units, in alphabetical order.
///
/// The translation units must have their include specifiers resolved and
/// their state enums added. Definitions in expanded templates are named;
/// unexpanded templates generate no files.
pub fn generated_files(
    mode: Mode,
    tul: &[TransUnit],
    expansions: Expansions,
) -> Result<Vec<String>, DuplicateFile> {
    let mut cpp_files = Files::new("C++");
    cpp_files.expansions = expansions;
    let scope = Scope::default();
    for tu in tul {
        cpp_files.module_members(mode, &scope, &tu.0)?;
    }
    let mut out: Vec<String> = cpp_files.location_map.into_keys().collect();
    if mode == Mode::Autocode {
        let mut json_files = Files::new("JSON");
        json_files.expansions = expansions;
        for tu in tul {
            json_files.dictionary_module_members(&mut Vec::new(), false, &tu.0)?;
        }
        out.extend(json_files.location_map.into_keys());
        out.sort();
    }
    Ok(out)
}

/// Whether the analysis has entered the symbols of the definitions in
/// template expansions
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Expansions {
    /// It has (`ExpandSyntaxAndEnterSymbols`, as `fpp-depend` runs it)
    Entered,
    /// It has not: `fpp-filenames` of the reference runs `EnterSymbols`
    /// alone, which passes over a template expansion specifier. A
    /// definition in one then has no parent symbol, so its name has no
    /// prefix, whatever encloses it. `fpp-to-cpp` writes the files under
    /// the names with the prefix.
    NotEntered,
}

/// The definitions that enclose the definition visited
#[derive(Default)]
struct Scope {
    /// Whether the definitions have no parent symbol
    /// ([`Expansions::NotEntered`])
    no_parent: bool,
    /// The prefix of the C++ names of the definitions in a component or a
    /// state machine: the name of the component or the state machine, and an
    /// underscore
    prefix: String,
}

impl Scope {
    /// The C++ unqualified name of the definition named `name`
    /// (`CppWriterState.getName`)
    fn get_name(&self, name: &str) -> String {
        format!("{}{name}", self.prefix)
    }

    /// The scope of the members of a template expansion specifier
    fn expansion(&self, expansions: Expansions) -> Scope {
        let no_parent = self.no_parent || expansions == Expansions::NotEntered;
        Scope {
            no_parent,
            prefix: if no_parent {
                String::new()
            } else {
                self.prefix.clone()
            },
        }
    }

    /// The scope of the members of the component or state machine with the
    /// C++ name `name`
    fn enter(&self, name: &str) -> Scope {
        Scope {
            no_parent: self.no_parent,
            prefix: if self.no_parent {
                String::new()
            } else {
                format!("{name}_")
            },
        }
    }
}

/// A map from the names of the files to generate to the locations of the
/// definitions that generate them
struct Files {
    /// The kind of files named, as it appears in the error message
    kind: &'static str,
    expansions: Expansions,
    location_map: BTreeMap<String, Option<Span>>,
}

impl Files {
    fn new(kind: &'static str) -> Files {
        Files {
            kind,
            expansions: Expansions::Entered,
            location_map: BTreeMap::new(),
        }
    }

    /// Add a mapping for one file
    fn add_mapping(&mut self, file_name: String, loc: Option<Span>) -> Result<(), DuplicateFile> {
        if let (Some(Some(prev_loc)), Some(loc)) = (self.location_map.get(&file_name), loc) {
            loc.error(format!("duplicate {} file {file_name}", self.kind))
                .span_note(*prev_loc, "previous file would be generated here")
                .emit();
            return Err(DuplicateFile);
        }
        self.location_map.insert(file_name, loc);
        Ok(())
    }

    /// Add mappings for an hpp file and a cpp file
    fn add_mappings(&mut self, file_name: &str, loc: Option<Span>) -> Result<(), DuplicateFile> {
        self.add_mapping(format!("{file_name}.hpp"), loc)?;
        self.add_mapping(format!("{file_name}.cpp"), loc)
    }

    fn module_members(
        &mut self,
        mode: Mode,
        scope: &Scope,
        members: &[ModuleMember],
    ) -> Result<(), DuplicateFile> {
        for member in members {
            match member {
                ModuleMember::DefComponent(d) => self.def_component(mode, scope, d)?,
                ModuleMember::DefModule(d) => self.module_members(mode, scope, &d.members)?,
                ModuleMember::SpecTemplateExpand(e) => self.module_members(
                    mode,
                    &scope.expansion(self.expansions),
                    e.members.as_deref().unwrap_or_default(),
                )?,
                _ if mode != Mode::Autocode => {}
                ModuleMember::DefAliasType(d) => self.def_alias_type(scope, &d.name.data, d)?,
                ModuleMember::DefArray(d) => self.def_array(scope, &d.name.data, d)?,
                ModuleMember::DefVector(d) => self.def_vector(scope, &d.name.data, d)?,
                ModuleMember::DefConstant(_) => self.def_constant()?,
                ModuleMember::DefEnum(d) => self.def_enum(scope, &d.name.data, d)?,
                ModuleMember::DefPort(d) => {
                    let name = scope.get_name(&d.name.data);
                    self.add_mappings(&file_names::port(&name), Some(d.span()))?
                }
                ModuleMember::DefStateMachine(d) => self.def_state_machine(scope, d)?,
                ModuleMember::DefStruct(d) => self.def_struct(scope, &d.name.data, d)?,
                ModuleMember::DefTopology(d) if d.is_deployment => {
                    let name = &d.name.data;
                    self.add_mappings(&file_names::topology(name), Some(d.span()))?;
                    for member in &d.members {
                        if let TopologyMember::SpecTlmPacketSet(set) = member {
                            let name = format!("{name}_{}", set.name.data);
                            self.add_mappings(
                                &file_names::tlm_packet_set(&name),
                                Some(set.span()),
                            )?;
                        }
                    }
                }
                _ => {}
            }
        }
        Ok(())
    }

    fn def_component(
        &mut self,
        mode: Mode,
        scope: &Scope,
        d: &DefComponent,
    ) -> Result<(), DuplicateFile> {
        let name = scope.get_name(&d.name.data);
        let loc = Some(d.span());
        match mode {
            Mode::Autocode => {
                self.add_mappings(&file_names::component(&name), loc)?;
                let scope = scope.enter(&d.name.data);
                for member in &d.members {
                    match member {
                        ComponentMember::DefAliasType(d) => {
                            self.def_alias_type(&scope, &d.name.data, d)?
                        }
                        ComponentMember::DefArray(d) => self.def_array(&scope, &d.name.data, d)?,
                        ComponentMember::DefVector(d) => {
                            self.def_vector(&scope, &d.name.data, d)?
                        }
                        ComponentMember::DefConstant(_) => self.def_constant()?,
                        ComponentMember::DefEnum(d) => self.def_enum(&scope, &d.name.data, d)?,
                        ComponentMember::DefStateMachine(d) => self.def_state_machine(&scope, d)?,
                        ComponentMember::DefStruct(d) => {
                            self.def_struct(&scope, &d.name.data, d)?
                        }
                        _ => {}
                    }
                }
                Ok(())
            }
            Mode::ImplTemplate => {
                let file_name = file_names::component_impl(&name);
                self.add_mapping(format!("{file_name}.template.hpp"), loc)?;
                self.add_mapping(format!("{file_name}.template.cpp"), loc)
            }
            Mode::UnitTest(test_helper_mode) => {
                self.add_mappings(&file_names::component_gtest_base(&name), loc)?;
                self.add_mappings(&file_names::component_tester_base(&name), loc)?;
                match test_helper_mode {
                    TestHelperMode::Auto => self.add_mapping(
                        format!("{}.cpp", file_names::component_test_helper(&name)),
                        loc,
                    ),
                    TestHelperMode::Manual => Ok(()),
                }
            }
            Mode::UnitTestTemplate(test_helper_mode) => {
                self.add_mappings(&file_names::component_test_impl(&name), loc)?;
                if test_helper_mode == TestHelperMode::Manual {
                    self.add_mapping(
                        format!("{}.cpp", file_names::component_test_helper(&name)),
                        loc,
                    )?;
                }
                self.add_mapping(
                    format!("{}.cpp", file_names::component_test_main(&name)),
                    loc,
                )
            }
        }
    }

    fn def_state_machine(
        &mut self,
        scope: &Scope,
        d: &DefStateMachine,
    ) -> Result<(), DuplicateFile> {
        // An external state machine generates no files
        let Some(members) = &d.members else {
            return Ok(());
        };
        let name = scope.get_name(&d.name.data);
        self.add_mappings(&file_names::internal_state_machine(&name), Some(d.span()))?;
        let scope = scope.enter(&name);
        for member in members {
            match member {
                StateMachineMember::DefAliasType(d) => {
                    self.def_alias_type(&scope, &d.name.data, d)?
                }
                StateMachineMember::DefArray(d) => self.def_array(&scope, &d.name.data, d)?,
                StateMachineMember::DefVector(d) => self.def_vector(&scope, &d.name.data, d)?,
                StateMachineMember::DefConstant(_) => self.def_constant()?,
                StateMachineMember::DefEnum(d) => self.def_enum(&scope, &d.name.data, d)?,
                StateMachineMember::DefStruct(d) => self.def_struct(&scope, &d.name.data, d)?,
                _ => {}
            }
        }
        Ok(())
    }

    fn def_alias_type(
        &mut self,
        scope: &Scope,
        name: &str,
        node: &impl Spanned,
    ) -> Result<(), DuplicateFile> {
        let file_name = file_names::alias_type(&scope.get_name(name));
        self.add_mapping(format!("{file_name}.hpp"), Some(node.span()))
    }

    fn def_array(
        &mut self,
        scope: &Scope,
        name: &str,
        node: &impl Spanned,
    ) -> Result<(), DuplicateFile> {
        self.add_mappings(&file_names::array(&scope.get_name(name)), Some(node.span()))
    }

    fn def_vector(
        &mut self,
        scope: &Scope,
        name: &str,
        node: &impl Spanned,
    ) -> Result<(), DuplicateFile> {
        self.add_mappings(
            &file_names::vector(&scope.get_name(name)),
            Some(node.span()),
        )
    }

    fn def_constant(&mut self) -> Result<(), DuplicateFile> {
        self.add_mappings(file_names::CONSTANTS, None)
    }

    fn def_enum(
        &mut self,
        scope: &Scope,
        name: &str,
        node: &impl Spanned,
    ) -> Result<(), DuplicateFile> {
        self.add_mappings(
            &file_names::enumeration(&scope.get_name(name)),
            Some(node.span()),
        )
    }

    fn def_struct(
        &mut self,
        scope: &Scope,
        name: &str,
        node: &impl Spanned,
    ) -> Result<(), DuplicateFile> {
        self.add_mappings(
            &file_names::structure(&scope.get_name(name)),
            Some(node.span()),
        )
    }

    /// Add the mappings for the JSON dictionaries of the deployments and
    /// systems in `members`, which the modules named `module_names` enclose
    /// (none where the definitions have no parent symbol:
    /// [`Expansions::NotEntered`])
    fn dictionary_module_members<'a>(
        &mut self,
        module_names: &mut Vec<&'a str>,
        no_parent: bool,
        members: &'a [ModuleMember],
    ) -> Result<(), DuplicateFile> {
        for member in members {
            match member {
                ModuleMember::DefModule(d) if no_parent => {
                    self.dictionary_module_members(module_names, no_parent, &d.members)?;
                }
                ModuleMember::DefModule(d) => {
                    module_names.push(&d.name.data);
                    self.dictionary_module_members(module_names, no_parent, &d.members)?;
                    module_names.pop();
                }
                ModuleMember::SpecTemplateExpand(e) => {
                    let members = e.members.as_deref().unwrap_or_default();
                    if self.expansions == Expansions::NotEntered {
                        self.dictionary_module_members(&mut Vec::new(), true, members)?
                    } else {
                        self.dictionary_module_members(module_names, no_parent, members)?
                    }
                }
                ModuleMember::DefTopology(d) if d.is_deployment => self.add_mapping(
                    file_names::topology_dictionary(&d.name.data),
                    Some(d.span()),
                )?,
                ModuleMember::DefSystem(d) => {
                    let mut names = module_names.clone();
                    names.push(&d.name.data);
                    self.add_mapping(
                        file_names::system_dictionary(&names.join("_")),
                        Some(d.span()),
                    )?
                }
                _ => {}
            }
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::file_names::*;

    #[test]
    fn templates_convert_to_actual_files() {
        assert!(is_template("C.template.hpp"));
        assert!(is_template("CTester.cpp"));
        assert!(is_template("CTestMain.cpp"));
        assert!(!is_template("CTesterBase.cpp"));
        assert!(!is_template("CTesterHelpers.cpp"));
        assert_eq!(convert_template_to_actual("C.template.cpp"), "C.cpp");
        assert_eq!(convert_template_to_actual("C.template.hpp"), "C.hpp");
        assert_eq!(convert_template_to_actual("CTester.hpp"), "CTester.hpp");
        assert_eq!(
            convert_template_to_actual("CComponentAc.cpp"),
            "CComponentAc.cpp"
        );
    }

    #[test]
    fn tester_helpers_are_recognized() {
        assert!(is_tester_helpers("CTesterHelpers.cpp"));
        assert!(!is_tester_helpers("CTesterHelpers.hpp"));
    }
}
