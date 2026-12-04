//! Dependencies on the F Prime framework.
//!
//! Ports `analysis/ComputeDependencies/Framework` of the Scala
//! implementation.

use fpp_ast::{
    ComponentKind, ComponentMember, GeneralPortInstanceKind, InputPortKind, InterfaceMember,
    ModuleMember, SpecPortInstance, TransUnit,
};
use std::collections::BTreeSet;

/// A dependency on the F Prime framework. The order of the variants is the
/// order in which a build links the dependencies.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum FrameworkDependency {
    /// The base class of the queued and active components
    FwCompQueued,
    /// The operating system layer
    Os,
    /// The base class of the passive components
    FwComp,
}

impl std::fmt::Display for FrameworkDependency {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(match self {
            FrameworkDependency::FwCompQueued => "Fw_CompQueued",
            FrameworkDependency::Os => "Os",
            FrameworkDependency::FwComp => "Fw_Comp",
        })
    }
}

/// Compute the framework dependencies of a list of translation units, in
/// link order. The include specifiers of the translation units must be
/// resolved.
pub fn compute_framework_dependencies(tul: &[TransUnit]) -> Vec<FrameworkDependency> {
    let mut s = BTreeSet::new();
    for tu in tul {
        module_members(&mut s, &tu.0);
    }
    s.into_iter().collect()
}

fn module_members(s: &mut BTreeSet<FrameworkDependency>, members: &[ModuleMember]) {
    for member in members {
        match member {
            ModuleMember::DefComponent(d) => {
                match d.kind {
                    ComponentKind::Passive => {
                        s.insert(FrameworkDependency::FwComp);
                    }
                    ComponentKind::Active | ComponentKind::Queued => {
                        s.insert(FrameworkDependency::FwCompQueued);
                        s.insert(FrameworkDependency::Os);
                    }
                }
                for member in &d.members {
                    if let ComponentMember::SpecPortInstance(spec) = member {
                        spec_port_instance(s, spec);
                    }
                }
            }
            ModuleMember::DefInterface(d) => {
                for member in &d.members {
                    if let InterfaceMember::SpecPortInstance(spec) = member {
                        spec_port_instance(s, spec);
                    }
                }
            }
            ModuleMember::DefModule(d) => module_members(s, &d.members),
            ModuleMember::DefModuleTemplate(d) => module_members(s, &d.members),
            ModuleMember::SpecTemplateExpand(e) => {
                module_members(s, e.members.as_deref().unwrap_or_default())
            }
            _ => {}
        }
    }
}

/// A guarded input port needs a mutex of the operating system layer
fn spec_port_instance(s: &mut BTreeSet<FrameworkDependency>, spec: &SpecPortInstance) {
    if let SpecPortInstance::General(general) = spec
        && matches!(
            general.kind,
            GeneralPortInstanceKind::Input(InputPortKind::Guarded)
        )
    {
        s.insert(FrameworkDependency::Os);
    }
}
