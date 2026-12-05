//! Unit tests of the encoder and the writer: they analyze a model given as
//! text on top of the framework definitions of `test_prelude.fpp` and look at
//! the dictionaries written for it.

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

/// Analyze the valid model `source` and write its dictionaries into `dir`.
fn write(source: &str, dir: &Path) -> Result<(), DictionaryError> {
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
        let metadata = DictionaryMetadata {
            deployment_name: String::new(),
            project_version: "p1".to_string(),
            framework_version: "f1".to_string(),
            library_versions: vec!["l1".to_string(), "l2".to_string()],
            dictionary_spec_version: "1.0.0".to_string(),
        };
        write_dictionaries(&analysis, &dir.to_string_lossy(), &metadata, &tul[1..])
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
