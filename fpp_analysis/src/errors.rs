use crate::semantics::{TypeConversionError, UseDefMatching};
use fpp_core::{Diagnostic, Span};
use num_bigint::BigInt;
use std::cell::RefCell;

mod diagnostic;

/// A semantic error
#[derive(Debug)]
pub enum SemanticError {
    /// An error with notes
    AnnotatedError {
        error: Box<SemanticError>,
        notes: Vec<String>,
    },
    /// An error on an input for which the reference has no error: it ends
    /// with the uncaught exception `exception` (its class and message, as
    /// the Java runtime prints them). The compiler tools print the line of
    /// the exception; editors show `error`.
    ReferenceException {
        error: Box<SemanticError>,
        exception: String,
    },
    /// Empty array
    EmptyArray {
        loc: Span,
    },
    /// Channel not in dictionary
    ChannelNotInDictionary {
        loc: Span,
        channel_name: String,
        topology_name: String,
    },
    /// Division by zero
    DivisionByZero {
        loc: Span,
    },
    /// Duplicate connection at matched port
    DuplicateConnectionAtMatchedPort {
        loc: Span,
        port: String,
        port_num: i128,
        prev_loc: Span,
        matching_loc: Span,
    },
    /// Duplicate name in dictionary
    DuplicateDictionaryName {
        kind: String,
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate enum value
    DuplicateEnumValue {
        value: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate ID value
    DuplicateIdValue {
        value: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate init specifier
    DuplicateInitSpecifier {
        phase: i128,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate instance
    DuplicateInstance {
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate telemetry channel limit
    DuplicateLimit {
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate matched connection
    DuplicateMatchedConnection {
        loc: Span,
        prev_loc: Span,
        matching_loc: Span,
    },
    /// Duplicate opcode value
    DuplicateOpcodeValue {
        value: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate output port
    DuplicateOutputConnection {
        loc: Span,
        port_num: i128,
        prev_loc: Span,
    },
    /// Duplicate parameter
    DuplicateParameter {
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate pattern
    DuplicatePattern {
        kind: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate port instance
    DuplicatePortInstance {
        name: String,
        loc: Span,
        import_locs: Vec<Span>,
        prev_loc: Span,
        prev_import_locs: Vec<Span>,
    },
    /// Duplicate state machine instance
    DuplicateStateMachineInstance {
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate struct member
    DuplicateStructMember {
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate system definition
    DuplicateSystemDefinition {
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate telemetry packet set
    DuplicateTlmPacketSet {
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Duplicate interface
    DuplicateInterface {
        name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Implicit duplicate connection at matched port
    ImplicitDuplicateConnectionAtMatchedPort {
        loc: Span,
        port: String,
        port_num: i128,
        implying_loc: Span,
        matching_loc: Span,
        prev_loc: Span,
    },
    /// Inconsistent dictionary specifiers in location specifiers
    InconsistentDictionarySpecifier {
        /// Location of the location specifier
        loc: Span,
        /// Location of the previous specifier
        prev_loc: Span,
    },
    /// Inconsistent location specifiers
    InconsistentLocationPath {
        /// Location of the file string literal of this specifier
        loc: Span,
        /// The path named by this specifier
        path: String,
        /// Location of the file string literal of the previous specifier for the
        /// same symbol
        prev_loc: Span,
        /// The path named by the previous specifier
        prev_path: String,
    },
    /// Incorrect dictionary specifier in location specifier
    IncorrectDictionarySpecifier {
        /// Location of the location specifier
        loc: Span,
        /// Location of the actual definition
        def_loc: Span,
    },
    /// Incorrect location specifiers
    IncorrectLocationPath {
        /// Location of the file string literal in the location specifier
        loc: Span,
        /// The path named by the specifier
        specified_path: String,
        /// Location of the actual definition (in the translation unit)
        actual_loc: Span,
    },
    /// No member in anonymous struct type
    InvalidAnonStructMember {
        member_name: String,
        loc: Span,
        /// The definition of the symbol whose value has no such member, if
        /// the selection is from a symbol
        def_loc: Option<Span>,
    },
    /// Invalid array size
    InvalidArraySize {
        loc: Span,
        size: i128,
    },
    /// Invalid command
    InvalidCommand {
        loc: Span,
        msg: String,
    },
    /// Invalid interface instance
    InvalidInterfaceInstance {
        loc: Span,
        instance_name: String,
        top_name: String,
    },
    /// Invalid connection
    InvalidConnection {
        loc: Span,
        msg: String,
        from_loc: Span,
        to_loc: Span,
        from_port_def_loc: Option<Span>,
        to_port_def_loc: Option<Span>,
    },
    /// Invalid data products
    InvalidDataProducts {
        loc: Span,
        msg: String,
    },
    /// Invalid component instance definition
    InvalidDefComponentInstance {
        name: String,
        loc: Span,
        msg: String,
    },
    /// Invalid enum constants
    InvalidEnumConstants {
        loc: Span,
    },
    /// Invalid event
    InvalidEvent {
        loc: Span,
        msg: String,
    },
    /// Invalid format string
    InvalidFormatString {
        /// The location of the format string
        loc: Span,
        msg: String,
        /// For a string that does not parse: the line of the string holding
        /// the error, with a caret under the error position
        context: Option<String>,
        /// The location of the error inside the format string, where the
        /// source has it
        field_loc: Option<Span>,
    },
    /// Invalid integer value
    InvalidIntValue {
        loc: Span,
        v: Option<BigInt>,
        msg: String,
    },
    /// Invalid internal port
    InvalidInternalPort {
        loc: Span,
        msg: String,
    },
    /// Invalid connection pattern
    InvalidPattern {
        loc: Span,
        msg: String,
    },
    /// Invalid port instance
    InvalidPortInstance {
        loc: Span,
        msg: String,
        def_loc: Span,
    },
    /// Invalid port instance identifier
    InvalidPortInstanceId {
        loc: Span,
        port_name: String,
        symbol_kind: String,
        interface_name: String,
    },
    /// Invalid port kind
    InvalidPortKind {
        loc: Span,
        msg: String,
        spec_loc: Span,
    },
    /// Invalid port matching
    InvalidPortMatching {
        loc: Span,
        msg: String,
    },
    /// Invalid port number
    InvalidPortNumber {
        loc: Span,
        port_number: i128,
        port: String,
        size: i128,
        spec_loc: Span,
    },
    /// Invalid priority specifier
    InvalidPriority {
        loc: Span,
    },
    /// Invalid queue full specifier
    InvalidQueueFull {
        loc: Span,
    },
    /// Invalid shift amount
    InvalidShiftAmount {
        loc: Span,
    },
    /// Invalid special port
    InvalidSpecialPort {
        loc: Span,
        msg: String,
    },
    /// Invalid string size
    InvalidStringSize {
        loc: Span,
        size: BigInt,
    },
    /// Invalid qualifier
    InvalidQualifier {
        name: String,
        loc: Span,
        msg: String,
        def_loc: Span,
    },
    /// No member in struct type
    InvalidStructMember {
        member_name: String,
        loc: Span,
        struct_type_name: String,
        def_loc: Span,
    },
    /// No member in a value whose type has no members
    InvalidTypeForMemberSelection {
        member_name: String,
        loc: Span,
        type_name: String,
    },
    /// Invalid symbol
    InvalidSymbol {
        name: String,
        loc: Span,
        msg: String,
        def_loc: Span,
    },
    /// Invalid telemetry channel identifier name
    InvalidTlmChannelName {
        loc: Span,
        channel_name: String,
        component_name: String,
    },
    /// Invalid telemetry packet set
    InvalidTlmPacketSet {
        loc: Span,
        name: String,
        msg: String,
    },
    /// Telemetry channels of a packet set that are neither used nor marked as
    /// omitted
    TlmPacketSetChannelsNotCovered {
        loc: Span,
        name: String,
        /// Where the topology specifies the component instance of the first
        /// uncovered channel
        instance_loc: Span,
        /// Where the first uncovered channel is specified
        channel_loc: Span,
        /// The qualified names of the uncovered channels, in dictionary order
        channels: Vec<String>,
    },
    /// Telemetry channels of a packet set that are both used and marked as
    /// omitted
    TlmPacketSetChannelsUsedAndOmitted {
        loc: Span,
        name: String,
        /// For each channel, its qualified name, a location where it is used,
        /// and a location where it is marked as omitted, in dictionary order
        channels: Vec<(String, Span, Span)>,
    },
    /// Invalid type
    InvalidType {
        loc: Span,
        msg: String,
        /// The chain of locations explaining why the type is invalid
        notes: Vec<(Span, String)>,
    },
    /// Mismatched port numbers
    MismatchedPortNumbers {
        p1_loc: Span,
        p1_number: i128,
        p2_loc: Span,
        p2_number: i128,
        matching_loc: Span,
    },
    /// Wrong number of template arguments
    WrongNumberOfTemplateArguments {
        expand_loc: Span,
        def_loc: Span,
        expand_length: usize,
        def_length: usize,
    },
    /// Template argument of the wrong kind
    InvalidTemplateArg {
        param_name: String,
        arg_loc: Span,
        param_loc: Span,
        msg: String,
    },
    /// Template parameter conflicts with a definition in the template body
    TemplateParameterConflict {
        param_name: String,
        param_loc: Span,
        def_loc: Span,
    },
    /// Error in a member of a module template definition
    TemplateDefError {
        loc: Span,
        msg: String,
        def_loc: Span,
    },
    /// Error in a member of a template expansion
    TemplateExpandError {
        loc: Span,
        msg: String,
        expand_loc: Span,
    },
    /// Missing async input
    MissingAsync {
        kind: String,
        loc: Span,
    },
    /// Missing connection
    MissingConnection {
        loc: Span,
        matching_loc: Span,
    },
    /// Two or more connections at a matched port have no match, and the
    /// hashing that orders them passes the bound of the analysis
    /// (`Analysis::bound_hash_work`)
    MissingConnectionsNotOrdered {
        matching_loc: Span,
        missing: usize,
    },
    /// Missing port
    MissingPort {
        loc: Span,
        spec_msg: String,
        port_msg: String,
    },
    MissingPortMatching {
        loc: Span,
    },
    /// Matched port numbering could not find a valid port number
    NoPortAvailableForMatchedNumbering {
        loc1: Span,
        loc2: Span,
        matching_loc: Span,
    },
    /// Overlapping ID ranges
    OverlappingIdRanges {
        base_id1: Box<BigInt>,
        name1: String,
        loc1: Span,
        base_id2: Box<BigInt>,
        max_id2: Box<BigInt>,
        name2: String,
        loc2: Span,
    },
    /// Error while importing an interface
    InterfaceImport {
        import_loc: Span,
        err: Box<SemanticError>,
    },
    /// A port is missing from a port interface
    PortInterfaceMissingPort {
        loc: Span,
    },
    /// A port does not match an expected signature
    PortInterfaceInvalidPort {
        loc: Span,
        def_loc: Span,
    },
    /// Error while checking whether an instance implements an interface
    InterfaceImplements {
        loc: Span,
        err: Box<SemanticError>,
    },
    /// Passive async input
    PassiveAsync {
        loc: Span,
        import_locs: Vec<Span>,
    },
    PassiveStateMachine {
        loc: Span,
    },
    /// Redefined symbol
    RedefinedSymbol {
        /// Name of the symbol being redefined
        name: String,
        /// Location of the duplicate symbol
        loc: Span,
        /// Location of the previous symbol that is clashing
        prev_loc: Span,
    },

    // State machine semantic errors
    /// Call site type mismatch
    CallSiteTypeMismatch {
        loc: Span,
        te_kind: String,
        te_ty: String,
        site_kind: String,
        site_ty: String,
    },
    /// Duplicate signal
    DuplicateSignal {
        sig_name: String,
        state_name: String,
        loc: Span,
        prev_loc: Span,
    },
    /// Invalid initial transition specifier
    InvalidInitialTransition {
        loc: Span,
        msg: String,
        /// Locations along the transition path (rendered as notes)
        path: Vec<Span>,
        /// The initial transitions of a state or state machine that has more
        /// than one (rendered as notes)
        duplicate: Vec<Span>,
    },
    /// Choice cycle
    ChoiceCycle {
        loc: Span,
        /// The transitions of the cycle: the location, the kind of transition
        /// and the name of the state or choice it goes to
        path: Vec<(Span, String, String)>,
    },
    /// Choice type mismatch
    ChoiceTypeMismatch {
        loc: Span,
        to_loc1: Span,
        to1: String,
        to_loc2: Span,
        to2: String,
    },
    /// Unreachable node in the transition graph
    UnreachableNode {
        name: String,
        loc: Span,
    },
    // End of state machine semantic errors
    /// Too many output ports
    TooManyOutputPorts {
        loc: Span,
        num_ports: i128,
        array_size: i128,
        instance_loc: Span,
    },
    /// Type mismatch
    TypeMismatch {
        loc: Span,
        msg: String,
        /// Why the conversion failed, when the mismatch is a failed type
        /// conversion. Rendered as notes after the message.
        reason: Option<Box<TypeConversionError>>,
    },
    /// Undefined symbol
    UndefinedSymbol {
        name: String,
        symbol_kind: String,
        loc: Span,
    },
    /// Use-def cycle
    UseDefCycle {
        loc: Span,
        /// The use-def matchings on the path that closes the cycle, in the
        /// order they were followed
        use_def_matching_list: Vec<UseDefMatching>,
    },
}

/// The result of a compilation step
pub type SemanticResult<T = ()> = Result<T, SemanticError>;

/// Wraps error as an AnnotatedError with notes
pub fn annotate_result<T>(r: SemanticResult<T>, notes: &[String]) -> SemanticResult<T> {
    match r {
        Err(error) if !notes.is_empty() => Err(SemanticError::AnnotatedError {
            error: Box::new(error),
            notes: notes.to_vec(),
        }),
        r => r,
    }
}

thread_local! {
    /// The notes of the [`annotate_emitted_errors`] calls in progress on this
    /// thread, outermost first
    static EMISSION_NOTES: RefCell<Vec<Vec<String>>> = const { RefCell::new(Vec::new()) };
}

/// Runs `f`, annotating every error that `f` emits with `notes`, as
/// [`annotate_result`] annotates an error result.
///
/// A pass emits an error where it finds it and goes on, rather than returning
/// it to the step that started the work. So to annotate the errors of a step,
/// the notes are attached when an error is emitted during the step. Calls
/// nest: an error emitted inside several of them carries the notes of the
/// innermost call first.
pub fn annotate_emitted_errors<T>(notes: Vec<String>, f: impl FnOnce() -> T) -> T {
    /// Removes the notes of a call when the call ends, even by unwinding
    struct Guard;
    impl Drop for Guard {
        fn drop(&mut self) {
            EMISSION_NOTES.with_borrow_mut(|stack| stack.pop());
        }
    }

    if notes.is_empty() {
        return f();
    }
    EMISSION_NOTES.with_borrow_mut(|stack| stack.push(notes));
    let _guard = Guard;
    f()
}

impl SemanticError {
    /// Record that the reference ends with an uncaught exception where this
    /// error is reported. See [`SemanticError::ReferenceException`].
    pub fn reference_exception(self, exception: impl Into<String>) -> SemanticError {
        SemanticError::ReferenceException {
            error: Box::new(self),
            exception: exception.into(),
        }
    }

    /// As [`SemanticError::reference_exception`], for the `InternalError`
    /// of the reference with the message `msg`
    pub fn reference_internal_error(self, msg: impl std::fmt::Display) -> SemanticError {
        self.reference_exception(format!("internal error: {msg}"))
    }

    /// Print the error
    pub fn emit(self) {
        match IN_MEMBER.get() {
            InMember::No => {
                OUTSIDE.set(OUTSIDE.get() + 1);
            }
            InMember::Valid => IN_MEMBER.set(InMember::Reported),
            // The member has its error: the reference reports one
            InMember::Reported => return,
            // The error may follow from the member that is left out: it
            // is counted, so that this member is left out too, and not
            // reported
            InMember::Follows => {
                EMITTED.set(EMITTED.get() + 1);
                return;
            }
        }
        EMITTED.set(EMITTED.get() + 1);
        let error = EMISSION_NOTES.with_borrow(|stack| {
            stack
                .iter()
                .rev()
                .fold(self, |error, notes| SemanticError::AnnotatedError {
                    error: Box::new(error),
                    notes: notes.clone(),
                })
        });
        if let Some(collected) = COLLECTED.take() {
            COLLECTED.set(Some(collected.with(error)));
            return;
        }
        Into::<Diagnostic>::into(error).emit();
    }

    /// Whether the error is of an endpoint of a connection: the port that it
    /// names, or what it is connected to
    fn is_of_an_endpoint(&self) -> bool {
        match self {
            SemanticError::AnnotatedError { error, .. }
            | SemanticError::ReferenceException { error, .. } => error.is_of_an_endpoint(),
            SemanticError::InvalidPortInstanceId { .. }
            | SemanticError::InvalidConnection { .. } => true,
            _ => false,
        }
    }
}

/// What [`collect_errors`] keeps
#[derive(Default)]
struct Collected {
    errors: Vec<(Diagnostic, bool)>,
    types_checked: bool,
}

impl Collected {
    fn with(mut self, error: SemanticError) -> Self {
        let of_a_value = self.types_checked && !error.is_of_an_endpoint();
        self.errors.push((error.into(), of_a_value));
        self
    }
}

thread_local! {
    static COLLECTED: std::cell::Cell<Option<Collected>> = const { std::cell::Cell::new(None) };
}

/// The errors of the analysis `f`, and whether each may depend on a value:
/// those of the passes up to the types of the expressions and those of the
/// endpoints of connections do not. None is reported.
pub(crate) fn collect_errors(f: impl FnOnce()) -> Vec<(Diagnostic, bool)> {
    /// Ends the collection, even by unwinding
    struct Guard;
    impl Drop for Guard {
        fn drop(&mut self) {
            COLLECTED.take();
        }
    }
    let _guard = Guard;
    COLLECTED.set(Some(Collected::default()));
    f();
    COLLECTED.take().map_or_else(Vec::new, |c| c.errors)
}

/// The passes up to the types of the expressions are done
pub(crate) fn types_are_checked() {
    if let Some(mut collected) = COLLECTED.take() {
        collected.types_checked = true;
        COLLECTED.set(Some(collected));
    }
}

thread_local! {
    /// The errors that this thread has emitted ([`SemanticError::emit`])
    static EMITTED: std::cell::Cell<u64> = const { std::cell::Cell::new(0) };
}

thread_local! {
    /// The errors that this thread has emitted outside a member
    /// ([`emitted_outside_the_rule`])
    static OUTSIDE: std::cell::Cell<u64> = const { std::cell::Cell::new(0) };
}

/// The number of errors that this thread has emitted outside the visit of
/// a member (`Analysis::member`, `Analysis::or_leave_out`). In an analysis that goes on past its errors such an error
/// leaves nothing out, so what depends on its cause is analyzed as if it
/// were valid: `fpp_analysis::errors_outside_the_rule` counts them, and the
/// tests of the editor require that there is none.
pub(crate) fn emitted_outside_the_rule() -> u64 {
    OUTSIDE.get()
}

/// Whether this thread visits a member for an analysis that goes on past
/// its errors (`Analysis::member`), and whether an error of the member was
/// emitted: such an analysis reports the first error of a member, as the
/// reference does, which ends there, and not what else is wrong with it
#[derive(Clone, Copy)]
pub(crate) enum InMember {
    No,
    Valid,
    Reported,
    /// The member uses a definition that holds a member left out
    Follows,
}

thread_local! {
    static IN_MEMBER: std::cell::Cell<InMember> = const { std::cell::Cell::new(InMember::No) };
}

/// The visit of a member starts (the state to give to [`leave_member`])
pub(crate) fn enter_member(follows: bool) -> InMember {
    let around = IN_MEMBER.get();
    IN_MEMBER.set(match (around, follows) {
        (InMember::Follows, _) | (_, true) => InMember::Follows,
        _ => InMember::Valid,
    });
    around
}

thread_local! {
    static DEFINITIONS_MAY_BE_MISSING: std::cell::Cell<bool> =
        const { std::cell::Cell::new(false) };
}

/// The analysis that starts on this thread has text that is not read as
/// written (`Analysis::text_not_read`), or has none
pub(crate) fn definitions_may_be_missing(may: bool) {
    DEFINITIONS_MAY_BE_MISSING.set(may)
}

/// Whether a name that is not defined may be the name of a definition in
/// text that is not read as written: the error then follows from the
/// syntax error there
pub(crate) fn a_definition_may_be_missing() -> bool {
    DEFINITIONS_MAY_BE_MISSING.get()
}

/// What the member being visited reports from here on follows from a
/// definition that is left out: it is counted and not reported
pub(crate) fn follows_from_here() {
    if let InMember::Valid = IN_MEMBER.get() {
        IN_MEMBER.set(InMember::Follows);
    }
}

/// The visit of a member ends: `around` is what [`enter_member`] returned
pub(crate) fn leave_member(around: InMember) {
    IN_MEMBER.set(around)
}

/// The number of errors that this thread has emitted: an analysis that
/// goes on past its errors leaves out the member that one was emitted in
/// (`Analysis::member`)
pub(crate) fn emitted() -> u64 {
    EMITTED.get()
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The tests of the editor require that no error is counted outside a
    /// member: the count must be one that such an error raises.
    #[test]
    fn an_error_outside_a_member_is_counted() {
        let mut diagnostics = vec![];
        let mut ctx =
            fpp_core::CompilerContext::new(fpp_errors::WriteEmitter::new(&mut diagnostics));
        fpp_core::run(&mut ctx, || {
            let file = fpp_core::SourceFile::new("a.fpp", "enum E { A = 1, B }\n".to_string());
            let loc = Span::new(file, 0, 4, None);
            let outside = emitted_outside_the_rule();
            SemanticError::InvalidEnumConstants { loc }.emit();
            assert_eq!(emitted_outside_the_rule(), outside + 1);
            // In a member the error is of the member
            let around = enter_member(false);
            SemanticError::InvalidEnumConstants { loc }.emit();
            leave_member(around);
            assert_eq!(emitted_outside_the_rule(), outside + 1);
        });
    }
}
