//! Constructors of the document members of a component class (the member
//! helpers of `ComponentCppWriterUtils.scala`).

use crate::cpp_doc::{
    Class, ClassMember, Constructor, Destructor, Function, Member, Param, SvQualifier,
    Type as CppType,
};
use fpp_codegen::Line;

/// A class as a document member.
pub fn class_member(
    comment: Option<String>,
    name: impl Into<String>,
    superclass_decls: Option<String>,
    members: Vec<ClassMember>,
) -> Member {
    Member::Class(Class {
        comment,
        name: name.into(),
        superclass_decls,
        members,
        is_final: false,
    })
}

/// A member function.
pub fn function_class_member(
    comment: Option<String>,
    name: impl Into<String>,
    params: Vec<Param>,
    ret_type: CppType,
    body: Vec<Line>,
    sv_qualifier: SvQualifier,
) -> ClassMember {
    ClassMember::Function(Function {
        comment,
        name: name.into(),
        params,
        ret_type,
        body,
        sv_qualifier,
        is_const: false,
        cpp_file_name_base: None,
    })
}

/// A constant member function.
pub fn const_function_class_member(
    comment: Option<String>,
    name: impl Into<String>,
    params: Vec<Param>,
    ret_type: CppType,
    body: Vec<Line>,
    sv_qualifier: SvQualifier,
) -> ClassMember {
    match function_class_member(comment, name, params, ret_type, body, sv_qualifier) {
        ClassMember::Function(function) => ClassMember::Function(Function {
            is_const: true,
            ..function
        }),
        member => member,
    }
}

/// A constructor.
pub fn constructor_class_member(
    comment: Option<String>,
    params: Vec<Param>,
    initializers: Vec<String>,
    body: Vec<Line>,
) -> ClassMember {
    ClassMember::Constructor(Constructor {
        comment,
        params,
        initializers,
        body,
        is_explicit: false,
        cpp_file_name_base: None,
    })
}

/// A destructor.
pub fn destructor_class_member(
    comment: Option<String>,
    body: Vec<Line>,
    is_virtual: bool,
) -> ClassMember {
    ClassMember::Destructor(Destructor {
        comment,
        body,
        is_virtual,
        cpp_file_name_base: None,
    })
}

/// A function parameter with a comment.
pub fn param(t: &str, name: &str, comment: &str) -> Param {
    Param::new(CppType::new(t), name).with_comment(comment)
}
