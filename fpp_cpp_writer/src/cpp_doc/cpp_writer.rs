//! Writes a [`CppDoc`] as a cpp file (`CppDocCppWriter.scala`).

use super::writer::{Context, left_align_directive, write_banner, write_function_body};
use super::{
    Class, ClassMember, Constructor, CppDoc, Destructor, Function, Lines, LinesOutput, Member,
    Namespace, Param, SvQualifier,
};
use fpp_codegen::{INDENT_INCREMENT, IndentMode, Line, indent_in, line, lines};

/// The lines of a cpp file of a document: the default cpp file, or the file
/// `<cpp_file_name_base>.cpp`.
pub fn write(cpp_doc: &CppDoc, cpp_file_name_base: Option<&str>) -> Vec<Line> {
    let context = Context {
        default_cpp_file_name: &cpp_doc.cpp_file_name,
        output_cpp_file_name: cpp_file_name_base.map(|base| format!("{base}.cpp")),
        class_names: Vec::new(),
    };
    let description = format!("cpp file for {}", cpp_doc.description);
    let mut out = write_banner(cpp_doc, context.output_cpp_file_name(), &description);
    out.extend(cpp_doc.members.iter().flat_map(|m| member(&context, m)));
    out.into_iter().map(left_align_directive).collect()
}

/// A parameter as written in a cpp file: no default value.
pub(super) fn param_string(p: &Param) -> String {
    format!("{} {}", p.t.hpp_type, p.name)
}

pub fn write_params(prefix: &str, params: &[Param]) -> Vec<Line> {
    match params {
        [] => lines(&format!("{prefix}()")),
        [p] => lines(&format!("{prefix}({})", param_string(p))),
        [init @ .., last] => {
            let mut out = vec![line(format!("{prefix}("))];
            let param_lines = init
                .iter()
                .map(|p| line(format!("{},", param_string(p))))
                .chain([line(param_string(last))]);
            out.extend(param_lines.map(|l| l.indent_in(2 * INDENT_INCREMENT)));
            out.push(line(")"));
            out
        }
    }
}

/// Whether a member that selects `cpp_file_name_base` goes to the file being
/// written.
fn is_selected(context: &Context, cpp_file_name_base: Option<&str>) -> bool {
    match cpp_file_name_base {
        Some(base) => format!("{base}.cpp") == context.output_cpp_file_name(),
        None => context.default_cpp_file_name == context.output_cpp_file_name(),
    }
}

fn member(context: &Context, m: &Member) -> Vec<Line> {
    match m {
        Member::Class(c) => class(context, c),
        Member::Lines(l) => write_lines(context, l),
        Member::Function(f) => function(context, f),
        Member::Namespace(n) => namespace(context, n),
    }
}

fn class_member(context: &Context, m: &ClassMember) -> Vec<Line> {
    match m {
        ClassMember::Class(c) => class(context, c),
        ClassMember::Constructor(c) => constructor(context, c),
        ClassMember::Destructor(d) => destructor(context, d),
        ClassMember::Lines(l) => write_lines(context, l),
        ClassMember::Function(f) => function(context, f),
    }
}

/// A namespace. One without output is not written: its members may all go to
/// other cpp files.
fn namespace(context: &Context, n: &Namespace) -> Vec<Line> {
    let body: Vec<Line> = n.members.iter().flat_map(|m| member(context, m)).collect();
    if body.is_empty() {
        return body;
    }
    let mut out = vec![Line::blank(), line(format!("namespace {} {{", n.name))];
    out.extend(body.into_iter().map(indent_in));
    out.extend([Line::blank(), line("}")]);
    out
}

fn class(context: &Context, c: &Class) -> Vec<Line> {
    let inner = context.enter_class(&c.name);
    c.members
        .iter()
        .flat_map(|m| class_member(&inner, m))
        .collect()
}

fn constructor(context: &Context, c: &Constructor) -> Vec<Line> {
    if !is_selected(context, c.cpp_file_name_base.as_deref()) {
        return Vec::new();
    }
    let mut params = write_params(context.enclosing_class_unqualified(), &c.params);
    if !c.initializers.is_empty() {
        params = Line::add_suffix(params, " :");
    }
    let last = c.initializers.len().saturating_sub(1);
    let initializers = c.initializers.iter().enumerate().map(|(i, initializer)| {
        let separator = if i == last { "" } else { "," };
        line(format!("{initializer}{separator}")).indent_in(2 * INDENT_INCREMENT)
    });
    let mut out = vec![Line::blank()];
    out.extend(lines(&format!(
        "{} ::",
        context.enclosing_class_qualified()
    )));
    out.extend(params.into_iter().map(indent_in));
    out.extend(initializers);
    out.extend(write_function_body(&c.body));
    out
}

fn destructor(context: &Context, d: &Destructor) -> Vec<Line> {
    if !is_selected(context, d.cpp_file_name_base.as_deref()) {
        return Vec::new();
    }
    let mut out = vec![
        Line::blank(),
        line(format!("{} ::", context.enclosing_class_qualified())),
        indent_in(line(format!(
            "~{}()",
            context.enclosing_class_unqualified()
        ))),
    ];
    out.extend(write_function_body(&d.body));
    out
}

fn function(context: &Context, f: &Function) -> Vec<Line> {
    if !is_selected(context, f.cpp_file_name_base.as_deref()) {
        return Vec::new();
    }
    // A pure virtual function without a body has no implementation.
    if f.sv_qualifier == SvQualifier::PureVirtual && f.body.is_empty() {
        return Vec::new();
    }
    let mut prototype = write_params(&f.name, &f.params);
    if f.is_const {
        prototype = Line::add_suffix(prototype, " const");
    }
    let ret_type = match f.ret_type.cpp_type() {
        "" => String::new(),
        t => format!("{t} "),
    };
    let body = write_function_body(&f.body);
    let mut out = vec![Line::blank()];
    if context.class_names.is_empty() {
        let start = Line::add_prefix(&ret_type, prototype);
        out.extend(Line::join_lists(IndentMode::NoIndent, start, " ", body));
    } else {
        out.push(line(format!(
            "{ret_type}{} ::",
            context.enclosing_class_qualified()
        )));
        out.extend(prototype.into_iter().map(indent_in));
        out.extend(body);
    }
    out
}

fn write_lines(context: &Context, l: &Lines) -> Vec<Line> {
    match l.output {
        LinesOutput::Hpp => Vec::new(),
        LinesOutput::Cpp | LinesOutput::Both
            if is_selected(context, l.cpp_file_name_base.as_deref()) =>
        {
            l.content.clone()
        }
        _ => Vec::new(),
    }
}
