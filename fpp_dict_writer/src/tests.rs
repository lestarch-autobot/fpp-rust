//! Unit tests of the encoder and the writer: they analyze a model given as
//! text on top of the framework definitions of `test_prelude.fpp` and look at
//! the dictionaries written for it.

use crate::encoder::DictionaryJsonEncoder;
use crate::json::Json;
use crate::{DictionaryError, DictionaryMetadata, write_dictionaries};
use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::SourceFile;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};

/// The framework definitions that a dictionary needs.
const PRELUDE: &str = include_str!("test_prelude.fpp");

/// A component with the ports that commands, events, telemetry, parameters
/// and data products need, and the members `members`; an instance `c` of it
/// in the deployment topology `T`.
fn deployment(members: &str) -> String {
    format!(
        "active component C {{
           async input port schedIn: Svc.Sched
           command recv port cmdIn
           command reg port cmdRegOut
           command resp port cmdResponseOut
           event port eventOut
           text event port textEventOut
           time get port timeGetOut
           telemetry port tlmOut
           param get port prmGetOut
           param set port prmSetOut
           product request port productRequestOut
           async product recv port productRecvIn
           product send port productSendOut
           {members}
         }}
         instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
         deployment topology T {{ instance c }}"
    )
}

/// A fresh directory for the files of one test.
fn scratch() -> PathBuf {
    static COUNT: AtomicUsize = AtomicUsize::new(0);
    let dir = std::env::temp_dir().join(format!(
        "fpp_dict_writer-test-{}-{}",
        std::process::id(),
        COUNT.fetch_add(1, Ordering::Relaxed)
    ));
    std::fs::create_dir_all(&dir).expect("the directory of the test can be created");
    dir
}

/// The metadata that the tests give a dictionary.
fn metadata() -> DictionaryMetadata {
    DictionaryMetadata {
        deployment_name: String::new(),
        project_version: "p1".to_string(),
        framework_version: "f1".to_string(),
        library_versions: vec!["l1".to_string(), "l2".to_string()],
        dictionary_spec_version: "1.0.0".to_string(),
    }
}

/// Analyze the valid model `source` and write its dictionaries into `dir`.
fn write(source: &str, dir: &Path) -> Result<(), DictionaryError> {
    with_analysis(source, |analysis, model| {
        write_dictionaries(analysis, &dir.to_string_lossy(), &metadata(), model)
    })
}

/// The encoding of the dictionary of topology `T` of the valid model `source`.
fn encoded(source: &str) -> Json {
    with_analysis(source, |analysis, _| {
        let dictionary = analysis
            .dictionary_map
            .iter()
            .find(|(topology, _)| analysis.get_qualified_name(topology) == "T")
            .expect("the model has a topology T")
            .1;
        DictionaryJsonEncoder::new(analysis, dictionary, &metadata()).dictionary_as_json()
    })
}

/// Analyze the valid model `source` and apply `f` to the analysis and to the
/// translation units of the model (without the framework definitions).
fn with_analysis<T>(source: &str, f: impl FnOnce(&Analysis, &[fpp_ast::TransUnit]) -> T) -> T {
    let mut diagnostics = vec![];
    let mut context =
        fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
    let result = fpp_core::run(&mut context, || {
        let mut tul = [("prelude.fpp", PRELUDE), ("model.fpp", source)]
            .map(|(name, text)| {
                let file = SourceFile::new(name, text.to_string());
                fpp_parser::parse(file, |parser| parser.trans_unit(), None)
            })
            .to_vec();
        let mut analysis = Analysis::new();
        analysis.dictionary_generation = true;
        let flow = CheckSemantics::tu_list(&mut analysis, fpp_fs::FsReader {}, &mut tul);
        assert!(flow.is_continue(), "the model is valid");
        f(&analysis, &tul[1..])
    });
    drop(context);
    assert_eq!(
        String::from_utf8_lossy(&diagnostics),
        "",
        "the model is valid"
    );
    result
}

/// The dictionary of topology `T` of the valid model `source`, with the
/// white space of the printer removed.
fn dictionary(source: &str) -> String {
    let dir = scratch();
    write(source, &dir).expect("the dictionary can be written");
    let text = std::fs::read_to_string(dir.join("TTopologyDictionary.json"))
        .expect("the dictionary of T is written");
    std::fs::remove_dir_all(dir).expect("the directory of the test can be removed");
    text.split_whitespace().collect()
}

#[test]
fn metadata_records_the_deployment_and_the_versions() {
    let json = dictionary(&deployment(""));
    assert!(json.contains(r#""deploymentName":"T""#), "{json}");
    assert!(json.contains(r#""projectVersion":"p1""#), "{json}");
    assert!(json.contains(r#""frameworkVersion":"f1""#), "{json}");
    assert!(json.contains(r#""libraryVersions":["l1","l2"]"#), "{json}");
    assert!(
        json.contains(r#""dictionarySpecVersion":"1.0.0""#),
        "{json}"
    );
}

#[test]
fn a_string_size_keeps_the_value_of_its_expression() {
    let json = dictionary(&format!(
        "enum E {{ A, B }}\n{}",
        deployment(
            "param P: string size 3.5 default \"x\"
             param Q: string size E.B default \"y\"
             param R: string size 4 default \"z\""
        )
    ));
    assert!(json.contains(r#""kind":"string","size":3.5}"#), "{json}");
    assert!(json.contains(r#""kind":"string","size":"E.B"}"#), "{json}");
    assert!(json.contains(r#""kind":"string","size":4}"#), "{json}");
}

#[test]
fn a_default_opcode_is_32_bits_wide_at_a_parameter() {
    let json = dictionary(&deployment(
        "sync command A opcode 0xFFFFFFFF
         param P: U32",
    ));
    // 0x100000000 becomes 0, which the base identifier 0x100 is added to
    assert!(json.contains(r#""name":"c.P_PRM_SET""#), "{json}");
    assert!(json.contains(r#""opcode":256,"#), "{json}");
    assert!(json.contains(r#""opcode":257,"#), "{json}");
}

#[test]
fn values_are_encoded_by_kind() {
    let json = dictionary(&format!(
        "enum E {{ A, B }}
         struct S {{ x: U32, y: [2] F32 }}
         dictionary constant i = 0xFFFFFFFFFFFFFFFF
         dictionary constant f = 0.1
         dictionary constant b = true
         dictionary constant s = \"a\\\"b\"
         dictionary constant e = E.B
         {}",
        deployment("param P: S")
    ));
    assert!(json.contains(r#""value":18446744073709551615"#), "{json}");
    assert!(json.contains(r#""value":0.1"#), "{json}");
    assert!(json.contains(r#""value":true"#), "{json}");
    assert!(json.contains(r#""value":"a\"b""#), "{json}");
    assert!(json.contains(r#""value":"E.B""#), "{json}");
    // The value of a member array is repeated for each element
    assert!(
        json.contains(r#""default":{"x":0,"y":[0.0,0.0]}"#),
        "{json}"
    );
}

#[test]
fn a_model_without_a_deployment_writes_nothing() {
    let dir = scratch();
    write("constant c = 0", &dir).expect("there is nothing to write");
    let files = std::fs::read_dir(&dir)
        .expect("the directory exists")
        .count();
    assert_eq!(files, 0);
    std::fs::remove_dir_all(dir).expect("the directory of the test can be removed");
}

#[test]
fn two_dictionaries_of_the_same_file_name_are_an_error() {
    let model = format!(
        "{}\nmodule M {{ deployment topology T {{ }} }}",
        deployment("")
    );
    let dir = scratch();
    match write(&model, &dir) {
        Err(DictionaryError::DuplicateJsonFile { file, .. }) => {
            assert_eq!(file, "TTopologyDictionary.json");
        }
        _ => panic!("the file name is reported as a duplicate"),
    }
    std::fs::remove_dir_all(dir).expect("the directory of the test can be removed");
}

#[test]
fn a_file_that_cannot_be_opened_is_reported_with_a_normalized_path() {
    let dir = scratch();
    std::fs::create_dir(dir.join("TTopologyDictionary.json")).expect("the obstacle is created");
    let unnormalized = dir.join("x").join("..").join(".");
    match write(&deployment(""), &unnormalized) {
        Err(DictionaryError::CannotOpenFile(path)) => {
            assert_eq!(path, dir.join("TTopologyDictionary.json"));
        }
        _ => panic!("the file cannot be opened"),
    }
    std::fs::remove_dir_all(dir).expect("the directory of the test can be removed");
}

/// A model with an enum, a struct with a member array, an alias, channels
/// with limits, an event and a telemetry packet set.
fn symbols_and_entries() -> String {
    let component = deployment(
        "telemetry t: F32 low { red -1, orange 0 } high { yellow 5.5 }
         telemetry u: T
         event ev(a: E) severity warning low format \"{}\" throttle 3",
    );
    let packets = "instance c
         telemetry packets P { packet One id 1 group 2 { c.t } } omit { c.u }";
    format!(
        "enum E : U8 {{ A = 1, B = 2 }} default B
         struct S {{ x: [3] U8, e: E }} default {{ x = 7 }}
         type T = S
         {}",
        component.replace("instance c }", &format!("{packets} }}"))
    )
}

#[test]
fn type_definitions_are_encoded_by_kind() {
    let json = dictionary(&symbols_and_entries());
    for expected in [
        r#"{"kind":"alias","qualifiedName":"T","type":{"name":"S","kind":"qualifiedIdentifier"},"underlyingType":{"name":"S","kind":"qualifiedIdentifier"}}"#,
        r#""enumeratedConstants":[{"name":"A","value":1},{"name":"B","value":2}],"default":"E.B""#,
        r#""representationType":{"name":"U8","kind":"integer","size":8,"signed":false}"#,
        r#""x":{"type":{"name":"U8","kind":"integer","size":8,"signed":false},"index":0,"size":3}"#,
        r#""e":{"type":{"name":"E","kind":"qualifiedIdentifier"},"index":1}"#,
        // The value of a member array is repeated for each element
        r#""default":{"x":[7,7,7],"e":"E.B"}"#,
    ] {
        assert!(json.contains(expected), "{expected} in {json}");
    }
}

#[test]
fn entries_have_identifiers_limits_and_throttles() {
    let json = dictionary(&symbols_and_entries());
    for expected in [
        r#""id":256,"telemetryUpdate":"always","limits":{"high":{"yellow":5.5},"low":{"red":-1,"orange":0}}"#,
        r#"{"name":"c.u","type":{"name":"T","kind":"qualifiedIdentifier"},"id":257,"telemetryUpdate":"always"}"#,
        r#"{"name":"c.ev","severity":"WARNING_LO","formalParams":[{"name":"a","type":{"name":"E","kind":"qualifiedIdentifier"},"ref":false}],"id":256,"format":"{}","throttle":{"count":3,"every":null}}"#,
    ] {
        assert!(json.contains(expected), "{expected} in {json}");
    }
}

#[test]
fn packet_sets_list_members_and_omitted_channels() {
    let json = dictionary(&symbols_and_entries());
    let expected = r#""telemetryPacketSets":[{"name":"P","members":[{"name":"One","id":1,"group":2,"members":["c.t"]}],"omitted":["c.u"]}]"#;
    assert!(json.contains(expected), "{json}");
}

#[test]
fn equal_type_definitions_appear_once() {
    // Both channels use the same types: each definition is listed once
    let json = dictionary(&format!(
        "struct S {{ x: U8 }}
         {}",
        deployment("telemetry t: S\n telemetry u: S")
    ));
    assert_eq!(json.matches(r#""qualifiedName":"S""#).count(), 1, "{json}");
}

#[test]
fn a_huge_member_array_is_not_held_in_memory() {
    // The encoding is a repetition, built in constant space; only hashing
    // and writing it take time in proportion to the size
    let source = format!(
        "struct S {{ x: [20000000] U8 }} default {{ x = 1 }}
         {}",
        deployment("telemetry t: S")
    );
    let json = encoded(&source);
    let text = format!("{json:?}");
    assert!(
        text.contains("Repeat(Number("),
        "{}",
        &text[..text.len().min(2000)]
    );
    assert!(text.contains("20000000)"));
}
