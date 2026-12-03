//! Writes a [`CppDoc`] as an hpp file (`CppDocHppWriter.scala`).

use super::writer::{
    Context, last_segment, left_align_directive, write_banner, write_doxygen_comment_opt,
    write_doxygen_post_comment,
};
use super::{
    Class, ClassMember, Constructor, CppDoc, Destructor, Function, Lines, LinesOutput, Member,
    Namespace, Param, SvQualifier,
};
use fpp_codegen::{INDENT_INCREMENT, IndentMode, Line, indent_in, line, lines};

/// The lines of the hpp file of a document.
pub fn write(cpp_doc: &CppDoc) -> Vec<Line> {
    let hpp_file = &cpp_doc.hpp_file;
    let context = Context {
        default_cpp_file_name: &cpp_doc.cpp_file_name,
        output_cpp_file_name: None,
        class_names: Vec::new(),
    };
    let extension = last_segment(&hpp_file.name, ".");
    let description = format!("{extension} file for {}", cpp_doc.description);
    let mut out = write_banner(cpp_doc, &hpp_file.name, &description);
    out.extend(open_include_guard(&hpp_file.include_guard));
    out.extend(cpp_doc.members.iter().flat_map(|m| member(&context, m)));
    out.extend(close_include_guard());
    out.into_iter().map(left_align_directive).collect()
}

/// Put an optional Doxygen post comment after the text `s`.
pub fn add_param_comment(s: &str, comment: Option<&str>) -> Vec<Line> {
    match comment {
        Some(comment) => Line::join_lists(
            IndentMode::Indent,
            lines(s),
            " ",
            write_doxygen_post_comment(comment),
        ),
        None => lines(s),
    }
}

/// An access tag (`public`, ...) of a class, after a blank line.
pub fn write_access_tag(tag: &str) -> Vec<Line> {
    vec![Line::blank(), line(format!("{tag}:")).indent_out(2)]
}

fn open_include_guard(guard: &str) -> Vec<Line> {
    vec![
        Line::blank(),
        line(format!("#ifndef {guard}")),
        line(format!("#define {guard}")),
    ]
}

fn close_include_guard() -> Vec<Line> {
    vec![Line::blank(), line("#endif")]
}

fn param_string(p: &Param) -> String {
    let s = super::cpp_writer::param_string(p);
    match &p.default {
        Some(default) => format!("{s} = {default}"),
        None => s,
    }
}

fn write_params(prefix: &str, params: &[Param]) -> Vec<Line> {
    match params {
        [] => lines(&format!("{prefix}()")),
        [p] if p.comment.is_none() => lines(&format!("{prefix}({})", param_string(p))),
        [init @ .., last] => {
            let mut out = vec![line(format!("{prefix}("))];
            let param_lines = init
                .iter()
                .flat_map(|p| {
                    add_param_comment(&format!("{},", param_string(p)), p.comment.as_deref())
                })
                .chain(add_param_comment(
                    &param_string(last),
                    last.comment.as_deref(),
                ));
            out.extend(param_lines.map(|l| l.indent_in(2 * INDENT_INCREMENT)));
            out.push(line(")"));
            out
        }
    }
}

fn member(context: &Context, m: &Member) -> Vec<Line> {
    match m {
        Member::Class(c) => class(context, c),
        Member::Lines(l) => write_lines(l),
        Member::Function(f) => function(f),
        Member::Namespace(n) => namespace(context, n),
    }
}

fn class_member(context: &Context, m: &ClassMember) -> Vec<Line> {
    match m {
        ClassMember::Class(c) => class(context, c),
        ClassMember::Constructor(c) => constructor(context, c),
        ClassMember::Destructor(d) => destructor(context, d),
        ClassMember::Lines(l) => write_lines(l),
        ClassMember::Function(f) => function(f),
    }
}

fn namespace(context: &Context, n: &Namespace) -> Vec<Line> {
    let mut out = vec![Line::blank(), line(format!("namespace {} {{", n.name))];
    out.extend(
        n.members
            .iter()
            .flat_map(|m| member(context, m))
            .map(indent_in),
    );
    out.extend([Line::blank(), line("}")]);
    out
}

fn class(context: &Context, c: &Class) -> Vec<Line> {
    let class_name = if c.is_final {
        format!("class {} final", c.name)
    } else {
        format!("class {}", c.name)
    };
    let mut out = write_doxygen_comment_opt(c.comment.as_deref());
    match &c.superclass_decls {
        Some(decls) => out.extend([
            line(format!("{class_name} :")),
            indent_in(line(decls.as_str())),
            line("{"),
        ]),
        None => out.extend(lines(&format!("{class_name} {{"))),
    }
    let inner = context.enter_class(&c.name);
    out.extend(
        c.members
            .iter()
            .flat_map(|m| class_member(&inner, m))
            .map(|l| l.indent_in(2 * INDENT_INCREMENT)),
    );
    out.extend([Line::blank(), line("};")]);
    out
}

fn constructor(context: &Context, c: &Constructor) -> Vec<Line> {
    let mut out = write_doxygen_comment_opt(c.comment.as_deref());
    let params = write_params(context.enclosing_class_unqualified(), &c.params);
    let name_and_params = Line::add_suffix(params, ";");
    out.extend(if c.is_explicit {
        Line::add_prefix("explicit ", name_and_params)
    } else {
        name_and_params
    });
    out
}

fn destructor(context: &Context, d: &Destructor) -> Vec<Line> {
    let class_name = context.enclosing_class_unqualified();
    let mut out = write_doxygen_comment_opt(d.comment.as_deref());
    out.extend(lines(&if d.is_virtual {
        format!("virtual ~{class_name}();")
    } else {
        format!("~{class_name}();")
    }));
    out
}

fn function(f: &Function) -> Vec<Line> {
    let qualifier = match f.sv_qualifier {
        SvQualifier::PureVirtual | SvQualifier::Virtual => "virtual ",
        SvQualifier::Static => "static ",
        _ => "",
    };
    let ret_type = match f.ret_type.hpp_type.as_str() {
        "" => String::new(),
        t => format!("{t} "),
    };
    let mut prototype = write_params(&format!("{qualifier}{ret_type}{}", f.name), &f.params);
    if f.is_const {
        prototype = Line::add_suffix(prototype, " const");
    }
    let end = match f.sv_qualifier {
        SvQualifier::Final => " final;",
        SvQualifier::Override => " override;",
        SvQualifier::PureVirtual => " = 0;",
        _ => ";",
    };
    let mut out = write_doxygen_comment_opt(f.comment.as_deref());
    out.extend(Line::add_suffix(prototype, end));
    out
}

fn write_lines(l: &Lines) -> Vec<Line> {
    match l.output {
        LinesOutput::Hpp | LinesOutput::Both => l.content.clone(),
        LinesOutput::Cpp => Vec::new(),
    }
}
