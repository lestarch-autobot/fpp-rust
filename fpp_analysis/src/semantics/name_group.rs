use fpp_macros::EnumMap;
use std::fmt::{Display, Formatter};

/// A name group
#[derive(EnumMap, Copy, Clone, Debug)]
pub enum NameGroup {
    PortInterfaceInstance,
    Component,
    Port,
    PortInterface,
    StateMachine,
    System,
    Topology,
    Type,
    Template,
    Value,
}

impl NameGroup {
    /// The name groups that a module definition resides in, in the order that
    /// a module symbol is entered into them. These are the name groups of the
    /// FPP spec (Scoping of Names, Name Groups), as in `NameGroup.groups` of
    /// the reference: a module is in neither the topology nor the system name
    /// group, so a module and a system may share a name.
    pub const GROUPS: [NameGroup; 8] = [
        NameGroup::Component,
        NameGroup::Port,
        NameGroup::StateMachine,
        NameGroup::PortInterfaceInstance,
        NameGroup::PortInterface,
        NameGroup::Template,
        NameGroup::Type,
        NameGroup::Value,
    ];

    /// The hash code of the name group in the reference: that of a Scala
    /// case object, the hash of its name (NameGroup.scala)
    pub fn scala_hash(self) -> i32 {
        fpp_scala::hash::case_object_hash(match self {
            NameGroup::PortInterfaceInstance => "PortInterfaceInstance",
            NameGroup::Component => "Component",
            NameGroup::Port => "Port",
            NameGroup::PortInterface => "PortInterface",
            NameGroup::StateMachine => "StateMachine",
            NameGroup::System => "System",
            NameGroup::Topology => "Topology",
            NameGroup::Type => "Type",
            NameGroup::Template => "Template",
            NameGroup::Value => "Value",
        })
    }
}

impl Display for NameGroup {
    fn fmt(&self, f: &mut Formatter<'_>) -> std::fmt::Result {
        let name = match self {
            NameGroup::PortInterfaceInstance => "component instance or topology",
            NameGroup::Component => "component",
            NameGroup::Port => "port",
            NameGroup::PortInterface => "interface",
            NameGroup::StateMachine => "state machine",
            NameGroup::System => "system",
            NameGroup::Topology => "topology",
            NameGroup::Type => "type",
            NameGroup::Template => "template",
            NameGroup::Value => "constant",
        };

        f.write_str(name)
    }
}
