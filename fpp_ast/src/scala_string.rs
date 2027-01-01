//! `toString` of values of the Scala syntax tree (`ast/Ast.scala`,
//! `ast/AstNode.scala`).
//!
//! The reference prints a case class as its name and its fields in
//! parentheses, a case object as its name unless it overrides `toString`.
//! The text reaches the user where the reference ends with an uncaught
//! exception that names a symbol, which holds the node of its definition:
//! `internal error: invalid constant use symbol Module(...)`. This module
//! mirrors [`crate::scala_hash`], which ports the same case classes field by
//! field for their hash codes.

use fpp_core::Annotated;

use crate::scala_hash::reference_id;
use crate::*;

thread_local! {
    /// The template expansion specifiers that are printed without members
    /// (see [`without_generated_expansions`])
    static GENERATED_EXPANSIONS: std::cell::RefCell<Vec<fpp_core::Node>> =
        const { std::cell::RefCell::new(Vec::new()) };
}

/// Runs `f`, which prints the template expansion specifiers `generated`
/// without members (`None`). A symbol of the reference holds the node of its
/// definition as it is before `ResolveTemplates` generates the members of the
/// specifiers in it.
pub fn without_generated_expansions<R>(
    generated: impl IntoIterator<Item = fpp_core::Node>,
    f: impl FnOnce() -> R,
) -> R {
    let previous = GENERATED_EXPANSIONS.with(|g| g.replace(generated.into_iter().collect()));
    let result = f();
    GENERATED_EXPANSIONS.with(|g| g.replace(previous));
    result
}

/// A part of the syntax tree that is a value in the Scala syntax tree
pub trait ScalaString {
    /// The `toString` of the Scala value
    fn scala_string(&self) -> String;
}

/// The text of the `AstNode` that holds `data`
pub fn node<T: ScalaString + AstNode>(data: &T) -> String {
    node_string(data.id(), data.scala_string())
}

/// `AstNode(data, id)`
fn node_string(node: fpp_core::Node, data: String) -> String {
    format!("AstNode({data},{})", reference_id(node))
}

/// The text of `Annotated[AstNode[T]]`
pub fn annotated_node<T: ScalaString + AstNode>(data: &T) -> String {
    annotated(data.id(), node(data))
}

/// The text of an `Annotated` value with the text `value` and the
/// annotations of `node`: the tuple `(pre, value, post)`
fn annotated(node: fpp_core::Node, value: String) -> String {
    tuple(&[
        list_of(node.pre_annotation()),
        value,
        list_of(node.post_annotation()),
    ])
}

/// The text of a member of a definition: the case class `member` that holds
/// the annotated case class `kind` that holds the node of `data`
fn member<T: ScalaString + AstNode>(member: &str, kind: &str, data: &T) -> String {
    let kind = product(kind, &[node(data)]);
    product(member, &[annotated(data.id(), kind)])
}

/// A case class: its name and its fields
fn product(name: &str, fields: &[String]) -> String {
    format!("{name}({})", fields.join(","))
}

/// A tuple
fn tuple(fields: &[String]) -> String {
    format!("({})", fields.join(","))
}

fn string(value: &str) -> String {
    value.to_string()
}

fn boolean(value: bool) -> String {
    value.to_string()
}

/// A `List`
fn list_of(elements: Vec<String>) -> String {
    format!("List({})", elements.join(", "))
}

fn list<T>(elements: &[T], text: impl Fn(&T) -> String) -> String {
    list_of(elements.iter().map(text).collect())
}

/// An `Option`
fn option<T>(value: &Option<T>, text: impl Fn(&T) -> String) -> String {
    match value {
        Some(value) => format!("Some({})", text(value)),
        None => "None".to_string(),
    }
}

/// Implement [`ScalaString`] for the members of a definition: an enumeration
/// whose variants are the case classes of the same names in the Scala object
/// named after the type
macro_rules! members {
    ($($type:ident { $($variant:ident),* })*) => {$(
        impl ScalaString for $type {
            fn scala_string(&self) -> String {
                match self {
                    $($type::$variant(data) => {
                        member(stringify!($type), stringify!($variant), data)
                    })*
                }
            }
        }
    )*};
}

/// Implement [`ScalaString`] for a structure that is the case class `$class`
/// with the given field texts
macro_rules! case_class {
    ($type:ident as $class:literal, |$data:ident| [$($field:expr),* $(,)?]) => {
        impl ScalaString for $type {
            fn scala_string(&self) -> String {
                let $data = self;
                product($class, &[$($field),*])
            }
        }
    };
}

/// Implement [`ScalaString`] for an enumeration whose variants are case
/// objects, with the `toString` of each
macro_rules! case_objects {
    ($($type:ident { $($variant:ident => $text:literal),* $(,)? })*) => {$(
        impl ScalaString for $type {
            fn scala_string(&self) -> String {
                match self {
                    $($type::$variant => $text.to_string(),)*
                }
            }
        }
    )*};
}

case_objects! {
    Binop { Add => "+", Div => "/", Mul => "*", Sub => "-", LShift => "<<", RShift => ">>" }
    Unop { Minus => "-" }
    ComponentKind { Active => "active", Passive => "passive", Queued => "queued" }
    FormalParamKind { Ref => "Ref", Value => "Value" }
    QueueFull { Assert => "assert", Block => "block", Drop => "drop", Hook => "hook" }
    // `SpecCommand.Kind` and `SpecPortInstance.SpecialInputKind`
    InputPortKind { Async => "async", Guarded => "guarded", Sync => "sync" }
    EventSeverity {
        ActivityHigh => "activity high", ActivityLow => "activity low", Command => "command",
        Diagnostic => "diagnostic", Fatal => "fatal", WarningHigh => "warning high",
        WarningLow => "warning low",
    }
    SpecLocKind {
        Component => "component", Instance => "instance", Constant => "constant", Port => "port",
        StateMachine => "state machine", System => "system", Type => "type",
        Interface => "interface", Template => "template",
    }
    SpecialPortInstanceKind {
        CommandRecv => "command recv", CommandReg => "command reg", CommandResp => "command resp",
        Event => "event", ParamGet => "param get", ParamSet => "param set",
        ProductGet => "product get", ProductRecv => "product recv",
        ProductRequest => "product request", ProductSend => "product send",
        Telemetry => "telemetry", TextEvent => "text event", TimeGet => "time get",
    }
    TlmChannelUpdate { Always => "always", OnChange => "on change" }
    TlmChannelLimitKind { Red => "red", Orange => "orange", Yellow => "yellow" }
    ConnectionPatternKind {
        Command => "command", Event => "event", Health => "health", Param => "param",
        Telemetry => "telemetry", TextEvent => "text event", Time => "time",
    }
    FloatKind { F32 => "F32", F64 => "F64" }
    IntegerKind {
        I8 => "I8", I16 => "I16", I32 => "I32", I64 => "I64", U8 => "U8", U16 => "U16",
        U32 => "U32", U64 => "U64",
    }
}

/// `SpecPortInstance.GeneralKind`
impl ScalaString for GeneralPortInstanceKind {
    fn scala_string(&self) -> String {
        string(match self {
            GeneralPortInstanceKind::Input(InputPortKind::Async) => "async input",
            GeneralPortInstanceKind::Input(InputPortKind::Guarded) => "guarded input",
            GeneralPortInstanceKind::Input(InputPortKind::Sync) => "sync input",
            GeneralPortInstanceKind::Output => "output",
        })
    }
}

/// `Ident`, a string
impl ScalaString for Ident {
    fn scala_string(&self) -> String {
        string(&self.data)
    }
}

/// The name of a definition: an `Ident` that is no node
impl ScalaString for Name {
    fn scala_string(&self) -> String {
        string(&self.data)
    }
}

/// A string
impl ScalaString for LitString {
    fn scala_string(&self) -> String {
        string(&self.data)
    }
}

members! {
    ModuleMember {
        DefAbsType, DefAliasType, DefArray, DefVector, DefComponent, DefComponentInstance, DefConstant,
        DefEnum, DefInterface, DefModule, DefModuleTemplate, DefPort, DefStateMachine, DefStruct,
        DefSystem, DefTopology, SpecInclude, SpecLoc, SpecTemplateExpand
    }
    StateMachineMember {
        DefAbsType, DefAction, DefAliasType, DefArray, DefVector, DefChoice, DefConstant, DefEnum, DefGuard,
        DefSignal, DefState, DefStruct, SpecInclude, SpecInitialTransition
    }
    StateMember {
        DefChoice, DefState, SpecInclude, SpecInitialTransition, SpecStateEntry, SpecStateExit,
        SpecStateTransition
    }
    TlmPacketSetMember { SpecInclude, SpecTlmPacket }
}

impl ScalaString for ComponentMember {
    fn scala_string(&self) -> String {
        let m = "ComponentMember";
        match self {
            ComponentMember::DefAbsType(d) => member(m, "DefAbsType", d),
            ComponentMember::DefAliasType(d) => member(m, "DefAliasType", d),
            ComponentMember::DefArray(d) => member(m, "DefArray", d),
            ComponentMember::DefVector(d) => member(m, "DefVector", d),
            ComponentMember::DefConstant(d) => member(m, "DefConstant", d),
            ComponentMember::DefEnum(d) => member(m, "DefEnum", d),
            ComponentMember::DefStateMachine(d) => member(m, "DefStateMachine", d),
            ComponentMember::DefStruct(d) => member(m, "DefStruct", d),
            ComponentMember::SpecCommand(d) => member(m, "SpecCommand", d),
            ComponentMember::SpecContainer(d) => member(m, "SpecContainer", d),
            ComponentMember::SpecEvent(d) => member(m, "SpecEvent", d),
            ComponentMember::SpecInclude(d) => member(m, "SpecInclude", d),
            ComponentMember::SpecInternalPort(d) => member(m, "SpecInternalPort", d),
            ComponentMember::SpecParam(d) => member(m, "SpecParam", d),
            ComponentMember::SpecPortInstance(d) => member(m, "SpecPortInstance", d),
            ComponentMember::SpecPortMatching(d) => member(m, "SpecPortMatching", d),
            ComponentMember::SpecRecord(d) => member(m, "SpecRecord", d),
            ComponentMember::SpecStateMachineInstance(d) => {
                member(m, "SpecStateMachineInstance", d)
            }
            ComponentMember::SpecTlmChannel(d) => member(m, "SpecTlmChannel", d),
            ComponentMember::SpecInterfaceImport(d) => member(m, "SpecImportInterface", d),
        }
    }
}

impl ScalaString for InterfaceMember {
    fn scala_string(&self) -> String {
        let m = "InterfaceMember";
        match self {
            InterfaceMember::SpecPortInstance(d) => member(m, "SpecPortInstance", d),
            InterfaceMember::SpecInterfaceImport(d) => member(m, "SpecImportInterface", d),
        }
    }
}

/// `TopologyMember`: both kinds of connection graph are one case class
impl ScalaString for TopologyMember {
    fn scala_string(&self) -> String {
        let m = "TopologyMember";
        match self {
            TopologyMember::SpecInstance(d) => member(m, "SpecInstance", d),
            TopologyMember::SpecDirectConnectionGraph(d) => member(m, "SpecConnectionGraph", d),
            TopologyMember::SpecPatternConnectionGraph(d) => member(m, "SpecConnectionGraph", d),
            TopologyMember::SpecInclude(d) => member(m, "SpecInclude", d),
            TopologyMember::SpecTopPort(d) => member(m, "SpecTopPort", d),
            TopologyMember::SpecTlmPacketSet(d) => member(m, "SpecTlmPacketSet", d),
        }
    }
}

/// `TlmPacketMember`: a case class that holds the node, without annotations
impl ScalaString for TlmPacketMember {
    fn scala_string(&self) -> String {
        match self {
            TlmPacketMember::SpecInclude(d) => product("SpecInclude", &[node(d)]),
            TlmPacketMember::TlmChannelIdentifier(d) => product("TlmChannelIdentifier", &[node(d)]),
        }
    }
}

impl ScalaString for TransUnit {
    fn scala_string(&self) -> String {
        product("TransUnit", &[list(&self.0, ScalaString::scala_string)])
    }
}

impl ScalaString for TypeName {
    fn scala_string(&self) -> String {
        match &self.kind {
            TypeNameKind::Bool => string("TypeNameBool"),
            TypeNameKind::Floating(name) => product("TypeNameFloat", &[name.scala_string()]),
            TypeNameKind::Integer(name) => product("TypeNameInt", &[name.scala_string()]),
            TypeNameKind::QualIdent(name) => product("TypeNameQualIdent", &[node(name)]),
            TypeNameKind::Range {
                type_name,
                lower_kind,
                lower,
                upper,
                upper_kind,
            } => product(
                "TypeNameRange",
                &[
                    node(&**type_name),
                    range_bound(*lower_kind, lower),
                    range_bound(*upper_kind, upper),
                ],
            ),
            TypeNameKind::String(size) => product("TypeNameString", &[option(size, node)]),
        }
    }
}

/// `TypeNameRange.Bound`
fn range_bound(kind: RangeBoundKind, value: &Option<Expr>) -> String {
    let kind = match kind {
        RangeBoundKind::Inclusive => "INCLUSIVE",
        RangeBoundKind::Exclusive => "EXCLUSIVE",
    };
    tuple(&[string(kind), option(value, node)])
}

impl ScalaString for QualIdent {
    fn scala_string(&self) -> String {
        match self {
            QualIdent::Unqualified(q) => product(
                "Unqualified",
                &[q.name.scala_string(), boolean(q.is_absolute)],
            ),
            QualIdent::Qualified(q) => product("Qualified", &[node(&*q.qualifier), node(&q.name)]),
        }
    }
}

impl ScalaString for Expr {
    fn scala_string(&self) -> String {
        match &self.kind {
            ExprKind::Array(elts) => product("ExprArray", &[list(elts, node)]),
            ExprKind::Vector(elts) => product("ExprVector", &[list(elts, node)]),
            ExprKind::ArraySubscript { e1, e2 } => {
                product("ExprArraySubscript", &[node(&**e1), node(&**e2)])
            }
            ExprKind::Binop { left, op, right } => product(
                "ExprBinop",
                &[node(&**left), op.scala_string(), node(&**right)],
            ),
            ExprKind::Dot { e, id } => product("ExprDot", &[node(&**e), node(id)]),
            ExprKind::Ident { value, is_absolute } => {
                product("ExprIdent", &[string(value), boolean(*is_absolute)])
            }
            ExprKind::LiteralBool(value) => {
                let value = string(if *value { "true" } else { "false" });
                product("ExprLiteralBool", &[value])
            }
            ExprKind::LiteralInt(value) => product("ExprLiteralInt", &[string(value)]),
            ExprKind::LiteralFloat(value) => product("ExprLiteralFloat", &[string(value)]),
            ExprKind::LiteralString(value) => product("ExprLiteralString", &[string(value)]),
            ExprKind::Paren(e) => product("ExprParen", &[node(&**e)]),
            ExprKind::SizeOf(type_name) => product("ExprSizeOf", &[node(&**type_name)]),
            ExprKind::Struct(members) => product("ExprStruct", &[list(members, node)]),
            ExprKind::Unop { op, e } => product("ExprUnop", &[op.scala_string(), node(&**e)]),
        }
    }
}

case_class!(StructExprMember as "StructMember", |d| [d.name.scala_string(), node(&d.value)]);
case_class!(FormalParam as "FormalParam", |d| [
    d.kind.scala_string(),
    d.name.scala_string(),
    node(&d.type_name),
]);
case_class!(DefAbsType as "DefAbsType", |d| [d.name.scala_string()]);
case_class!(DefAliasType as "DefAliasType", |d| [
    d.name.scala_string(),
    node(&d.type_name),
    boolean(d.is_dictionary_def),
]);
case_class!(DefArray as "DefArray", |d| [
    d.name.scala_string(),
    node(&d.size),
    node(&d.elt_type),
    option(&d.default, node),
    option(&d.format, node),
    boolean(d.is_dictionary_def),
]);

case_class!(DefVector as "DefVector", |d| [
    d.name.scala_string(),
    node(&d.size),
    option(&d.length_rep_type, node),
    node(&d.elt_type),
    option(&d.default, node),
    option(&d.format, node),
    boolean(d.is_dictionary_def),
]);
case_class!(DefComponent as "DefComponent", |d| [
    d.kind.scala_string(),
    d.name.scala_string(),
    list(&d.members, ScalaString::scala_string),
]);
case_class!(DefComponentInstance as "DefComponentInstance", |d| [
    d.name.scala_string(),
    node(&d.component),
    node(&d.base_id),
    option(&d.impl_type, node),
    option(&d.file, node),
    option(&d.queue_size, node),
    option(&d.stack_size, node),
    option(&d.priority, node),
    option(&d.cpu, node),
    list(&d.init_specs, annotated_node),
]);
case_class!(SpecInit as "SpecInit", |d| [node(&d.phase), d.code.scala_string()]);
case_class!(DefConstant as "DefConstant", |d| [
    d.name.scala_string(),
    node(&d.value),
    boolean(d.is_dictionary_def),
]);
case_class!(DefEnum as "DefEnum", |d| [
    d.name.scala_string(),
    option(&d.type_name, node),
    list(&d.constants, annotated_node),
    option(&d.default, node),
    boolean(d.is_dictionary_def),
]);
case_class!(DefEnumConstant as "DefEnumConstant", |d| [d.name.scala_string(), option(&d.value, node)]);
case_class!(DefModule as "DefModule", |d| [
    d.name.scala_string(),
    list(&d.members, ScalaString::scala_string),
]);
case_class!(DefInterface as "DefInterface", |d| [
    d.name.scala_string(),
    list(&d.members, ScalaString::scala_string),
]);
case_class!(DefStruct as "DefStruct", |d| [
    d.name.scala_string(),
    list(&d.members, annotated_node),
    option(&d.default, node),
    boolean(d.is_dictionary_def),
]);
case_class!(StructTypeMember as "StructTypeMember", |d| [
    d.name.scala_string(),
    option(&d.size, node),
    node(&d.type_name),
    option(&d.format, node),
]);
case_class!(DefPort as "DefPort", |d| [
    d.name.scala_string(),
    list(&d.params, annotated_node),
    option(&d.return_type, node),
]);
case_class!(SpecInclude as "SpecInclude", |d| [node(&d.file)]);
case_class!(SpecInterfaceImport as "SpecImport", |d| [node(&d.interface)]);
case_class!(SpecLoc as "SpecLoc", |d| [
    d.kind.scala_string(),
    node(&d.symbol),
    node(&d.file),
    boolean(d.is_dictionary_def),
]);

impl ScalaString for SpecPortInstance {
    fn scala_string(&self) -> String {
        match self {
            SpecPortInstance::General(d) => d.scala_string(),
            SpecPortInstance::Special(d) => d.scala_string(),
        }
    }
}

case_class!(SpecGeneralPortInstance as "General", |d| [
    d.kind.scala_string(),
    d.name.scala_string(),
    option(&d.size, node),
    option(&d.port, node),
    option(&d.priority, node),
    option(&d.queue_full, queue_full_node),
]);
case_class!(SpecSpecialPortInstance as "Special", |d| [
    option(&d.input_kind, ScalaString::scala_string),
    d.kind.scala_string(),
    d.name.scala_string(),
    option(&d.priority, node),
    option(&d.queue_full, queue_full_node),
]);

/// `AstNode[QueueFull]`
fn queue_full_node(queue_full: &QueueFullSpecifier) -> String {
    node_string(queue_full.id(), queue_full.kind.scala_string())
}

// Components

case_class!(SpecCommand as "SpecCommand", |d| [
    d.kind.scala_string(),
    d.name.scala_string(),
    list(&d.params, annotated_node),
    option(&d.opcode, node),
    option(&d.priority, node),
    option(&d.queue_full, queue_full_node),
]);
case_class!(SpecContainer as "SpecContainer", |d| [
    d.name.scala_string(),
    option(&d.id, node),
    option(&d.default_priority, node),
]);
case_class!(EventThrottle as "EventThrottle", |d| [node(&d.count), option(&d.every, node)]);
case_class!(SpecEvent as "SpecEvent", |d| [
    d.name.scala_string(),
    list(&d.params, annotated_node),
    d.severity.scala_string(),
    option(&d.id, node),
    node(&d.format),
    option(&d.throttle, node),
]);
case_class!(SpecInternalPort as "SpecInternalPort", |d| [
    d.name.scala_string(),
    list(&d.params, annotated_node),
    option(&d.priority, node),
    option(&d.queue_full, ScalaString::scala_string),
]);
case_class!(SpecParam as "SpecParam", |d| [
    d.name.scala_string(),
    node(&d.type_name),
    option(&d.default, node),
    option(&d.id, node),
    option(&d.set_opcode, node),
    option(&d.save_opcode, node),
    boolean(d.is_external),
]);
case_class!(SpecPortMatching as "SpecPortMatching", |d| [node(&d.port1), node(&d.port2)]);
case_class!(SpecRecord as "SpecRecord", |d| [
    d.name.scala_string(),
    node(&d.record_type),
    boolean(d.is_array),
    option(&d.id, node),
]);
case_class!(SpecStateMachineInstance as "SpecStateMachineInstance", |d| [
    d.name.scala_string(),
    node(&d.state_machine),
    option(&d.priority, node),
    option(&d.queue_full, ScalaString::scala_string),
]);
case_class!(SpecTlmChannel as "SpecTlmChannel", |d| [
    d.name.scala_string(),
    node(&d.type_name),
    option(&d.id, node),
    option(&d.update, ScalaString::scala_string),
    option(&d.format, node),
    list(&d.low, limit),
    list(&d.high, limit),
]);

/// `SpecTlmChannel.Limit`: the tuple of the node of the kind and the node of
/// the value
fn limit(limit: &TlmChannelLimit) -> String {
    tuple(&[
        node_string(limit.id(), limit.kind.scala_string()),
        node(&limit.value),
    ])
}

// State machines

case_class!(DefStateMachine as "DefStateMachine", |d| [
    d.name.scala_string(),
    option(&d.members, |members| list(members, ScalaString::scala_string)),
]);
case_class!(DefAction as "DefAction", |d| [d.name.scala_string(), option(&d.type_name, node)]);
case_class!(DefGuard as "DefGuard", |d| [d.name.scala_string(), option(&d.type_name, node)]);
case_class!(DefSignal as "DefSignal", |d| [d.name.scala_string(), option(&d.type_name, node)]);
case_class!(DefChoice as "DefChoice", |d| [
    d.name.scala_string(),
    node(&d.guard),
    node(&d.if_transition),
    node(&d.else_transition),
]);
case_class!(DefState as "DefState", |d| [
    d.name.scala_string(),
    list(&d.members, ScalaString::scala_string),
]);
case_class!(TransitionExpr as "TransitionExpr", |d| [
    d.actions.as_ref().map_or_else(|| list_of(Vec::new()), actions),
    node(&d.target),
]);
case_class!(SpecInitialTransition as "SpecInitialTransition", |d| [node(&d.transition)]);
case_class!(SpecStateEntry as "SpecStateEntry", |d| [actions(&d.actions)]);
case_class!(SpecStateExit as "SpecStateExit", |d| [actions(&d.actions)]);
case_class!(SpecStateTransition as "SpecStateTransition", |d| [
    node(&d.signal),
    option(&d.guard, node),
    d.transition_or_do.scala_string(),
]);

/// The list of the nodes of the actions of a `do` expression
fn actions(do_expr: &DoExpr) -> String {
    list(&do_expr.actions, node)
}

impl ScalaString for TransitionOrDo {
    fn scala_string(&self) -> String {
        match self {
            TransitionOrDo::Transition(transition) => product("Transition", &[node(transition)]),
            TransitionOrDo::Do(do_expr) => product("Do", &[actions(do_expr)]),
        }
    }
}

// Templates

impl ScalaString for TemplateParam {
    fn scala_string(&self) -> String {
        match self {
            TemplateParam::Constant(p) => p.scala_string(),
            TemplateParam::Type(p) => p.scala_string(),
            TemplateParam::Interface(p) => p.scala_string(),
        }
    }
}

case_class!(TemplateParamConstant as "Constant", |d| [d.name.scala_string(), node(&d.type_name)]);
case_class!(TemplateParamType as "Type", |d| [d.name.scala_string()]);
case_class!(TemplateParamInterface as "Interface", |d| [d.name.scala_string(), node(&d.interface)]);

impl ScalaString for TemplateArg {
    fn scala_string(&self) -> String {
        match &self.kind {
            TemplateArgKind::Constant(expr) => product("Constant", &[node(expr)]),
            TemplateArgKind::Type(type_name) => product("Type", &[node(type_name)]),
            TemplateArgKind::Interface(instance) => product("Interface", &[node(instance)]),
        }
    }
}

case_class!(DefModuleTemplate as "DefModuleTemplate", |d| [
    d.name.scala_string(),
    list(&d.params, annotated_node),
    list(&d.members, ScalaString::scala_string),
]);
case_class!(SpecTemplateExpand as "SpecTemplateExpand", |d| [
    node(&d.template),
    list(&d.args, node),
    if GENERATED_EXPANSIONS.with(|g| g.borrow().contains(&d.node_id)) {
        "None".to_string()
    } else {
        option(&d.members, |members| list(members, ScalaString::scala_string))
    },
]);

// Topologies

case_class!(DefTopology as "DefTopology", |d| [
    boolean(d.is_deployment),
    d.name.scala_string(),
    list(&d.members, ScalaString::scala_string),
    list(&d.implements, node),
]);
case_class!(DefSystem as "DefSystem", |d| [d.name.scala_string(), node(&d.topology)]);
case_class!(SpecInstance as "SpecInstance", |d| [node(&d.instance)]);
case_class!(PortInstanceIdentifier as "PortInstanceIdentifier", |d| [
    node(&d.interface_instance),
    node(&d.port_name),
]);
case_class!(Connection as "Connection", |d| [
    boolean(d.is_unmatched),
    node(&d.from_port),
    option(&d.from_index, node),
    node(&d.to_port),
    option(&d.to_index, node),
]);
case_class!(SpecDirectConnectionGraph as "Direct", |d| [
    d.name.scala_string(),
    list(&d.connections, |c| annotated(c.id(), c.scala_string())),
]);
case_class!(SpecPatternConnectionGraph as "Pattern", |d| [
    d.kind.scala_string(),
    node(&d.source),
    list(&d.targets, node),
]);
case_class!(TlmChannelIdentifier as "TlmChannelIdentifier", |d| [
    node(&d.component_instance),
    node(&d.channel_name),
]);
case_class!(SpecTopPort as "SpecTopPort", |d| [d.name.scala_string(), node(&d.underlying_port)]);
case_class!(SpecTlmPacketSet as "SpecTlmPacketSet", |d| [
    d.name.scala_string(),
    list(&d.members, ScalaString::scala_string),
    list(&d.omitted, node),
]);
case_class!(SpecTlmPacket as "SpecTlmPacket", |d| [
    d.name.scala_string(),
    option(&d.id, node),
    node(&d.group),
    list(&d.members, ScalaString::scala_string),
]);
