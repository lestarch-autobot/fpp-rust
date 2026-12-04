//! Writes C++ for the setup and teardown functions of a topology
//! (`TopologyCppWriter/TopSetupTeardownFns.scala`).

use super::helper_fns::state_params;
use crate::cpp_doc::writer::write_banner_comment;
use crate::cpp_doc::{Function, LinesOutput, Member, Type};
use crate::utils::lines_member;
use fpp_codegen::{Line, line};
use std::collections::HashSet;

/// The setup and teardown functions, which call the helper functions with
/// the given names.
pub fn get_members(helper_fn_names: &HashSet<&str>) -> Vec<Member> {
    let setup_fn = function_member(
        "Set up the topology",
        "setup",
        helper_fn_names,
        &[
            ("initComponents", "state"),
            ("configComponents", "state"),
            ("setBaseIds", ""),
            ("connectComponents", ""),
            ("regCommands", ""),
            ("readParameters", ""),
            ("loadParameters", ""),
            ("startTasks", "state"),
        ],
    );
    let teardown_fn = function_member(
        "Tear down the topology",
        "teardown",
        helper_fn_names,
        &[
            ("stopTasks", "state"),
            ("freeThreads", "state"),
            ("tearDownComponents", "state"),
            ("deinitComponents", "state"),
        ],
    );
    vec![
        lines_member(
            write_banner_comment("Setup and teardown functions"),
            LinesOutput::Both,
        ),
        setup_fn,
        teardown_fn,
    ]
}

fn function_member(
    comment: &str,
    name: &str,
    helper_fn_names: &HashSet<&str>,
    calls: &[(&str, &str)],
) -> Member {
    let body: Vec<Line> = calls
        .iter()
        .filter(|(name, _)| helper_fn_names.contains(name))
        .map(|(name, argument)| line(format!("{name}({argument});")))
        .collect();
    Member::Function(Function {
        comment: Some(comment.to_string()),
        name: name.to_string(),
        params: state_params(),
        ret_type: Type::new("void"),
        body,
        ..Function::default()
    })
}
