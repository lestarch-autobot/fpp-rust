//! The diagnostic of each semantic error: the message text of the reference (`Error.scala`) and its notes.

use crate::errors::SemanticError;
use fpp_core::{Diagnostic, Level, Span, Spanned};

/// Renders `n` as a count of telemetry channels, e.g. `1 telemetry channel`
fn count_telemetry_channels(n: usize) -> String {
    format!("{} telemetry channel{}", n, if n == 1 { "" } else { "s" })
}

/// The notes that several errors share
trait SharedNotes {
    /// Add `heading` on a line of its own, followed by the locations `locs`,
    /// if there are any
    fn locs_annotation(self, heading: &str, locs: impl IntoIterator<Item = Span>) -> Self;

    /// Add a location that the reference prints without a heading. An editor
    /// shows it with `editor_note`.
    fn loc_line(self, loc: Span, editor_note: impl Into<String>) -> Self;

    /// Add a line that the reference prints as it is, and that an editor
    /// shows as a note
    fn plain_line(self, line: impl Into<String>) -> Self;

    /// Note the location of a port matching
    fn matching_loc_note(self, matching_loc: Span) -> Self;

    /// Note the location of a previous occurrence
    fn prev_loc_note(self, prev_loc: Span) -> Self;
}

impl SharedNotes for Diagnostic {
    fn locs_annotation(self, heading: &str, locs: impl IntoIterator<Item = Span>) -> Self {
        locs.into_iter()
            .enumerate()
            .fold(self, |diag, (i, loc)| match i {
                0 => diag.span_annotation(loc, heading),
                _ => diag.loc_line(loc, heading),
            })
    }

    fn loc_line(self, loc: Span, editor_note: impl Into<String>) -> Self {
        self.span_reference_line(loc, "")
            .span_editor_note(loc, editor_note)
    }

    fn plain_line(self, line: impl Into<String>) -> Self {
        let line = line.into();
        self.reference_line(line.clone()).editor_note(line)
    }

    fn matching_loc_note(self, matching_loc: Span) -> Self {
        self.span_note(matching_loc, "port matching is specified here")
    }

    fn prev_loc_note(self, prev_loc: Span) -> Self {
        self.span_note(prev_loc, "previous occurrence is here")
    }
}

impl From<SemanticError> for Diagnostic {
    fn from(val: SemanticError) -> Self {
        match val {
            SemanticError::AnnotatedError { error, notes } => notes
                .into_iter()
                .fold(Diagnostic::from(*error), |out, note| out.note(note)),
            SemanticError::ReferenceException { error, exception } => {
                Diagnostic::from(*error).reference_exception(exception)
            }
            SemanticError::EmptyArray { loc } => {
                Diagnostic::new(loc, Level::Error, "array expression may not be empty")
            }
            SemanticError::ChannelNotInDictionary {
                loc,
                channel_name,
                topology_name,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "channel {} is not in the dictionary for topology {}",
                    channel_name, topology_name
                ),
            ),
            SemanticError::DivisionByZero { loc } => {
                Diagnostic::new(loc, Level::Error, "division by zero")
            }
            SemanticError::DuplicateConnectionAtMatchedPort {
                loc,
                port,
                port_num,
                prev_loc,
                matching_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate connection at matched port {}[{}]", port, port_num),
            )
            .prev_loc_note(prev_loc)
            .matching_loc_note(matching_loc),
            SemanticError::DuplicateDictionaryName {
                kind,
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate {} name {}", kind, name),
            )
            .prev_loc_note(prev_loc),
            SemanticError::DuplicateEnumValue {
                value,
                loc,
                prev_loc,
            } => Diagnostic::new(loc, Level::Error, format!("duplicate enum value {}", value))
                .prev_loc_note(prev_loc),
            SemanticError::DuplicateIdValue {
                value,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate identifier value {}", value),
            )
            .prev_loc_note(prev_loc),
            SemanticError::DuplicateInitSpecifier {
                phase,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate initialization for phase {}", phase),
            )
            .prev_loc_note(prev_loc),
            SemanticError::DuplicateInstance {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(loc, Level::Error, format!("duplicate instance {}", name))
                .prev_loc_note(prev_loc),
            SemanticError::DuplicateLimit { loc, prev_loc } => {
                Diagnostic::new(loc, Level::Error, "duplicate limit")
                    .prev_loc_note(prev_loc)
            }
            SemanticError::DuplicateMatchedConnection {
                loc,
                prev_loc,
                matching_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                "duplicate connection between a matched port array and a single instance",
            )
            .prev_loc_note(prev_loc)
            .matching_loc_note(matching_loc)
            .note("each port in a matched port array must be connected to a separate instance"),
            SemanticError::DuplicateOpcodeValue {
                value,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate opcode value {}", value),
            )
            .prev_loc_note(prev_loc),
            SemanticError::DuplicateOutputConnection {
                loc,
                port_num,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate connection at output port {}", port_num),
            )
            .prev_loc_note(prev_loc),
            SemanticError::DuplicateParameter {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(loc, Level::Error, format!("duplicate parameter {}", name))
                .span_note(prev_loc, "previous parameter is here"),
            SemanticError::DuplicatePattern {
                kind,
                loc,
                prev_loc,
            } => Diagnostic::new(loc, Level::Error, format!("duplicate {} pattern", kind))
                .prev_loc_note(prev_loc),
            SemanticError::DuplicatePortInstance {
                name,
                loc,
                import_locs,
                prev_loc,
                prev_import_locs,
            } => {
                let diag = Diagnostic::new(
                    loc,
                    Level::Error,
                    format!("duplicate port instance {}", name),
                );
                let diag = diag.locs_annotation("port imported from here", import_locs);
                let diag = diag.span_note(prev_loc, "previous instance is here");
                diag.locs_annotation(
                    "previous instance imported from here",
                    prev_import_locs.into_iter().rev(),
                )
            }
            SemanticError::DuplicateStateMachineInstance {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate state machine instance name {}", name),
            )
            .prev_loc_note(prev_loc),
            SemanticError::DuplicateStructMember {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate struct member {}", name),
            )
            .span_note(prev_loc, "previous member is here"),
            SemanticError::DuplicateSystemDefinition { loc, prev_loc } => {
                Diagnostic::new(loc, Level::Error, "duplicate system definition")
                    .span_note(prev_loc, "previous definition is here")
                    .note("each model may have at most one system definition")
            }
            SemanticError::DuplicateTlmPacketSet {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate telemetry packet set {}", name),
            )
            .span_note(prev_loc, "previous set is here"),
            SemanticError::DuplicateInterface {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(loc, Level::Error, format!("duplicate interface {}", name))
                .prev_loc_note(prev_loc),
            SemanticError::ImplicitDuplicateConnectionAtMatchedPort {
                loc,
                port,
                port_num,
                implying_loc,
                matching_loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("implicit duplicate connection at matched port {}[{}]", port, port_num),
            )
            .span_note(implying_loc, "connection is implied here")
            .span_note(matching_loc, "because of matching specified here")
            .span_note(prev_loc, "conflicting connection is here"),
            SemanticError::InconsistentDictionarySpecifier { loc, prev_loc } => {
                Diagnostic::new(loc, Level::Error, "inconsistent location specifier")
                    .prev_loc_note(prev_loc)
                    .note("one specifies dictionary and one does not")
            }
            SemanticError::InconsistentLocationPath {
                loc,
                path,
                prev_loc,
                prev_path,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("inconsistent location path {}", path),
            )
            .span_note(prev_loc, "previous occurrence is here")
            .plain_line(format!("previous path is {}", prev_path)),
            SemanticError::IncorrectDictionarySpecifier { loc, def_loc } => {
                Diagnostic::new(loc, Level::Error, "incorrect location specifier")
                    .span_note(def_loc, "actual definition is here")
                    .note("one specifies dictionary and one does not")
            }
            SemanticError::IncorrectLocationPath {
                loc,
                specified_path,
                actual_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("incorrect location path {}", specified_path),
            )
            .reference_line(format!(
                "actual location is {}",
                actual_loc.reference_location()
            ))
            .span_editor_note(actual_loc, "actual location is here"),
            SemanticError::InvalidAnonStructMember {
                member_name,
                loc,
                def_loc,
            } => {
                let diag = Diagnostic::new(
                    loc,
                    Level::Error,
                    format!("no member {} in anonymous struct value", member_name),
                );
                match def_loc {
                    Some(def_loc) => diag.span_note(def_loc, "symbol is defined here"),
                    None => diag,
                }
            }
            SemanticError::InvalidArraySize { loc, size } => Diagnostic::new(
                loc,
                Level::Error,
                format!("invalid array size {}", size),
            )
            .note("size must be greater than zero"),
            SemanticError::InvalidCommand { loc, msg } => Diagnostic::new(loc, Level::Error, msg),
            SemanticError::InvalidInterfaceInstance {
                loc,
                instance_name,
                top_name,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "instance {} is not a member of topology {}",
                    instance_name, top_name
                ),
            ),
            SemanticError::InvalidConnection {
                loc,
                msg,
                from_loc,
                to_loc,
                from_port_def_loc,
                to_port_def_loc,
            } => {
                let mut d = Diagnostic::new(loc, Level::Error, msg)
                    .span_note(from_loc, "from port is specified here")
                    .span_note(to_loc, "to port is specified here");
                if let Some(l) = from_port_def_loc {
                    d = d.span_note(l, "from port type is defined here");
                }
                if let Some(l) = to_port_def_loc {
                    d = d.span_note(l, "to port type is defined here");
                }
                d
            }
            SemanticError::InvalidDataProducts { loc, msg } => {
                Diagnostic::new(loc, Level::Error, msg)
            }
            SemanticError::InvalidDefComponentInstance { name, loc, msg } => Diagnostic::new(
                loc,
                Level::Error,
                format!("invalid component instance definition {}: {}", name, msg),
            ),
            SemanticError::InvalidEnumConstants { loc } => Diagnostic::new(
                loc,
                Level::Error,
                "enum constants must be all explicit or all implied",
            ),
            SemanticError::InvalidEvent { loc, msg } => Diagnostic::new(loc, Level::Error, msg),
            SemanticError::InvalidFormatString {
                loc,
                msg,
                context,
                field_loc,
            } => {
                // The reference reports the string as a whole, and shows where
                // a parse error is on lines of their own
                let diag = match context {
                    Some(context) => Diagnostic::new(loc, Level::Error, "invalid format string: ")
                        .reference_line(context)
                        .reference_line(msg.clone()),
                    None => Diagnostic::new(
                        loc,
                        Level::Error,
                        format!("invalid format string: {}", msg),
                    ),
                };
                match field_loc {
                    Some(field_loc) => diag.span_editor_note(field_loc, msg),
                    None => diag,
                }
            }
            SemanticError::InvalidIntValue { loc, v, msg } => match v {
                None => Diagnostic::new(loc, Level::Error, msg),
                Some(v) => {
                    Diagnostic::new(loc, Level::Error, format!("invalid integer value {}", v))
                        .plain_line(msg)
                }
            },
            SemanticError::InvalidInternalPort { loc, msg } => {
                Diagnostic::new(loc, Level::Error, msg)
            }
            SemanticError::InvalidPattern { loc, msg } => Diagnostic::new(loc, Level::Error, msg),
            SemanticError::InvalidPortInstance { loc, msg, def_loc } => {
                Diagnostic::new(loc, Level::Error, msg).span_note(def_loc, "port definition is here")
            }
            SemanticError::InvalidPortInstanceId {
                loc,
                port_name,
                symbol_kind,
                interface_name,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "{} is not a port instance of {} {}",
                    port_name, symbol_kind, interface_name
                ),
            ),
            SemanticError::InvalidPortKind { loc, msg, spec_loc } => {
                Diagnostic::new(loc, Level::Error, msg)
                    .span_note(spec_loc, "port instance is specified here")
            }
            SemanticError::InvalidPortMatching { loc, msg } => {
                Diagnostic::new(loc, Level::Error, msg)
            }
            SemanticError::InvalidPortNumber {
                loc,
                port_number,
                port,
                size,
                spec_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "invalid port number {} for port {} (max is {})",
                    port_number,
                    port,
                    size - 1
                ),
            )
            .span_note(spec_loc, "port instance is specified here"),
            SemanticError::InvalidPriority { loc } => Diagnostic::new(
                loc,
                Level::Error,
                "only async input may have a priority",
            ),
            SemanticError::InvalidQueueFull { loc } => Diagnostic::new(
                loc,
                Level::Error,
                "only async input may have queue full behavior",
            ),
            SemanticError::InvalidShiftAmount { loc } => {
                Diagnostic::new(loc, Level::Error, "invalid shift amount").note(
                    "shift amount must be a non-negative value that must be in the range [0,255]",
                )
            }
            SemanticError::InvalidSpecialPort { loc, msg } => {
                Diagnostic::new(loc, Level::Error, msg)
            }
            SemanticError::InvalidStringSize { loc, size } => Diagnostic::new(
                loc,
                Level::Error,
                format!("invalid string size {}", size),
            ),
            SemanticError::InvalidQualifier {
                name,
                loc,
                msg,
                def_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("invalid qualifier {}: {}", name, msg),
            )
            .span_note(def_loc, "symbol is defined here"),
            SemanticError::InvalidStructMember {
                member_name,
                loc,
                struct_type_name,
                def_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "no member {} in struct type {}",
                    member_name, struct_type_name
                ),
            )
            .span_note(def_loc, "symbol is defined here"),
            SemanticError::InvalidTypeForMemberSelection {
                member_name,
                loc,
                type_name,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("no member {} in value of type {}", member_name, type_name),
            ),
            SemanticError::InvalidSymbol {
                name,
                loc,
                msg,
                def_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("invalid use of symbol {}: {}", name, msg),
            )
            .span_note(def_loc, "symbol is defined here"),
            SemanticError::InvalidTlmChannelName {
                loc,
                channel_name,
                component_name,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "{} is not a telemetry channel of component {}",
                    channel_name, component_name
                ),
            ),
            SemanticError::InvalidTlmPacketSet { loc, name, msg } => Diagnostic::new(
                loc,
                Level::Error,
                format!("invalid telemetry packet set {}", name),
            )
            .plain_line(msg),
            // The reference reports the first channel only. The other
            // channels are help for the editor.
            SemanticError::TlmPacketSetChannelsNotCovered {
                loc,
                name,
                instance_loc,
                channel_loc,
                channels,
            } => {
                let diag = Diagnostic::new(
                    loc,
                    Level::Error,
                    format!("invalid telemetry packet set {}", name),
                )
                .reference_line(format!(
                    "telemetry channel {} is neither used nor marked as omitted",
                    channels[0]
                ))
                .reference_line("")
                .span_note(instance_loc, "component instance is specified here")
                .reference_line("")
                .span_note(channel_loc, "telemetry channel is specified here")
                .editor_note(format!(
                    "{} {} neither used nor marked as omitted",
                    count_telemetry_channels(channels.len()),
                    if channels.len() == 1 { "is" } else { "are" },
                ));
                channels.into_iter().fold(diag, Diagnostic::editor_note)
            }
            SemanticError::TlmPacketSetChannelsUsedAndOmitted {
                loc,
                name,
                channels,
            } => {
                let (first_channel, first_used_loc, first_omitted_loc) = &channels[0];
                let diag = Diagnostic::new(
                    loc,
                    Level::Error,
                    format!("invalid telemetry packet set {}", name),
                )
                .plain_line(format!(
                    "telemetry channel {} is both used and marked omitted",
                    first_channel
                ))
                .reference_line("")
                .span_note(*first_used_loc, "used here")
                .reference_line("")
                .span_note(*first_omitted_loc, "marked omitted here");
                channels
                    .into_iter()
                    .skip(1)
                    .fold(diag, |diag, (channel, used_loc, omitted_loc)| {
                        diag.span_editor_note(used_loc, format!("{} is used here", channel))
                            .span_editor_note(omitted_loc, format!("{} is marked omitted here", channel))
                    })
            }
            SemanticError::InvalidType { loc, msg, notes } => notes
                .into_iter()
                .fold(Diagnostic::new(loc, Level::Error, msg), |diag, (loc, note)| {
                    // The reference prints a blank line, the location, and
                    // then what the location is
                    diag.reference_line("")
                        .loc_line(loc, note.clone())
                        .reference_line(note)
                }),
            SemanticError::MismatchedPortNumbers {
                p1_loc,
                p1_number,
                p2_loc,
                p2_number,
                matching_loc,
            } => Diagnostic::new(
                p1_loc,
                Level::Error,
                format!("mismatched port numbers ({} vs. {})", p1_number, p2_number),
            )
            .span_note(p2_loc, "conflicting port number is here")
            .matching_loc_note(matching_loc),
            SemanticError::WrongNumberOfTemplateArguments {
                expand_loc,
                def_loc,
                expand_length,
                def_length,
            } => {
                let arguments = if def_length == 1 {
                    "argument"
                } else {
                    "arguments"
                };
                Diagnostic::new(
                    expand_loc,
                    Level::Error,
                    format!(
                        "expected {} template {}, got {}",
                        def_length, arguments, expand_length
                    ),
                )
                .span_note(def_loc, "template defined here")
            }
            SemanticError::InvalidTemplateArg {
                param_name,
                arg_loc,
                param_loc,
                msg,
            } => Diagnostic::new(
                arg_loc,
                Level::Error,
                format!("invalid argument for template parameter {}: {}", param_name, msg),
            )
            .span_note(param_loc, "template parameter is defined here"),
            SemanticError::TemplateParameterConflict {
                param_name,
                param_loc,
                def_loc,
            } => Diagnostic::new(
                param_loc,
                Level::Error,
                format!(
                    "template parameter {} conflicts with a definition in the template body",
                    param_name
                ),
            )
            .span_note(def_loc, "conflicting definition is here"),
            SemanticError::TemplateDefError { loc, msg, def_loc } => {
                Diagnostic::new(loc, Level::Error, msg)
                    .span_note(def_loc, "enclosing template is defined here")
            }
            SemanticError::TemplateExpandError {
                loc,
                msg,
                expand_loc,
            } => Diagnostic::new(loc, Level::Error, msg)
                .span_note(expand_loc, "enclosing template expansion is here"),
            SemanticError::MissingAsync { kind, loc } => Diagnostic::new(
                loc,
                Level::Error,
                format!("{} component must have async input", kind),
            ),
            SemanticError::MissingConnection { loc, matching_loc } => {
                Diagnostic::new(loc, Level::Error, "no match for this connection")
                    .matching_loc_note(matching_loc)
            }
            SemanticError::MissingConnectionsNotOrdered {
                matching_loc,
                missing,
            } => Diagnostic::new(
                matching_loc,
                Level::Error,
                format!(
                    "{missing} connections at this port matching have no match; fpp-check names \
                     the first of them, which the editor does not compute: the model has arrays \
                     too large to hash here"
                ),
            ),
            SemanticError::MissingPort {
                loc,
                spec_msg,
                port_msg,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("component with {} must have {}", spec_msg, port_msg),
            ),
            SemanticError::MissingPortMatching { loc } => Diagnostic::new(
                loc,
                Level::Error,
                "unmatched connection must go from or to a matched port",
            ),
            SemanticError::NoPortAvailableForMatchedNumbering {
                loc1,
                loc2,
                matching_loc,
            } => Diagnostic::new(loc1, Level::Error, "no port available for matched numbering")
                .unlocated()
                .span_note(loc1, "matched connections are specified here")
                .loc_line(loc2, "matched connections are specified here")
                .matching_loc_note(matching_loc)
                .note("to be available, a port number must be in bounds and unassigned at each of the matched ports"),
            SemanticError::OverlappingIdRanges {
                base_id1,
                name1,
                loc1,
                base_id2,
                max_id2,
                name2,
                loc2,
            } => Diagnostic::new(
                loc1,
                Level::Error,
                format!(
                    "base ID {} for instance {} lies inside the ID range [{}, {}] for instance {}",
                    base_id1, name1, base_id2, max_id2, name2
                ),
            )
            .unlocated()
            .span_annotation(loc1, format!("{} is defined here", name1))
            .span_annotation(loc2, format!("{} is defined here", name2)),
            SemanticError::InterfaceImport { import_loc, err } => {
                Diagnostic::new(import_loc, Level::Error, "failed to import interface")
                    .span_note_diagnostic((*err).into())
            }
            SemanticError::PortInterfaceMissingPort { loc } => {
                Diagnostic::new(loc, Level::Error, "port instance missing")
            }
            SemanticError::PortInterfaceInvalidPort { loc, def_loc } => Diagnostic::new(
                loc,
                Level::Error,
                "port instance does not match definition in interface:",
            )
            .loc_line(def_loc, "interface definition is here"),
            SemanticError::InterfaceImplements { loc, err } => {
                Diagnostic::new(loc, Level::Error, "port interface not implemented")
                    .span_note_diagnostic((*err).into())
            }
            SemanticError::PassiveAsync { loc, import_locs } => {
                let diag = Diagnostic::new(
                    loc,
                    Level::Error,
                    "passive component may not have async input",
                );
                diag.locs_annotation(
                    "port instance was imported from here",
                    import_locs.into_iter().rev(),
                )
            }
            SemanticError::PassiveStateMachine { loc } => Diagnostic::new(
                loc,
                Level::Error,
                "passive component may not have a state machine instance",
            ),
            SemanticError::RedefinedSymbol {
                name,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("redefinition of symbol {}", name),
            )
            .span_note(prev_loc, "previous definition is here"),

            // State machine semantic errors
            SemanticError::CallSiteTypeMismatch {
                loc,
                te_kind,
                te_ty,
                site_kind,
                site_ty,
            } => Diagnostic::new(loc, Level::Error, format!("type mismatch at {}", te_kind))
                .plain_line(format!("type of {} is {}", te_kind, te_ty))
                .plain_line(format!("type of {} is {}", site_kind, site_ty)),
            SemanticError::DuplicateSignal {
                sig_name,
                state_name,
                loc,
                prev_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!("duplicate use of signal {} in state {}", sig_name, state_name),
            )
            .span_note(prev_loc, "previous use is here"),
            SemanticError::InvalidInitialTransition { loc, msg, path, duplicate } => {
                let mut d = Diagnostic::new(loc, Level::Error, msg);
                for span in path {
                    d = d.span_note(span, "transition path goes here");
                }
                for span in duplicate {
                    d = d.span_editor_note(span, "initial transition defined here");
                }
                d
            }
            SemanticError::ChoiceCycle { loc, path } => {
                let mut d = Diagnostic::new(loc, Level::Error, "encountered a choice cycle:");
                for (span, kind, end_name) in path {
                    d = d
                        .reference_line(format!(
                            "  {kind} at {} to {end_name}",
                            span.reference_position()
                        ))
                        .span_editor_note(span, format!("{kind} to {end_name}"));
                }
                d
            }
            SemanticError::ChoiceTypeMismatch {
                loc,
                to_loc1,
                to1,
                to_loc2,
                to2,
            } => Diagnostic::new(loc, Level::Error, "type mismatch at choice")
                .loc_line(to_loc1, format!("type of transition is {}", to1))
                .reference_line(format!("type of transition is {}", to1))
                .loc_line(to_loc2, format!("type of transition is {}", to2))
                .reference_line(format!("type of transition is {}", to2)),
            SemanticError::UnreachableNode { name, loc } => {
                Diagnostic::new(loc, Level::Error, format!("{} is unreachable", name))
            }
            // End of state machine semantic errors

            SemanticError::TooManyOutputPorts {
                loc,
                num_ports,
                array_size,
                instance_loc,
            } => Diagnostic::new(
                loc,
                Level::Error,
                format!(
                    "too many ports connected here (found {}, max is {})",
                    num_ports, array_size
                ),
            )
            .span_note(instance_loc, "for this component instance"),
            SemanticError::TypeMismatch { loc, msg, reason } => {
                let diag = Diagnostic::new(loc, Level::Error, msg);
                match reason {
                    Some(reason) => reason.annotate(diag),
                    None => diag,
                }
            }
            SemanticError::UndefinedSymbol {
                name,
                symbol_kind,
                loc,
            } => Diagnostic::new(loc, Level::Error, format!("symbol {} is not defined", name))
                .note(format!("looking for a {} here", symbol_kind)),
            SemanticError::UseDefCycle {
                loc,
                use_def_matching_list,
            } => use_def_matching_list.iter().fold(
                Diagnostic::new(loc, Level::Error, "encountered a use-def cycle:"),
                // Each definition on the path holds the next use, and the last
                // one is the location of the error, so the notes show the uses
                |out, m| {
                    out.reference_line(format!("  {}", m.reference_string()))
                        .span_editor_note(m.node_id.span(), m.to_string())
                },
            ),
        }
    }
}
