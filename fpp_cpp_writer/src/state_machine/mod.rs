//! Writes C++ for state machine definitions.
//!
//! Ports `codegen/CppWriter/StateMachineCppWriter/` of the Scala
//! implementation: this module is `StateMachineCppWriter.scala`.

mod entry_fns;
mod utils;

use crate::annotation_cpp_writer;
use crate::cpp_doc::writer::{write_banner_comment, write_doxygen_comment};
use crate::cpp_doc::{
    Class, ClassMember, Constructor, CppDoc, Destructor, LinesOutput, Member, Param, SvQualifier,
    Type,
};
use crate::cpp_writer::{CppWriterError, CppWriterResult, create_cpp_doc, write_cpp_doc};
use crate::cpp_writer_state::{CppWriterState, header_string};
use crate::utils::{
    STANDARD_USER_CPP_HEADERS, STANDARD_USER_HPP_HEADERS, add_access_tag_and_comment,
    lines_class_member, lines_member, wrap_in_enum_class, wrap_in_namespaces, wrap_in_switch,
};
use fpp_analysis::UsedSymbols;
use fpp_analysis::semantics::Symbol;
use fpp_analysis::semantics::state_machine::{StateMachine, StateMachineSymbol};
use fpp_ast::{DefStateMachine, StateMachineMember};
use fpp_codegen::{Line, add_blank_prefix, indent_in, line, lines};
use fpp_core::Spanned;
/// Why a use in a state machine that passed the analysis has a symbol
const RESOLVED: &str = "the use was resolved to its definition";

use utils::{Context, INITIAL_TRANSITION_NAME, annotation, function_class_member, value_type_name};

/// Writes the files of an internal state machine.
pub fn write(s: &mut CppWriterState, def: &DefStateMachine) -> CppWriterResult {
    let used_symbols = UsedSymbols::shallow(s.a, def);
    let symbol_headers = s.write_include_directives(&used_symbols);
    if find_state_enum(s, def).is_none() {
        let name = &def.name.data;
        def.span()
            .error(format!(
                "internal error: state machine {name} has no state enumeration"
            ))
            .emit();
        return Err(CppWriterError::Reported);
    }
    let cpp_doc = cpp_doc(&Context::new(s, def), symbol_headers);
    write_cpp_doc(s, &cpp_doc, &[])
}

/// The enumeration of the leaf states, which the front end adds to an
/// internal state machine.
fn find_state_enum(s: &CppWriterState, def: &DefStateMachine) -> Option<Symbol> {
    let members = def.members.iter().flatten();
    members.into_iter().find_map(|member| match member {
        StateMachineMember::DefEnum(def) if def.name.data == "State" => {
            s.a.symbol_map.get(&def.node_id).cloned()
        }
        _ => None,
    })
}

fn cpp_doc(c: &Context, symbol_headers: Vec<String>) -> CppDoc {
    let include_guard =
        c.s.include_guard_from_qualified_name(&c.symbol, &c.file_name);
    create_cpp_doc(
        &format!("{} state machine", c.name),
        &c.file_name,
        &include_guard,
        get_members(c, symbol_headers),
        c.s.tool_name.as_deref(),
    )
}

fn get_members(c: &Context, symbol_headers: Vec<String>) -> Vec<Member> {
    let cls = Member::Class(Class {
        comment: annotation_cpp_writer::as_string_opt(c.def),
        name: c.class_name.clone(),
        superclass_decls: None,
        members: get_class_members(c),
        is_final: false,
    });
    let mut members = vec![get_hpp_includes(symbol_headers), get_cpp_includes(c)];
    members.extend(wrap_in_namespaces(
        &c.s.get_namespace_ident_list(&c.symbol),
        vec![cls],
    ));
    members
}

fn get_hpp_includes(symbol_headers: Vec<String>) -> Member {
    let mut user_headers: Vec<String> = STANDARD_USER_HPP_HEADERS
        .iter()
        .map(|header| header_string(header))
        .chain(symbol_headers)
        .collect();
    user_headers.sort();
    lines_member(
        add_blank_prefix(user_headers.into_iter().map(line).collect()),
        LinesOutput::Hpp,
    )
}

fn get_cpp_includes(c: &Context) -> Member {
    let own_header = c.s.get_include_path(&c.symbol, &c.file_name);
    let mut user_headers: Vec<String> = STANDARD_USER_CPP_HEADERS
        .iter()
        .map(|header| header_string(header))
        .chain([header_string(&own_header)])
        .collect();
    user_headers.sort();
    lines_member(
        add_blank_prefix(user_headers.into_iter().map(line).collect()),
        LinesOutput::Cpp,
    )
}

fn get_class_members(c: &Context) -> Vec<ClassMember> {
    [
        get_friend_class_members(c),
        get_type_members(c),
        get_constructor_destructor_members(),
        get_init_members(c),
        get_getter_members(c),
        get_send_signal_members(c),
        get_action_members(c),
        get_guard_members(c),
        get_entry_members(c),
        get_variable_members(),
    ]
    .concat()
}

fn get_friend_class_members(c: &Context) -> Vec<ClassMember> {
    let mut ll = write_banner_comment("Friend classes");
    ll.push(Line::blank());
    ll.extend(lines(&format!(
        "//! Tester class for the state machine\nfriend class {}Tester;",
        c.name
    )));
    vec![lines_class_member(ll, LinesOutput::Hpp)]
}

fn get_type_members(c: &Context) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "public",
        "Types",
        vec![
            get_state_enum_class_member(c),
            get_signal_enum_class_member(c),
        ],
        LinesOutput::Hpp,
        None,
    )
}

/// The alias for the enumeration of the leaf states, which the front end
/// adds to the state machine as its first member.
fn get_state_enum_class_member(c: &Context) -> ClassMember {
    let state_enum_symbol = find_state_enum(c.s, c.def).expect("checked by write");
    let enum_name = c.s.write_symbol(&state_enum_symbol);
    let mut ll = write_doxygen_comment("The state type");
    ll.extend(lines(&format!("using State = {enum_name};")));
    lines_class_member(ll, LinesOutput::Hpp)
}

fn get_signal_enum_class_member(c: &Context) -> ClassMember {
    let initial_pair = (
        lines("//! The initial transition"),
        INITIAL_TRANSITION_NAME.to_string(),
    );
    let pairs = std::iter::once(initial_pair).chain(c.commented_signal_names());
    let enum_lines = pairs
        .flat_map(|(mut comment, name)| {
            comment.extend(lines(&format!("{name},")));
            comment
        })
        .collect();
    let mut ll = write_doxygen_comment("The signal type");
    ll.extend(wrap_in_enum_class(
        "Signal",
        enum_lines,
        Some("FwEnumStoreType"),
    ));
    lines_class_member(ll, LinesOutput::Hpp)
}

fn get_constructor_destructor_members() -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Constructors and Destructors",
        vec![
            ClassMember::Constructor(Constructor {
                comment: Some("Constructor".to_string()),
                params: Vec::new(),
                initializers: Vec::new(),
                body: Vec::new(),
                is_explicit: false,
                cpp_file_name_base: None,
            }),
            ClassMember::Destructor(Destructor {
                comment: Some("Destructor".to_string()),
                body: Vec::new(),
                is_virtual: true,
                cpp_file_name_base: None,
            }),
        ],
        LinesOutput::Both,
        None,
    )
}

fn get_init_members(c: &Context) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Initialization",
        vec![get_init_member(c)],
        LinesOutput::Both,
        None,
    )
}

fn get_init_member(c: &Context) -> ClassMember {
    let sma = &c.state_machine.sma;
    let transition = &StateMachine::get_initial_specifier(c.def).transition;
    let signal = format!("Signal::{INITIAL_TRANSITION_NAME}");
    let action_lines: Vec<Line> = transition
        .actions
        .iter()
        .flat_map(|e| &e.actions)
        .flat_map(|action| {
            c.write_action_call(
                &signal,
                None,
                &sma.get_action_symbol(action).expect(RESOLVED),
            )
        })
        .collect();
    let target_symbol = &sma.use_def_map[&fpp_ast::AstNode::id(&transition.target)];
    let enter_lines = c.write_enter_call(&signal, None, target_symbol);
    let mut body = vec![line("this->m_id = id;")];
    body.extend(Line::add_prefix_line(
        line("// Do the actions for the state machine initial transition"),
        action_lines,
    ));
    body.extend(Line::add_prefix_line(
        line("// Enter the initial target of the state machine"),
        enter_lines,
    ));
    function_class_member(
        Some("Initialize the state machine".to_string()),
        "initBase".to_string(),
        vec![
            Param::new(Type::new("const FwEnumStoreType"), "id")
                .with_comment("The state machine ID"),
        ],
        "void",
        body,
        SvQualifier::NonSv,
        false,
    )
}

fn get_getter_members(c: &Context) -> Vec<ClassMember> {
    let get_state = function_class_member(
        Some("Get the state".to_string()),
        "getState".to_string(),
        Vec::new(),
        &format!("{}::State", c.class_name),
        lines("return this->m_state;"),
        SvQualifier::NonSv,
        true,
    );
    add_access_tag_and_comment(
        "public",
        "Getter functions",
        vec![get_state],
        LinesOutput::Both,
        None,
    )
}

fn get_send_signal_members(c: &Context) -> Vec<ClassMember> {
    let members = c
        .state_machine
        .signals
        .iter()
        .map(|sym| get_send_signal_member(c, sym))
        .collect();
    add_access_tag_and_comment(
        "public",
        "Send signal functions",
        members,
        LinesOutput::Both,
        None,
    )
}

fn get_send_signal_member(c: &Context, sym: &StateMachineSymbol) -> ClassMember {
    function_class_member(
        annotation(sym),
        c.get_send_signal_function_name(sym),
        c.get_value_params_with_type_name_opt(value_type_name(sym)),
        "void",
        get_send_signal_member_lines(c, sym),
        SvQualifier::NonSv,
        false,
    )
}

fn get_send_signal_member_lines(c: &Context, signal: &StateMachineSymbol) -> Vec<Line> {
    let mut body: Vec<Line> = c
        .leaf_state_symbols
        .iter()
        .flat_map(|state| get_send_signal_member_case_lines(c, signal, state))
        .collect();
    body.extend(lines(
        "default:\n  FW_ASSERT(false, static_cast<FwAssertArgType>(this->m_state));\n  break;",
    ));
    wrap_in_switch("this->m_state", body)
}

fn get_send_signal_member_case_lines(
    c: &Context,
    signal: &StateMachineSymbol,
    state: &StateMachineSymbol,
) -> Vec<Line> {
    let transition_map = &c.state_machine.sma.flattened_state_transition_map;
    let guarded_transition = transition_map.get(signal).and_then(|m| m.get(state));
    let mut ll = vec![line(format!("case {}:", c.write_state_name(state)))];
    ll.extend(
        guarded_transition
            .map(|gt| c.write_guarded_transition(signal, gt))
            .unwrap_or_default()
            .into_iter()
            .chain(lines("break;"))
            .map(indent_in),
    );
    ll
}

fn get_action_members(c: &Context) -> Vec<ClassMember> {
    let members = c
        .state_machine
        .actions
        .iter()
        .map(|sym| {
            function_class_member(
                annotation(sym),
                c.get_action_function_name(sym),
                c.get_params_with_type_name_opt(value_type_name(sym)),
                "void",
                Vec::new(),
                SvQualifier::PureVirtual,
                false,
            )
        })
        .collect();
    add_access_tag_and_comment("protected", "Actions", members, LinesOutput::Hpp, None)
}

fn get_guard_members(c: &Context) -> Vec<ClassMember> {
    let members = c
        .state_machine
        .guards
        .iter()
        .map(|sym| {
            function_class_member(
                annotation(sym),
                c.get_guard_function_name(sym),
                c.get_params_with_type_name_opt(value_type_name(sym)),
                "bool",
                Vec::new(),
                SvQualifier::PureVirtual,
                true,
            )
        })
        .collect();
    add_access_tag_and_comment("protected", "Guards", members, LinesOutput::Hpp, None)
}

fn get_entry_members(c: &Context) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "private",
        "State and choice entry",
        entry_fns::write(c),
        LinesOutput::Both,
        None,
    )
}

fn get_variable_members() -> Vec<ClassMember> {
    let mut ll = vec![Line::blank()];
    ll.extend(lines(
        "//! The state machine ID\n\
         FwEnumStoreType m_id = 0;\n\
         \n\
         //! The state\n\
         State m_state = State::__FPRIME_UNINITIALIZED;",
    ));
    add_access_tag_and_comment(
        "protected",
        "Member variables",
        vec![lines_class_member(ll, LinesOutput::Hpp)],
        LinesOutput::Hpp,
        None,
    )
}
