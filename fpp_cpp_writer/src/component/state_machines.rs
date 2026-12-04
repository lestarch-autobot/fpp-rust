//! The state machine instances of a component base class
//! (`ComponentStateMachines.scala`). TODO(C2): port.

use super::utils::*;
use crate::cpp_doc::ClassMember;
use fpp_codegen::Line;

macro_rules! stub {
    ($($name:ident),*) => {
        $(
            /// Not ported yet.
            pub fn $name(_c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
                vec![]
            }
        )*
    };
}
stub!(
    get_constant_members,
    get_type_members,
    get_protected_function_members,
    get_private_function_members,
    get_variable_members
);

/// Not ported yet.
pub fn get_anonymous_namespace_lines(_c: &ComponentCppWriterUtils) -> Vec<Line> {
    vec![]
}

/// Not ported yet.
pub fn write_dispatch_cases(_c: &ComponentCppWriterUtils) -> Vec<Line> {
    vec![]
}
