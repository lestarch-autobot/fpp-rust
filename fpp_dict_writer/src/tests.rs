//! Unit tests of the encoder and the writer: they analyze a model given as
//! text on top of the framework definitions of `test_prelude.fpp` and look at
//! the dictionaries written for it.

use crate::encoder::{DictionaryJsonEncoder, EncodeError};
use crate::json::{Json, OutOfMemoryError};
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
    try_encoded(source).expect("the dictionary is small")
}

/// Analyze the valid model `source` and apply `f` to the analysis and to the
/// translation units of the model (without the framework definitions).
fn with_analysis<T>(source: &str, f: impl FnOnce(&mut Analysis, &[fpp_ast::TransUnit]) -> T) -> T {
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
        f(&mut analysis, &tul[1..])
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

/// The encoding of the dictionary of topology `T` of the valid model
/// `source`, or the exception of the reference.
fn try_encoded(source: &str) -> Result<Json, EncodeError> {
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

#[test]
fn huge_arrays_are_not_held_in_memory() {
    // Every place where a value repeats: a member array, the default of an
    // array type, the same nested, and both combined. Each encoding is
    // built in constant space; hashing and writing take time in proportion
    // to the size
    for (types, run) in [
        (
            "struct S { x: [20000000] U8 } default { x = 1 }",
            "runs: [(Number(Integer(1)), 20000000)]",
        ),
        (
            "array S = [20000000] U8",
            "runs: [(Number(Integer(0)), 20000000)]",
        ),
        ("array A = [5000] U8; array S = [4000] A", ", 4000)]"),
        ("struct M { x: [5000] U8 }; array S = [4000] M", ", 4000)]"),
    ] {
        let json = encoded(&format!("{types}\n{}", deployment("telemetry t: S")));
        let text = format!("{json:?}");
        assert!(text.len() < 100_000, "{types}: {} bytes", text.len());
        assert!(text.contains(run), "{types}: {text}");
    }
}

#[test]
fn a_dictionary_that_no_heap_holds_is_a_heap_error() {
    // 10^18 numbers, more than the 2^43 values of `UNHOLDABLE_VALUES`: the
    // reference runs out of heap before it prints, on every heap
    let types = "array A0 = [1000000] U8; array A1 = [1000000] A0; array S = [1000000] A1";
    let source = format!("{types}\n{}", deployment("telemetry t: S"));
    let Err(EncodeError::HeapExhausted(OutOfMemoryError(exception))) = try_encoded(&source) else {
        panic!("{types}")
    };
    assert_eq!(exception, "java.lang.OutOfMemoryError: Java heap space");
}

#[test]
fn a_dictionary_longer_than_a_java_string_is_an_exception() {
    // 10^9 and 10^12 numbers: none is built, hashed or written
    for types in [
        "array A0 = [1000] U8; array A1 = [1000] A0; array S = [1000] A1",
        "struct S0 { x: [1000000] U8 }; struct S { x: [1000000] S0 }",
    ] {
        let source = format!("{types}\n{}", deployment("telemetry t: S"));
        let Err(EncodeError::TooLarge(OutOfMemoryError(exception))) = try_encoded(&source) else {
            panic!("{types}")
        };
        let message = "java.lang.OutOfMemoryError: Required length exceeds implementation limit";
        assert_eq!(exception, message, "{types}");
    }
    // The limit is half as large once a character is not in Latin-1
    let source = format!(
        "@ \u{2603}\nstruct S {{ x: [100000000] U8 }}\n{}",
        deployment("telemetry t: S")
    );
    let Err(EncodeError::TooLarge(OutOfMemoryError(exception))) = try_encoded(&source) else {
        panic!("UTF-16")
    };
    assert!(
        exception.starts_with("java.lang.OutOfMemoryError: UTF16 String size is 2147483639, "),
        "{exception}"
    );
    // The file is emptied, as by the reference, which opens it first
    let dir = scratch();
    let file = dir.join("TTopologyDictionary.json");
    std::fs::write(&file, "old").unwrap();
    let source = format!(
        "array A = [70000] U8; array S = [70000] A\n{}",
        deployment("telemetry t: S")
    );
    let error = write(&source, &dir).unwrap_err();
    assert!(matches!(error, DictionaryError::UncaughtException(_)));
    assert_eq!(std::fs::read(&file).unwrap(), b"");
    std::fs::remove_dir_all(dir).expect("the directory of the test can be removed");
}

#[test]
fn a_guarantee_of_the_analysis_that_does_not_hold_is_an_error() {
    let source = format!("array A = [3] U32\n{}", deployment("telemetry t: A"));
    with_analysis(&source, |analysis, _| {
        // What no model does: the types of the definitions are lost
        analysis.type_map.clear();
        let dictionary = analysis.dictionary_map.values().next().unwrap();
        let metadata = metadata();
        let encoder = DictionaryJsonEncoder::new(analysis, dictionary, &metadata);
        assert_eq!(
            encoder.dictionary_as_json(),
            Err(EncodeError::Internal(
                "a definition and a type name have a type".to_string()
            ))
        );
    });
}

/// Spec-derived: the schema is that of nasa/fpp
/// `vector-range-types-dictionary` (docs/V4.md).
#[test]
fn a_vector_type_has_its_maximum_size_and_its_length_type() {
    let json = dictionary(&format!(
        "@ few
         dictionary vector V = <3> U8 default < 1, 2 > format \"{{x}}\"
         module M {{ dictionary vector W = <2: U32> V }}
         {}",
        deployment("param P: V default < 7 >")
    ));
    for part in [
        r#"{"kind":"vector","qualifiedName":"V","maxSize":3,"elementType":{"name":"U8","kind":"integer","size":8,"signed":false},"lengthRepresentationType":{"name":"FwSizeStoreType","kind":"qualifiedIdentifier"},"default":[1,2],"format":"{x}","annotation":"few"}"#,
        r#"{"kind":"vector","qualifiedName":"M.W","maxSize":2,"elementType":{"name":"V","kind":"qualifiedIdentifier"},"lengthRepresentationType":{"name":"U32","kind":"integer","size":32,"signed":false},"default":[]}"#,
        r#""type":{"name":"V","kind":"qualifiedIdentifier"},"id":256,"default":[7]"#,
    ] {
        assert!(json.contains(part), "{part}\n{json}");
    }
}

/// Spec-derived: the reference has no encoding of a range type. The schema is
/// that of nasa/fpp `vector-range-types-dictionary` (docs/V4.md).
#[test]
fn a_range_type_has_its_base_type_and_its_bounds() {
    let json = dictionary(&format!(
        "module M {{ type B = F32 }}
         dictionary type A = U8 in [2, 10)
         dictionary array R = [2] M.B in (0.5, --)
         {}",
        deployment("param P: I16 in (--, -1] default -3")
    ));
    let u8_type = r#"{"name":"U8","kind":"integer","size":8,"signed":false}"#;
    let range = format!(
        r#"{{"name":"U8in[2,10)","kind":"range","baseType":{u8_type},"lowerBound":{{"value":2,"inclusive":true}},"upperBound":{{"value":10,"inclusive":false}}}}"#
    );
    assert!(
        json.contains(&format!(
            r#""qualifiedName":"A","type":{range},"underlyingType":{range}"#
        )),
        "{json}"
    );
    assert!(
        json.contains(
            r#""elementType":{"name":"M.Bin(0.5,--)","kind":"range","baseType":{"name":"M.B","kind":"qualifiedIdentifier"},"lowerBound":{"value":0.5,"inclusive":false}}"#
        ),
        "{json}"
    );
    assert!(
        json.contains(
            r#""type":{"name":"I16in(--,-1]","kind":"range","baseType":{"name":"I16","kind":"integer","size":16,"signed":true},"upperBound":{"value":-1,"inclusive":true}},"id":256,"default":-3"#
        ),
        "{json}"
    );
}
