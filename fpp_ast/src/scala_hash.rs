//! The hash codes that the Scala implementation gives the syntax tree.
//!
//! The reference keeps symbols and other semantic objects, which hold nodes
//! of the syntax tree, in hashed sets and maps, and its output follows their
//! iteration order. The hash of a node is the structural hash of a Scala case
//! class: it covers the whole subtree, and the identifier of every node in
//! it. This module ports `Ast.scala` for that purpose: each implementation
//! of [`ScalaHash`] names the case class it mirrors and lists its fields in
//! the order of the Scala definition.

use fpp_core::Annotated;
use fpp_scala::hash::{
    boolean_hash, case_object_hash, list_hash, option_hash, product_hash, string_hash, tuple_hash,
};

use crate::*;

/// A part of the syntax tree that is a value in the Scala syntax tree
pub trait ScalaHash {
    /// The `hashCode` of the Scala value
    fn scala_hash(&self) -> i32;
}

/// The identifier of `node` in the reference (`AstNode.id`), which every
/// hash of a node covers. Each node that the reference creates has one; a
/// node without one is an internal error, which the tools report as such.
pub fn reference_id(node: fpp_core::Node) -> i32 {
    let id = node
        .reference_id()
        .expect("a node that the reference hashes has an identifier");
    id as i32
}

/// The hash of the `AstNode` that holds `data`
pub fn node<T: ScalaHash + AstNode>(data: &T) -> i32 {
    // A syntax tree is as deep as the model nests it
    node_hash(data.id(), fpp_core::stack::grow(|| data.scala_hash()))
}

/// The hash of the `AstNode` with the identity `node` whose data hashes to
/// `data`: `AstNode(data, id)`
fn node_hash(node: fpp_core::Node, data: i32) -> i32 {
    let id = reference_id(node);
    let hash = product_hash("AstNode", &[data, id]);
    TRACE.with_borrow_mut(|trace| {
        if let Some(trace) = trace {
            trace.push(NodeHash { id, hash, data });
        }
    });
    hash
}

/// The hashes of a node of the reference
pub struct NodeHash {
    /// The identifier of the node
    pub id: i32,
    /// The hash of the node
    pub hash: i32,
    /// The hash of the data of the node
    pub data: i32,
}

thread_local! {
    /// The hashes of the nodes hashed since [`trace`] started, if it runs
    static TRACE: std::cell::RefCell<Option<Vec<NodeHash>>> = const { std::cell::RefCell::new(None) };
}

/// The hashes of every node in `tree`, to check this port against the
/// reference (`scripts/scala-oracle/AstHashes.java`)
pub fn trace<T: ScalaHash>(tree: &T) -> Vec<NodeHash> {
    TRACE.set(Some(Vec::new()));
    tree.scala_hash();
    TRACE.take().unwrap_or_default()
}

/// The hash of `Annotated[AstNode[T]]`
pub fn annotated_node<T: ScalaHash + AstNode>(data: &T) -> i32 {
    annotated(data.id(), node(data))
}

/// The hash of an `Annotated` value that hashes to `value` and has the
/// annotations of `node`: the tuple `(pre, value, post)`
fn annotated(node: fpp_core::Node, value: i32) -> i32 {
    let annotation = |lines: Vec<String>| lines.iter().map(|l| string_hash(l)).collect::<Vec<_>>();
    tuple_hash(&[
        list_hash(&annotation(node.pre_annotation())),
        value,
        list_hash(&annotation(node.post_annotation())),
    ])
}

/// The hash of a member of a definition: the case class `member` that holds
/// the annotated case class `kind` that holds the node of `data`
fn member<T: ScalaHash + AstNode>(member: &str, kind: &str, data: &T) -> i32 {
    let kind = product_hash(kind, &[node(data)]);
    product_hash(member, &[annotated(data.id(), kind)])
}

fn list<T>(elements: &[T], hash: impl Fn(&T) -> i32) -> i32 {
    list_hash(&elements.iter().map(hash).collect::<Vec<_>>())
}

fn option<T>(value: &Option<T>, hash: impl Fn(&T) -> i32) -> i32 {
    option_hash(value.as_ref().map(hash))
}

/// Implement [`ScalaHash`] for an enumeration whose variants are the case
/// objects of the same names
macro_rules! case_objects {
    ($($type:ident { $($variant:ident),* })*) => {$(
        impl ScalaHash for $type {
            fn scala_hash(&self) -> i32 {
                match self {
                    $($type::$variant => case_object_hash(stringify!($variant)),)*
                }
            }
        }
    )*};
}

/// Implement [`ScalaHash`] for the members of a definition: an enumeration
/// whose variants are the case classes of the same names in the Scala object
/// named after the type
macro_rules! members {
    ($($type:ident { $($variant:ident),* })*) => {$(
        impl ScalaHash for $type {
            fn scala_hash(&self) -> i32 {
                match self {
                    $($type::$variant(data) => {
                        member(stringify!($type), stringify!($variant), data)
                    })*
                }
            }
        }
    )*};
}

/// Implement [`ScalaHash`] for a structure that is the case class `$class`
/// with the given field hashes
macro_rules! case_class {
    ($type:ident as $class:literal, |$data:ident| [$($field:expr),* $(,)?]) => {
        impl ScalaHash for $type {
            fn scala_hash(&self) -> i32 {
                let $data = self;
                product_hash($class, &[$($field),*])
            }
        }
    };
}

case_objects! {
    Binop { Add, Div, Mul, Sub, LShift, RShift }
    Unop { Minus }
    ComponentKind { Active, Passive, Queued }
    FormalParamKind { Ref, Value }
    QueueFull { Assert, Block, Drop, Hook }
    // `SpecCommand.Kind` and `SpecPortInstance.SpecialInputKind`
    InputPortKind { Async, Guarded, Sync }
    EventSeverity { ActivityHigh, ActivityLow, Command, Diagnostic, Fatal, WarningHigh, WarningLow }
    SpecLocKind { Component, Instance, Constant, Port, StateMachine, System, Type, Interface, Template }
    SpecialPortInstanceKind {
        CommandRecv, CommandReg, CommandResp, Event, ParamGet, ParamSet, ProductGet, ProductRecv,
        ProductRequest, ProductSend, Telemetry, TextEvent, TimeGet
    }
    TlmChannelUpdate { Always, OnChange }
    TlmChannelLimitKind { Red, Orange, Yellow }
    ConnectionPatternKind { Command, Event, Health, Param, Telemetry, TextEvent, Time }
    FloatKind { F32, F64 }
    IntegerKind { I8, I16, I32, I64, U8, U16, U32, U64 }
}

/// `SpecPortInstance.GeneralKind`
impl ScalaHash for GeneralPortInstanceKind {
    fn scala_hash(&self) -> i32 {
        case_object_hash(match self {
            GeneralPortInstanceKind::Input(InputPortKind::Async) => "AsyncInput",
            GeneralPortInstanceKind::Input(InputPortKind::Guarded) => "GuardedInput",
            GeneralPortInstanceKind::Input(InputPortKind::Sync) => "SyncInput",
            GeneralPortInstanceKind::Output => "Output",
        })
    }
}

/// `Ident`, a string
impl ScalaHash for Ident {
    fn scala_hash(&self) -> i32 {
        string_hash(&self.data)
    }
}

/// The name of a definition: an `Ident` that is no node
impl ScalaHash for Name {
    fn scala_hash(&self) -> i32 {
        string_hash(&self.data)
    }
}

/// A string
impl ScalaHash for LitString {
    fn scala_hash(&self) -> i32 {
        string_hash(&self.data)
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

impl ScalaHash for ComponentMember {
    fn scala_hash(&self) -> i32 {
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

impl ScalaHash for InterfaceMember {
    fn scala_hash(&self) -> i32 {
        let m = "InterfaceMember";
        match self {
            InterfaceMember::SpecPortInstance(d) => member(m, "SpecPortInstance", d),
            InterfaceMember::SpecInterfaceImport(d) => member(m, "SpecImportInterface", d),
        }
    }
}

/// `TopologyMember`: both kinds of connection graph are one case class
impl ScalaHash for TopologyMember {
    fn scala_hash(&self) -> i32 {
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
impl ScalaHash for TlmPacketMember {
    fn scala_hash(&self) -> i32 {
        match self {
            TlmPacketMember::SpecInclude(d) => product_hash("SpecInclude", &[node(d)]),
            TlmPacketMember::TlmChannelIdentifier(d) => {
                product_hash("TlmChannelIdentifier", &[node(d)])
            }
        }
    }
}

impl ScalaHash for TransUnit {
    fn scala_hash(&self) -> i32 {
        product_hash("TransUnit", &[list(&self.0, ScalaHash::scala_hash)])
    }
}

impl ScalaHash for TypeName {
    fn scala_hash(&self) -> i32 {
        match &self.kind {
            TypeNameKind::Bool => case_object_hash("TypeNameBool"),
            TypeNameKind::Floating(name) => product_hash("TypeNameFloat", &[name.scala_hash()]),
            TypeNameKind::Integer(name) => product_hash("TypeNameInt", &[name.scala_hash()]),
            TypeNameKind::QualIdent(name) => product_hash("TypeNameQualIdent", &[node(name)]),
            TypeNameKind::Range {
                type_name,
                lower_kind,
                lower,
                upper,
                upper_kind,
            } => product_hash(
                "TypeNameRange",
                &[
                    node(&**type_name),
                    range_bound(*lower_kind, lower),
                    range_bound(*upper_kind, upper),
                ],
            ),
            TypeNameKind::String(size) => product_hash("TypeNameString", &[option(size, node)]),
        }
    }
}

/// `TypeNameRange.Bound`: the pair of its kind and its expression
fn range_bound(kind: RangeBoundKind, value: &Option<Expr>) -> i32 {
    tuple_hash(&[kind.scala_hash(), option(value, node)])
}

/// `TypeNameRange.BoundKind`, a Scala `enum`: a value has the hash of its
/// name
impl ScalaHash for RangeBoundKind {
    fn scala_hash(&self) -> i32 {
        string_hash(match self {
            RangeBoundKind::Inclusive => "INCLUSIVE",
            RangeBoundKind::Exclusive => "EXCLUSIVE",
        })
    }
}

impl ScalaHash for QualIdent {
    fn scala_hash(&self) -> i32 {
        match self {
            QualIdent::Unqualified(q) => product_hash(
                "Unqualified",
                &[q.name.scala_hash(), boolean_hash(q.is_absolute)],
            ),
            QualIdent::Qualified(q) => {
                product_hash("Qualified", &[node(&*q.qualifier), node(&q.name)])
            }
        }
    }
}

impl ScalaHash for Expr {
    fn scala_hash(&self) -> i32 {
        match &self.kind {
            ExprKind::Array(elts) => product_hash("ExprArray", &[list(elts, node)]),
            ExprKind::Vector(elts) => product_hash("ExprVector", &[list(elts, node)]),
            ExprKind::ArraySubscript { e1, e2 } => {
                product_hash("ExprArraySubscript", &[node(&**e1), node(&**e2)])
            }
            ExprKind::Binop { left, op, right } => product_hash(
                "ExprBinop",
                &[node(&**left), op.scala_hash(), node(&**right)],
            ),
            ExprKind::Dot { e, id } => product_hash("ExprDot", &[node(&**e), node(id)]),
            ExprKind::Ident { value, is_absolute } => product_hash(
                "ExprIdent",
                &[string_hash(value), boolean_hash(*is_absolute)],
            ),
            ExprKind::LiteralBool(value) => {
                let value = case_object_hash(if *value { "True" } else { "False" });
                product_hash("ExprLiteralBool", &[value])
            }
            ExprKind::LiteralInt(value) => product_hash("ExprLiteralInt", &[string_hash(value)]),
            ExprKind::LiteralFloat(value) => {
                product_hash("ExprLiteralFloat", &[string_hash(value)])
            }
            ExprKind::LiteralString(value) => {
                product_hash("ExprLiteralString", &[string_hash(value)])
            }
            ExprKind::Paren(e) => product_hash("ExprParen", &[node(&**e)]),
            ExprKind::SizeOf(type_name) => product_hash("ExprSizeOf", &[node(&**type_name)]),
            ExprKind::Struct(members) => product_hash("ExprStruct", &[list(members, node)]),
            ExprKind::Unop { op, e } => product_hash("ExprUnop", &[op.scala_hash(), node(&**e)]),
        }
    }
}

case_class!(StructExprMember as "StructMember", |d| [d.name.scala_hash(), node(&d.value)]);
case_class!(FormalParam as "FormalParam", |d| [
    d.kind.scala_hash(),
    d.name.scala_hash(),
    node(&d.type_name),
]);
case_class!(DefAbsType as "DefAbsType", |d| [d.name.scala_hash()]);
case_class!(DefAliasType as "DefAliasType", |d| [
    d.name.scala_hash(),
    node(&d.type_name),
    boolean_hash(d.is_dictionary_def),
]);
case_class!(DefArray as "DefArray", |d| [
    d.name.scala_hash(),
    node(&d.size),
    node(&d.elt_type),
    option(&d.default, node),
    option(&d.format, node),
    boolean_hash(d.is_dictionary_def),
]);

case_class!(DefVector as "DefVector", |d| [
    d.name.scala_hash(),
    node(&d.size),
    option(&d.length_rep_type, node),
    node(&d.elt_type),
    option(&d.default, node),
    option(&d.format, node),
    boolean_hash(d.is_dictionary_def),
]);
case_class!(DefComponent as "DefComponent", |d| [
    d.kind.scala_hash(),
    d.name.scala_hash(),
    list(&d.members, ScalaHash::scala_hash),
]);
case_class!(DefComponentInstance as "DefComponentInstance", |d| [
    d.name.scala_hash(),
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
case_class!(SpecInit as "SpecInit", |d| [node(&d.phase), d.code.scala_hash()]);
case_class!(DefConstant as "DefConstant", |d| [
    d.name.scala_hash(),
    node(&d.value),
    boolean_hash(d.is_dictionary_def),
]);
case_class!(DefEnum as "DefEnum", |d| [
    d.name.scala_hash(),
    option(&d.type_name, node),
    list(&d.constants, annotated_node),
    option(&d.default, node),
    boolean_hash(d.is_dictionary_def),
]);
case_class!(DefEnumConstant as "DefEnumConstant", |d| [d.name.scala_hash(), option(&d.value, node)]);
case_class!(DefModule as "DefModule", |d| [
    d.name.scala_hash(),
    list(&d.members, ScalaHash::scala_hash),
]);
case_class!(DefInterface as "DefInterface", |d| [
    d.name.scala_hash(),
    list(&d.members, ScalaHash::scala_hash),
]);
case_class!(DefStruct as "DefStruct", |d| [
    d.name.scala_hash(),
    list(&d.members, annotated_node),
    option(&d.default, node),
    boolean_hash(d.is_dictionary_def),
]);
case_class!(StructTypeMember as "StructTypeMember", |d| [
    d.name.scala_hash(),
    option(&d.size, node),
    node(&d.type_name),
    option(&d.format, node),
]);
case_class!(DefPort as "DefPort", |d| [
    d.name.scala_hash(),
    list(&d.params, annotated_node),
    option(&d.return_type, node),
]);
case_class!(SpecInclude as "SpecInclude", |d| [node(&d.file)]);
case_class!(SpecInterfaceImport as "SpecImport", |d| [node(&d.interface)]);
case_class!(SpecLoc as "SpecLoc", |d| [
    d.kind.scala_hash(),
    node(&d.symbol),
    node(&d.file),
    boolean_hash(d.is_dictionary_def),
]);

impl ScalaHash for SpecPortInstance {
    fn scala_hash(&self) -> i32 {
        match self {
            SpecPortInstance::General(d) => d.scala_hash(),
            SpecPortInstance::Special(d) => d.scala_hash(),
        }
    }
}

case_class!(SpecGeneralPortInstance as "General", |d| [
    d.kind.scala_hash(),
    d.name.scala_hash(),
    option(&d.size, node),
    option(&d.port, node),
    option(&d.priority, node),
    option(&d.queue_full, queue_full_node),
]);
case_class!(SpecSpecialPortInstance as "Special", |d| [
    option(&d.input_kind, ScalaHash::scala_hash),
    d.kind.scala_hash(),
    d.name.scala_hash(),
    option(&d.priority, node),
    option(&d.queue_full, queue_full_node),
]);

/// `AstNode[QueueFull]`
fn queue_full_node(queue_full: &QueueFullSpecifier) -> i32 {
    node_hash(queue_full.id(), queue_full.kind.scala_hash())
}

// Components

case_class!(SpecCommand as "SpecCommand", |d| [
    d.kind.scala_hash(),
    d.name.scala_hash(),
    list(&d.params, annotated_node),
    option(&d.opcode, node),
    option(&d.priority, node),
    option(&d.queue_full, queue_full_node),
]);
case_class!(SpecContainer as "SpecContainer", |d| [
    d.name.scala_hash(),
    option(&d.id, node),
    option(&d.default_priority, node),
]);
case_class!(EventThrottle as "EventThrottle", |d| [node(&d.count), option(&d.every, node)]);
case_class!(SpecEvent as "SpecEvent", |d| [
    d.name.scala_hash(),
    list(&d.params, annotated_node),
    d.severity.scala_hash(),
    option(&d.id, node),
    node(&d.format),
    option(&d.throttle, node),
]);
case_class!(SpecInternalPort as "SpecInternalPort", |d| [
    d.name.scala_hash(),
    list(&d.params, annotated_node),
    option(&d.priority, node),
    option(&d.queue_full, ScalaHash::scala_hash),
]);
case_class!(SpecParam as "SpecParam", |d| [
    d.name.scala_hash(),
    node(&d.type_name),
    option(&d.default, node),
    option(&d.id, node),
    option(&d.set_opcode, node),
    option(&d.save_opcode, node),
    boolean_hash(d.is_external),
]);
case_class!(SpecPortMatching as "SpecPortMatching", |d| [node(&d.port1), node(&d.port2)]);
case_class!(SpecRecord as "SpecRecord", |d| [
    d.name.scala_hash(),
    node(&d.record_type),
    boolean_hash(d.is_array),
    option(&d.id, node),
]);
case_class!(SpecStateMachineInstance as "SpecStateMachineInstance", |d| [
    d.name.scala_hash(),
    node(&d.state_machine),
    option(&d.priority, node),
    option(&d.queue_full, ScalaHash::scala_hash),
]);
case_class!(SpecTlmChannel as "SpecTlmChannel", |d| [
    d.name.scala_hash(),
    node(&d.type_name),
    option(&d.id, node),
    option(&d.update, ScalaHash::scala_hash),
    option(&d.format, node),
    list(&d.low, limit),
    list(&d.high, limit),
]);

/// `SpecTlmChannel.Limit`: the tuple of the node of the kind and the node of
/// the value
fn limit(limit: &TlmChannelLimit) -> i32 {
    tuple_hash(&[
        node_hash(limit.id(), limit.kind.scala_hash()),
        node(&limit.value),
    ])
}

// State machines

case_class!(DefStateMachine as "DefStateMachine", |d| [
    d.name.scala_hash(),
    option(&d.members, |members| list(members, ScalaHash::scala_hash)),
]);
case_class!(DefAction as "DefAction", |d| [d.name.scala_hash(), option(&d.type_name, node)]);
case_class!(DefGuard as "DefGuard", |d| [d.name.scala_hash(), option(&d.type_name, node)]);
case_class!(DefSignal as "DefSignal", |d| [d.name.scala_hash(), option(&d.type_name, node)]);
case_class!(DefChoice as "DefChoice", |d| [
    d.name.scala_hash(),
    node(&d.guard),
    node(&d.if_transition),
    node(&d.else_transition),
]);
impl ScalaHash for DefState {
    fn scala_hash(&self) -> i32 {
        state_memo::once(self, || {
            product_hash(
                "DefState",
                &[
                    self.name.scala_hash(),
                    list(&self.members, ScalaHash::scala_hash),
                ],
            )
        })
    }
}

pub use state_memo::StateMemo;

/// The hashes of the state definitions already hashed, by their nodes,
/// while a [`StateMemo`] lives.
///
/// The hash of a state covers the states in it, and the analysis of a state
/// machine hashes every state: without this, n nested states are hashed in
/// n^2 steps. Whoever holds a `StateMemo` borrows the syntax tree for as
/// long, so a node is one definition, and its copies are equal; the table
/// is emptied when the last one is dropped.
mod state_memo {
    use super::{DefState, TRACE};
    use std::cell::RefCell;
    use std::collections::HashMap;

    #[derive(Default)]
    struct Table {
        holders: usize,
        hashes: HashMap<fpp_core::Node, i32>,
    }

    thread_local! {
        static TABLE: RefCell<Table> = RefCell::default();
    }

    /// While it lives, the hash of a state definition is computed once. The
    /// syntax tree must not change meanwhile.
    pub struct StateMemo(());

    impl StateMemo {
        pub fn begin() -> StateMemo {
            TABLE.with_borrow_mut(|table| table.holders += 1);
            StateMemo(())
        }
    }

    impl Drop for StateMemo {
        fn drop(&mut self) {
            TABLE.with_borrow_mut(|table| {
                table.holders -= 1;
                if table.holders == 0 {
                    table.hashes = HashMap::new();
                }
            });
        }
    }

    pub(super) fn once(state: &DefState, hash: impl FnOnce() -> i32) -> i32 {
        // A trace lists every node each time it is hashed
        let traced = TRACE.with_borrow(|trace| trace.is_some());
        if traced || TABLE.with_borrow(|table| table.holders == 0) {
            return hash();
        }
        let node = state.node_id;
        if let Some(known) = TABLE.with_borrow(|table| table.hashes.get(&node).copied()) {
            return known;
        }
        let computed = hash();
        TABLE.with_borrow_mut(|table| table.hashes.insert(node, computed));
        computed
    }
}
case_class!(TransitionExpr as "TransitionExpr", |d| [
    d.actions.as_ref().map_or_else(|| list_hash(&[]), actions),
    node(&d.target),
]);
case_class!(SpecInitialTransition as "SpecInitialTransition", |d| [node(&d.transition)]);
case_class!(SpecStateEntry as "SpecStateEntry", |d| [actions(&d.actions)]);
case_class!(SpecStateExit as "SpecStateExit", |d| [actions(&d.actions)]);
case_class!(SpecStateTransition as "SpecStateTransition", |d| [
    node(&d.signal),
    option(&d.guard, node),
    d.transition_or_do.scala_hash(),
]);

/// The list of the nodes of the actions of a `do` expression
fn actions(do_expr: &DoExpr) -> i32 {
    list(&do_expr.actions, node)
}

impl ScalaHash for TransitionOrDo {
    fn scala_hash(&self) -> i32 {
        match self {
            TransitionOrDo::Transition(transition) => {
                product_hash("Transition", &[node(transition)])
            }
            TransitionOrDo::Do(do_expr) => product_hash("Do", &[actions(do_expr)]),
        }
    }
}

// Templates

impl ScalaHash for TemplateParam {
    fn scala_hash(&self) -> i32 {
        match self {
            TemplateParam::Constant(p) => p.scala_hash(),
            TemplateParam::Type(p) => p.scala_hash(),
            TemplateParam::Interface(p) => p.scala_hash(),
        }
    }
}

case_class!(TemplateParamConstant as "Constant", |d| [d.name.scala_hash(), node(&d.type_name)]);
case_class!(TemplateParamType as "Type", |d| [d.name.scala_hash()]);
case_class!(TemplateParamInterface as "Interface", |d| [d.name.scala_hash(), node(&d.interface)]);

impl ScalaHash for TemplateArg {
    fn scala_hash(&self) -> i32 {
        match &self.kind {
            TemplateArgKind::Constant(expr) => product_hash("Constant", &[node(expr)]),
            TemplateArgKind::Type(type_name) => product_hash("Type", &[node(type_name)]),
            TemplateArgKind::Interface(instance) => product_hash("Interface", &[node(instance)]),
        }
    }
}

case_class!(DefModuleTemplate as "DefModuleTemplate", |d| [
    d.name.scala_hash(),
    list(&d.params, annotated_node),
    list(&d.members, ScalaHash::scala_hash),
]);
case_class!(SpecTemplateExpand as "SpecTemplateExpand", |d| [
    node(&d.template),
    list(&d.args, node),
    option(&d.members, |members| list(members, ScalaHash::scala_hash)),
]);

// Topologies

case_class!(DefTopology as "DefTopology", |d| [
    boolean_hash(d.is_deployment),
    d.name.scala_hash(),
    list(&d.members, ScalaHash::scala_hash),
    list(&d.implements, node),
]);
case_class!(DefSystem as "DefSystem", |d| [d.name.scala_hash(), node(&d.topology)]);
case_class!(SpecInstance as "SpecInstance", |d| [node(&d.instance)]);
case_class!(PortInstanceIdentifier as "PortInstanceIdentifier", |d| [
    node(&d.interface_instance),
    node(&d.port_name),
]);
case_class!(Connection as "Connection", |d| [
    boolean_hash(d.is_unmatched),
    node(&d.from_port),
    option(&d.from_index, node),
    node(&d.to_port),
    option(&d.to_index, node),
]);
case_class!(SpecDirectConnectionGraph as "Direct", |d| [
    d.name.scala_hash(),
    list(&d.connections, |c| annotated(c.id(), c.scala_hash())),
]);
case_class!(SpecPatternConnectionGraph as "Pattern", |d| [
    d.kind.scala_hash(),
    node(&d.source),
    list(&d.targets, node),
]);
case_class!(TlmChannelIdentifier as "TlmChannelIdentifier", |d| [
    node(&d.component_instance),
    node(&d.channel_name),
]);
case_class!(SpecTopPort as "SpecTopPort", |d| [d.name.scala_hash(), node(&d.underlying_port)]);
case_class!(SpecTlmPacketSet as "SpecTlmPacketSet", |d| [
    d.name.scala_hash(),
    list(&d.members, ScalaHash::scala_hash),
    list(&d.omitted, node),
]);
case_class!(SpecTlmPacket as "SpecTlmPacket", |d| [
    d.name.scala_hash(),
    option(&d.id, node),
    node(&d.group),
    list(&d.members, ScalaHash::scala_hash),
]);
