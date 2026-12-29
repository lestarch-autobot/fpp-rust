//! The ids of the elements of a diagram (findings 3 and 4 of the eleventh
//! external review of unit F): in every format and for every kind of
//! diagram, no two elements share an id, whatever the legal names of the
//! model are, and no Mermaid identifier is a word of the Mermaid grammar.
//!
//! The second test writes the Mermaid text of every state machine of the
//! reference models and of state machines named after the words of the
//! Mermaid grammar, for `scripts/mermaid-parse.sh` to parse with Mermaid
//! itself.

use fpp_analysis::{Analysis, CheckSemantics};
use fpp_core::SourceFile;
use fpp_diagram::ir::SmNodeKind;
use fpp_diagram::{DiagramKind, TransitionActionMode};
use std::collections::BTreeSet;
use std::fmt::Write;
use std::path::{Path, PathBuf};

const MODES: [TransitionActionMode; 2] =
    [TransitionActionMode::Uml, TransitionActionMode::Flattened];

fn with_analysis<R>(path: &str, src: &str, f: impl FnOnce(&Analysis) -> R) -> R {
    let mut sink = Vec::new();
    let mut ctx = fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut sink));
    fpp_core::run(&mut ctx, || {
        let source = SourceFile::new(path, src.to_string());
        let mut ast = fpp_parser::parse(source, |p| p.trans_unit(), None);
        let mut a = Analysis::new();
        let _ =
            CheckSemantics::tu_list(&mut a, fpp_fs::FsReader {}, std::slice::from_mut(&mut ast));
        f(&a)
    })
}

/// Names that the made ids and the two formats give a meaning: the parts of
/// the made ids before this round (`root`, `label`, `initial`, ...), words
/// of Mermaid, and the escapes of the Mermaid identifiers
const PARTS: &[&str] = &[
    "label",
    "name",
    "class",
    "root",
    "initial",
    "transition",
    "connection",
    "__initial__",
    "Note",
    "note",
    "state",
    "State",
    "end",
    "default",
    "click",
    "href",
    "scale",
    "style",
    "direction",
    "choice",
    "as",
    "n_",
    "n_A",
    "_d",
    "A",
    "A_d",
    "A__",
    "_u7e_",
    "_0",
    "x0",
];

struct Random(u64);

impl Random {
    fn next(&mut self, below: usize) -> usize {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (self.0 % below as u64) as usize
    }

    /// `count` different legal names, each written with `$` so that it is a
    /// name where it is also a keyword of FPP
    fn names(&mut self, count: usize) -> Vec<String> {
        let mut names = BTreeSet::new();
        while names.len() < count {
            let parts = 1 + self.next(3);
            let name: Vec<&str> = (0..parts).map(|_| PARTS[self.next(PARTS.len())]).collect();
            let joined = name.join(["", "_", "__"][self.next(3)]);
            names.insert(joined);
        }
        let mut names: Vec<String> = names.into_iter().collect();
        // Not the order of the set: the first name is the initial state
        let turn = self.next(count);
        names.rotate_left(turn);
        names
    }
}

/// The states named `names` with states in them down to `depth`: each
/// enters a state beside it on the signal, and a state with substates
/// starts in its first one
fn states(random: &mut Random, names: &[String], depth: usize, pad: &str, into: &mut String) {
    for (index, name) in names.iter().enumerate() {
        let beside = &names[(index + 1) % names.len()];
        let _ = writeln!(into, "{pad}state ${name} {{");
        if depth > 0 && random.next(2) == 0 {
            let count = 1 + random.next(3);
            let inner = random.names(count + 1);
            let _ = writeln!(into, "{pad}  initial enter ${}", inner[0]);
            states(
                random,
                &inner[..count],
                depth - 1,
                &format!("{pad}  "),
                into,
            );
            let _ = writeln!(
                into,
                "{pad}  choice ${} {{ if g enter ${} else enter ${} }}",
                inner[count],
                inner[0],
                inner[count - 1]
            );
            let _ = writeln!(into, "{pad}  on t enter ${}", inner[count]);
        }
        let _ = writeln!(into, "{pad}  on s enter ${beside}");
        let _ = writeln!(into, "{pad}}}");
    }
}

fn state_machine(random: &mut Random) -> String {
    let count = 1 + random.next(4);
    let names = random.names(count);
    let mut model = String::from("state machine M {\n  signal s\n  signal t\n  guard g\n");
    let _ = writeln!(model, "  initial enter ${}", names[0]);
    states(random, &names, 2, "  ", &mut model);
    model.push_str("}\n");
    model
}

/// A topology of instances in modules, with ports and connection groups
/// of the names of [`PARTS`]
fn topology(random: &mut Random) -> String {
    let ports = random.names(4);
    let mut model = String::from("port P\npassive component C {\n");
    for (index, port) in ports.iter().enumerate() {
        let kind = if index % 2 == 0 {
            "output port"
        } else {
            "sync input port"
        };
        let _ = writeln!(model, "  {kind} ${port}: [8] P");
    }
    model.push_str("}\n");
    let names = random.names(6);
    let (instances, modules) = names.split_at(4);
    let mut qualified = vec![];
    for (index, instance) in instances.iter().enumerate() {
        let base = 0x100 * (index + 1);
        if index % 2 == 0 {
            let _ = writeln!(model, "instance ${instance}: C base id {base}");
            qualified.push(format!("${instance}"));
        } else {
            let module = &modules[index / 2];
            let _ = writeln!(
                model,
                "module ${module} {{ instance ${instance}: C base id {base} }}"
            );
            qualified.push(format!("${module}.${instance}"));
        }
    }
    model.push_str("topology T {\n");
    for instance in &qualified {
        let _ = writeln!(model, "  instance {instance}");
    }
    for group in random.names(2) {
        let _ = writeln!(model, "  connections ${group} {{");
        for _ in 0..3 {
            let from = &qualified[random.next(4)];
            let to = &qualified[random.next(4)];
            let out = &ports[2 * random.next(2)];
            let input = &ports[1 + 2 * random.next(2)];
            let _ = writeln!(model, "    {from}.${out} -> {to}.${input}");
        }
        model.push_str("  }\n");
    }
    model.push_str("}\n");
    model
}

/// The value of every `id` of a model of sprotty
fn ids_of(element: &serde_json::Value, into: &mut Vec<String>) {
    match element {
        serde_json::Value::Object(fields) => {
            if let Some(serde_json::Value::String(id)) = fields.get("id") {
                into.push(id.clone());
            }
            fields.values().for_each(|value| ids_of(value, into));
        }
        serde_json::Value::Array(values) => values.iter().for_each(|value| ids_of(value, into)),
        _ => {}
    }
}

fn assert_unique(ids: &[String], what: &str, model: &str) {
    let different: BTreeSet<&String> = ids.iter().collect();
    let twice: Vec<&&String> = different
        .iter()
        .filter(|id| ids.iter().filter(|other| other == *id).count() > 1)
        .collect();
    assert!(
        twice.is_empty(),
        "{what}: {twice:?} more than once\n{model}"
    );
}

/// The Mermaid identifiers of the states and choices that a text declares
/// or names in a transition
fn mermaid_identifiers(text: &str) -> BTreeSet<String> {
    let mut found = BTreeSet::new();
    for line in text.lines().map(str::trim) {
        if let Some(rest) = line.strip_prefix("state ") {
            let name = match rest.rsplit_once("\" as ") {
                Some((_, name)) => name,
                None => rest,
            };
            found.insert(name.trim_end_matches(" {").to_string());
        } else if let Some((from, rest)) = line.split_once(" --> ") {
            let to = rest.split(" : ").next().unwrap();
            found.extend([from, to].map(str::to_string));
        }
    }
    found.remove("[*]");
    found
}

#[test]
fn no_two_elements_of_a_diagram_share_an_id_whatever_the_names() {
    let mut random = Random(0x9e37_79b9_7f4a_7c15);
    let (mut machines, mut topologies) = (0, 0);
    for round in 0..400 {
        let model = state_machine(&mut random);
        with_analysis("sm.fpp", &model, |a| {
            for mode in MODES {
                let Ok(diagram) = fpp_diagram::lower_state_machine(a, "M", mode) else {
                    continue;
                };
                machines += 1;
                let mut ids: Vec<String> = diagram.nodes.iter().map(|n| n.id.clone()).collect();
                ids.extend(diagram.edges.iter().map(|e| e.id.clone()));
                assert_unique(&ids, "the state machine", &model);
                let kind = DiagramKind::StateMachine;
                let sprotty = fpp_diagram::lower_to_smodel(a, kind, "M", false, mode).unwrap();
                let mut ids = vec![];
                ids_of(&sprotty, &mut ids);
                assert_unique(&ids, "sprotty", &model);
                let mermaid = fpp_diagram::lower_state_machine_to_mermaid(a, "M", mode).unwrap();
                let identifiers = mermaid_identifiers(&mermaid);
                let named = diagram
                    .nodes
                    .iter()
                    .filter(|node| node.kind != SmNodeKind::Initial)
                    .count();
                assert_eq!(identifiers.len(), named, "{model}\n{mermaid}");
                for identifier in identifiers {
                    assert!(identifier.starts_with("n_"), "{identifier}\n{mermaid}");
                    assert!(
                        identifier
                            .chars()
                            .all(|c| c.is_ascii_alphanumeric() || c == '_'),
                        "{identifier}\n{mermaid}"
                    );
                }
            }
        });
        let model = topology(&mut random);
        with_analysis("top.fpp", &model, |a| {
            let Some(topology) = a.topology_map.values().next() else {
                return;
            };
            let mut requests = vec![
                (DiagramKind::Topology, "T".to_string()),
                (DiagramKind::Component, "C".to_string()),
            ];
            for graph in &topology.raw_direct_graphs {
                requests.push((
                    DiagramKind::ConnectionGroup,
                    format!("T.{}", graph.name.data),
                ));
            }
            for (kind, name) in requests {
                let Ok(diagram) = fpp_diagram::lower(a, kind, &name) else {
                    continue;
                };
                topologies += 1;
                let mut ids: Vec<String> = diagram.edges.iter().map(|e| e.id.clone()).collect();
                for node in &diagram.nodes {
                    ids.push(node.id.clone());
                    ids.extend(node.ports.iter().map(|port| port.id.clone()));
                }
                assert_unique(&ids, &format!("{kind:?} {name}"), &model);
                for hide in [false, true] {
                    let mode = TransitionActionMode::Uml;
                    let sprotty = fpp_diagram::lower_to_smodel(a, kind, &name, hide, mode).unwrap();
                    let mut ids = vec![];
                    ids_of(&sprotty, &mut ids);
                    assert!(ids.len() > 1, "{kind:?} {name}\n{model}");
                    assert_unique(&ids, &format!("sprotty of {kind:?} {name}"), &model);
                }
            }
        });
        let _ = round;
    }
    // Every generated model is one the analysis accepts
    assert_eq!(machines, 800, "state machines");
    assert_eq!(topologies, 1600, "topologies, components and groups");
}

fn fpp_files(directory: &Path, into: &mut Vec<PathBuf>) {
    let Ok(entries) = std::fs::read_dir(directory) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            fpp_files(&path, into);
        } else if path.extension().is_some_and(|e| e == "fpp") {
            into.push(path);
        }
    }
}

/// Writes the Mermaid text of every state machine of `text` to `out`,
/// each with the states and transitions that Mermaid must find in it
fn write_mermaid(path: &str, text: &str, out: &Path, written: &mut usize) {
    with_analysis(path, text, |a| {
        let mut names: Vec<String> = (a.state_machine_map.values())
            .map(|machine| a.get_qualified_name(&machine.get_symbol()))
            .collect();
        names.sort();
        for name in names {
            for mode in MODES {
                let Ok(diagram) = fpp_diagram::lower_state_machine(a, &name, mode) else {
                    continue;
                };
                let text = fpp_diagram::lower_state_machine_to_mermaid(a, &name, mode).unwrap();
                let states = diagram
                    .nodes
                    .iter()
                    .filter(|node| node.kind != SmNodeKind::Initial)
                    .count();
                let choices = diagram
                    .nodes
                    .iter()
                    .filter(|node| node.kind == SmNodeKind::Choice)
                    .count();
                // An initial transition of a state is drawn in the block
                // of the state, with its substates. A state with none has
                // no block: its initial transition, which `fpp-check`
                // refuses, is not drawn.
                let has_substates = |id: &str| {
                    (diagram.nodes.iter()).any(|node| node.parent.as_deref() == Some(id))
                };
                let edges = (diagram.edges.iter())
                    .filter(|edge| {
                        !edge.label.is_empty()
                            || edge.from == fpp_diagram::ir::SmNode::INITIAL_ID
                            || has_substates(&edge.from)
                    })
                    .count();
                let file = out.join(format!("{written}"));
                std::fs::write(file.with_extension("mmd"), text).unwrap();
                std::fs::write(
                    file.with_extension("json"),
                    format!(
                        "{{\"states\": {states}, \"choices\": {choices}, \"edges\": {edges}, \"model\": {:?}, \"name\": {name:?}}}\n",
                        path
                    ),
                )
                .unwrap();
                *written += 1;
            }
        }
    });
}

/// `scripts/mermaid-parse.sh` runs this and then parses what it wrote
#[test]
#[ignore = "writes the diagrams that scripts/mermaid-parse.sh parses with Mermaid"]
fn write_the_mermaid_of_every_state_machine() {
    let out = PathBuf::from(std::env::var("FPP_MERMAID_OUT").expect("FPP_MERMAID_OUT"));
    let words = std::env::var("FPP_MERMAID_WORDS").expect("FPP_MERMAID_WORDS");
    let words: Vec<&str> = words.split_whitespace().collect();
    assert!(words.len() > 20 && words.contains(&"note"), "{words:?}");
    std::fs::create_dir_all(&out).unwrap();
    let mut written = 0;

    // A state machine for each word, as the word is and in the cases that
    // the lexer of Mermaid reads the same: the word is a state with
    // substates, a state without, a choice, and the names around them
    for word in &words {
        let upper = word.to_uppercase();
        let lower = word.to_lowercase();
        let capital = format!("{}{}", &upper[..1], &lower[1..]);
        for name in BTreeSet::from([word.to_string(), upper, lower, capital]) {
            let model = format!(
                "state machine ${name} {{\n  signal ${name}\n  guard g\n  action ${name}\n  \
                 initial do {{ ${name} }} enter ${name}\n  state ${name} {{\n    \
                 entry do {{ ${name} }}\n    initial enter ${name}\n    \
                 state ${name} {{ on ${name} enter leaf }}\n    \
                 choice leaf {{ if g enter ${name} else enter other }}\n    \
                 state other {{ on ${name} do {{ ${name} }} }}\n  }}\n}}\n"
            );
            let before = written;
            write_mermaid(&format!("word {name}"), &model, &out, &mut written);
            assert_eq!(written, before + 2, "{model}");
        }
    }
    let of_words = written;

    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("..");
    let mut models = vec![];
    fpp_files(&root.join("reference/fpp/compiler"), &mut models);
    fpp_files(&root.join("fpp_diagram/tests"), &mut models);
    if let Ok(more) = std::env::var("FPP_MERMAID_MODELS") {
        fpp_files(Path::new(&more), &mut models);
    }
    models.sort();
    assert!(models.len() > 1_000, "{} models", models.len());
    for model in models {
        if let Ok(text) = std::fs::read_to_string(&model) {
            write_mermaid(&model.display().to_string(), &text, &out, &mut written);
        }
    }
    println!(
        "{of_words} diagrams of words, {} of models",
        written - of_words
    );
    assert!(written - of_words > 250, "{written}");
}
