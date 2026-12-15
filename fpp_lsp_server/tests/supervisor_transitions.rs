//! The transition function of the supervisor (`src/supervisor/state.rs`,
//! included here) over every reachable pair of a state and an event.
//!
//! The states are found from the first one by applying every event that
//! can occur in a state, with every reading of the client and the flow
//! (the supervisor reads those from its queues each time), and following
//! what the actions lead to: a stopped worker, a started one, or one that
//! the system did not start. For every pair the test requires what must
//! hold of any transition, and the table of all of them is
//! `docs/lsp-supervisor-transitions.md`, which this test generates
//! (`FPP_UPDATE_TRANSITIONS=1 cargo test -p fpp_lsp_server --test
//! supervisor_transitions`) and compares.

#[allow(dead_code)]
#[path = "../src/supervisor/state.rs"]
mod state;

use state::{
    Action, Analysis, Client, Event, Flow, Late, MAX_FAILED_STARTS, Session, State, Stop, Work,
    next,
};
use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;

/// The events that can occur in `state`, but for those that follow from an
/// action
fn events(state: State) -> Vec<Event> {
    let mut events = vec![Event::Turn];
    let ended = matches!(
        state.session,
        Session::Leaving { .. } | Session::Draining { .. }
    );
    if ended {
        events.push(Event::Written);
        for answered in [false, true] {
            for late in [false, true] {
                events.push(Event::Leave { answered, late });
            }
        }
    } else {
        // The client is read
        events.extend([
            Event::Initialize,
            Event::Shutdown,
            Event::Request,
            Event::Initialized,
            Event::Cancel,
            Event::Edit,
            Event::Notification,
            Event::InputEnded,
        ]);
    }
    if state.work.is_running() {
        events.extend([
            Event::WorkerEnded,
            Event::WorkerProblem,
            Event::OverMemory,
            Event::Overdue(Late::Edit),
            Event::Overdue(Late::Initialize),
            Event::Overdue(Late::Request),
            Event::Idle,
        ]);
        if state.session >= Session::Serving {
            // Before `initialized` it is sent `initialize` and nothing else
            events.push(Event::WorkerAnswered);
        }
        if state.session.is_shut_down() {
            events.push(Event::ShutdownLate);
        }
        if !ended && state.session >= Session::Initializing {
            // It asks the client only once it is initialized
            events.push(Event::Answer);
        }
    }
    events
}

/// The events that carrying out `action` in `state` leads to
fn consequences(state: State, action: Action) -> Vec<Event> {
    // The client's `initialize` is open while the session is initializing
    let initializing = match state.session {
        Session::Initializing => vec![false, true],
        _ => vec![false],
    };
    match action {
        Action::StopWorker(why) if state.work.is_running() => {
            let whys = match why {
                // The worker may have ended itself at its memory limit
                Stop::Ended => vec![Stop::Ended, Stop::OutOfMemory],
                why => vec![why],
            };
            let events = whys.into_iter().flat_map(|why| {
                initializing
                    .iter()
                    .map(move |&owed_initialize| Event::Stopped {
                        why,
                        owed_initialize,
                    })
            });
            events.collect()
        }
        Action::StartWorker => {
            let mut events = vec![Event::Started];
            let failed = initializing
                .iter()
                .map(|&for_initialize| Event::StartFailed { for_initialize });
            events.extend(failed);
            events
        }
        _ => vec![],
    }
}

/// One transition: the state it leaves, the event, the state it enters and
/// the actions
type Transition = (State, Event, State, Vec<Action>);

/// The states that `event` in `state` can end in, once its actions are
/// carried out, with every transition on the way
fn settle(state: State, event: Event, transitions: &mut BTreeSet<Transition>) -> BTreeSet<State> {
    let (to, actions) = next(state, event);
    transitions.insert((state, event, to, actions.clone()));
    let mut states = BTreeSet::from([to]);
    for action in actions {
        let mut after = BTreeSet::new();
        for state in states {
            let events = consequences(state, action);
            if events.is_empty() {
                after.insert(state);
            }
            for event in events {
                after.extend(settle(state, event, transitions));
            }
        }
        states = after;
    }
    states
}

/// Every reachable transition
fn reachable() -> BTreeSet<Transition> {
    let first = State {
        session: Session::Fresh,
        work: Work::Absent,
        analysis: Analysis::On,
        client: Client::Reading,
        flow: Flow::Free,
        failed_starts: 0,
    };
    let mut transitions = BTreeSet::new();
    let mut seen = BTreeSet::new();
    let mut todo: Vec<State> = settle(first, Event::Begin, &mut transitions)
        .into_iter()
        .collect();
    while let Some(state) = todo.pop() {
        // The client and the flow are read anew for every event
        for client in Client::ALL {
            for flow in Flow::ALL {
                let state = State {
                    client,
                    flow,
                    ..state
                };
                if !seen.insert(state) {
                    continue;
                }
                for event in events(state) {
                    todo.extend(settle(state, event, &mut transitions));
                }
            }
        }
    }
    transitions
}

fn ended(session: Session) -> bool {
    matches!(session, Session::Leaving { .. } | Session::Draining { .. })
}

#[test]
fn every_reachable_transition_holds_the_rules() {
    let transitions = reachable();
    assert!(transitions.len() > 500, "{} transitions", transitions.len());
    for (from, event, to, actions) in &transitions {
        let what = format!("{from:?} on {event:?} gives {to:?} with {actions:?}");
        // The function does not decide what the client and the flow are
        assert_eq!((from.client, from.flow), (to.client, to.flow), "{what}");
        assert!(to.failed_starts <= MAX_FAILED_STARTS, "{what}");
        // The session goes forward, but for an `initialize` that is refused
        let refused = (from.session, to.session) == (Session::Initializing, Session::Fresh);
        assert!(to.session >= from.session || refused, "{what}");
        if refused {
            assert!(
                matches!(event, Event::Stopped { .. } | Event::StartFailed { .. }),
                "{what}"
            );
            assert!(!to.work.is_running(), "{what}");
        }
        // A shutdown that was asked for stays asked for
        assert!(
            !from.session.is_shut_down() || to.session.is_shut_down(),
            "{what}"
        );
        if let (Session::Leaving { clean: a }, Session::Draining { clean: b }) =
            (from.session, to.session)
        {
            assert_eq!(a, b, "{what}");
        }
        // No worker is started once the client has asked for the shutdown
        // or its time is over
        let starts = actions.contains(&Action::StartWorker);
        let closed =
            from.session.is_shut_down() || matches!(from.session, Session::Draining { .. });
        assert!(!(starts && closed), "{what}");
        // nor one beside another
        let stopped = matches!(event, Event::Stopped { .. } | Event::Begin);
        // nor while the flow is held, but in place of one that was stopped
        // over its work (the flow is held by what that one did not take)
        assert!(!(starts && from.flow == Flow::Held && !stopped), "{what}");
        assert!(!(starts && from.work.is_running() && !stopped), "{what}");
        // A worker runs only after it was started, and only a stop or a
        // failed start ends it
        if to.work.is_running() && !from.work.is_running() {
            assert_eq!(*event, Event::Started, "{what}");
        }
        if from.work.is_running() && !to.work.is_running() {
            assert!(matches!(event, Event::Stopped { .. }), "{what}");
        }
        // It is behind only when it was stopped for the flow
        if to.work == Work::Behind && from.work != Work::Behind {
            let held = Event::Stopped {
                why: Stop::Held,
                owed_initialize: false,
            };
            let held_owing = Event::Stopped {
                why: Stop::Held,
                owed_initialize: true,
            };
            assert!(*event == held || *event == held_owing, "{what}");
        }
        // The analysis is switched off by a worker that was stopped over
        // its work, and on by an edit
        if (from.analysis, to.analysis) == (Analysis::On, Analysis::Off) {
            assert!(matches!(event, Event::Stopped { .. }), "{what}");
        }
        if (from.analysis, to.analysis) == (Analysis::Off, Analysis::On) {
            assert_eq!(*event, Event::Edit, "{what}");
        }
        // A request of the client gets exactly one of: an answer here, a
        // refusal, the worker
        if matches!(event, Event::Initialize | Event::Shutdown | Event::Request) {
            let answers = actions.iter().filter(|action| {
                matches!(
                    action,
                    Action::Refuse(_)
                        | Action::Forward
                        | Action::AnswerShutdown
                        | Action::StartWorker
                )
            });
            assert_eq!(answers.count(), 1, "{what}");
        }
        // A request is passed to a worker only if one runs
        if actions.contains(&Action::Forward) {
            assert!(from.work.is_running(), "{what}");
        }
        // The supervisor ends only after the input of the client has
        // ended, and then every state has an event that ends it
        if actions.contains(&Action::End) {
            assert!(ended(from.session), "{what}");
        }
        // What a stopped worker left open is always answered
        if matches!(event, Event::Stopped { .. }) {
            assert!(
                matches!(actions.first(), Some(Action::AnswerOpen { .. })),
                "{what}"
            );
        }
    }
    // After the input has ended, the supervisor ends: at once when all is
    // written, and when the time is over after at most one more step
    for (from, event, to, actions) in &transitions {
        if !ended(from.session) {
            continue;
        }
        if *event == Event::Written {
            assert_eq!(actions, &[Action::End], "{from:?}");
        }
        if let Event::Leave { late: true, .. } = event {
            let ends = actions.contains(&Action::End);
            let drains = matches!(to.session, Session::Draining { .. })
                && matches!(from.session, Session::Leaving { .. });
            assert!(ends || drains, "{from:?} on {event:?}");
        }
    }
}

#[test]
fn every_value_of_every_part_is_reachable() {
    let transitions = reachable();
    let states: BTreeSet<State> = transitions.iter().map(|(_, _, to, _)| *to).collect();
    for session in Session::ALL {
        assert!(
            states.iter().any(|state| state.session == session),
            "{session:?}"
        );
    }
    for work in Work::ALL {
        assert!(states.iter().any(|state| state.work == work), "{work:?}");
    }
    for analysis in Analysis::ALL {
        assert!(
            states.iter().any(|state| state.analysis == analysis),
            "{analysis:?}"
        );
    }
    for stop in Stop::ALL {
        let stopped = |(_, event, _, _): &&Transition| matches!(event, Event::Stopped { why, .. } if *why == stop);
        assert!(
            transitions.iter().any(|transition| stopped(&transition)),
            "{stop:?}"
        );
    }
}

/// The parts of a state as the columns of the table
fn columns(state: State) -> [String; 6] {
    [
        format!("{:?}", state.session),
        format!("{:?}", state.work),
        format!("{:?}", state.analysis),
        format!("{:?}", state.client),
        format!("{:?}", state.flow),
        format!("{}", state.failed_starts),
    ]
}

/// The table: one row per event, state and outcome, where a part of the
/// state is `*` if the outcome is the same for every value of it that is
/// reachable with the other parts
fn table() -> String {
    // event -> outcome -> the states
    let mut rows: BTreeMap<(String, String), BTreeSet<[String; 6]>> = BTreeMap::new();
    let mut reachable_with: BTreeSet<(String, [String; 6])> = BTreeSet::new();
    for (from, event, to, actions) in reachable() {
        let mut changes = Vec::new();
        if to.session != from.session {
            changes.push(format!("session {:?}", to.session));
        }
        if to.work != from.work {
            changes.push(format!("work {:?}", to.work));
        }
        if to.analysis != from.analysis {
            changes.push(format!("analysis {:?}", to.analysis));
        }
        if to.failed_starts != from.failed_starts {
            changes.push(format!("failed starts {}", to.failed_starts));
        }
        let changes = match changes.is_empty() {
            true => "-".to_string(),
            false => changes.join(", "),
        };
        let actions = match actions.is_empty() {
            true => "-".to_string(),
            false => {
                let actions = actions.iter().map(|action| format!("{action:?}"));
                actions.collect::<Vec<_>>().join(", ")
            }
        };
        let event = format!("{event:?}");
        reachable_with.insert((event.clone(), columns(from)));
        let outcome = format!("{changes} | {actions}");
        rows.entry((event, outcome))
            .or_default()
            .insert(columns(from));
    }
    // Replace a part by `*` where every state of the event that agrees in
    // the other parts has the same outcome
    for part in (0..6).rev() {
        let mut others: BTreeMap<(String, [String; 6]), BTreeSet<String>> = BTreeMap::new();
        let without = |columns: &[String; 6]| {
            let mut columns = columns.clone();
            columns[part] = "*".to_string();
            columns
        };
        for ((event, outcome), states) in &rows {
            for columns in states {
                let key = (event.clone(), without(columns));
                others.entry(key).or_default().insert(outcome.clone());
            }
        }
        for ((event, _), states) in rows.iter_mut() {
            let merged = states.iter().map(|columns| {
                match others[&(event.clone(), without(columns))].len() {
                    1 => without(columns),
                    _ => columns.clone(),
                }
            });
            *states = merged.collect();
        }
    }
    let mut lines: Vec<(String, [String; 6], String)> = Vec::new();
    for ((event, outcome), states) in rows {
        for columns in states {
            lines.push((event.clone(), columns, outcome.clone()));
        }
    }
    lines.sort();
    let mut text = String::new();
    let mut last = String::new();
    for (event, columns, outcome) in lines {
        if event != last {
            writeln!(text, "\n### {event}\n").unwrap();
            writeln!(
                text,
                "| Session | Work | Analysis | Client | Flow | Failed starts | New state | Actions |"
            )
            .unwrap();
            writeln!(text, "| --- | --- | --- | --- | --- | --- | --- | --- |").unwrap();
            last = event;
        }
        writeln!(text, "| {} | {outcome} |", columns.join(" | ")).unwrap();
    }
    text
}

const START: &str = "<!-- generated: start -->\n";
const END: &str = "<!-- generated: end -->\n";

#[test]
fn the_table_of_the_documentation_is_the_function() {
    let path = concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../docs/lsp-supervisor-transitions.md"
    );
    let document = std::fs::read_to_string(path).expect("the document");
    let start = document.find(START).expect("the start mark") + START.len();
    let end = document.find(END).expect("the end mark");
    let table = table();
    if std::env::var_os("FPP_UPDATE_TRANSITIONS").is_some() {
        let updated = format!("{}{table}\n{}", &document[..start], &document[end..]);
        std::fs::write(path, updated).expect("write the document");
        return;
    }
    assert!(
        document[start..end].trim() == table.trim(),
        "docs/lsp-supervisor-transitions.md is not the table of `state::next`; \
         run this test with FPP_UPDATE_TRANSITIONS=1 and read the difference"
    );
}
