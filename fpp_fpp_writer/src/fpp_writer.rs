//! Writes an AST as FPP source (`fpp-to-fpp`).
//!
//! Ports `codegen/FppWriter.scala` of the Scala implementation: one function
//! per AST node kind, each returning the lines of that node. The lines of the
//! parts of a node are joined with the operations of [`JoinOps`].

use fpp_ast::*;
use fpp_codegen::{IndentMode, Line, indent_in, line, lines};
use fpp_core::Annotated;
use fpp_parser::is_state_enum;

/// The lines of the FPP source of a translation unit.
pub fn trans_unit(tu: &TransUnit) -> Vec<Line> {
    Line::blank_separated(module_member, &tu.0)
}

/// Ways to join the lines of one part of a node to the lines of the next.
trait JoinOps: Sized {
    /// Join the first of `rest` to the last line with `sep`, and line up
    /// the others after it.
    fn join(self, sep: &str, rest: Vec<Line>) -> Vec<Line>;

    /// As [`JoinOps::join`], leaving the indentation of the other lines alone.
    fn join_no_indent(self, sep: &str, rest: Vec<Line>) -> Vec<Line>;

    /// End the last line with a line continuation and put `rest`, prefixed
    /// with `sep`, on the next lines, indented one level.
    fn join_with_break(self, sep: &str, rest: Vec<Line>) -> Vec<Line>;

    /// Put `suffix` after the last line.
    fn add_suffix(self, suffix: &str) -> Vec<Line>;

    /// [`JoinOps::join`] the lines of `opt`, if it has a value.
    fn join_opt<T>(self, opt: Option<T>, sep: &str, f: impl FnOnce(T) -> Vec<Line>) -> Vec<Line>;

    /// [`JoinOps::join_with_break`] the lines of `opt`, if it has a value.
    fn join_opt_with_break<T>(
        self,
        opt: Option<T>,
        sep: &str,
        f: impl FnOnce(T) -> Vec<Line>,
    ) -> Vec<Line>;
}

impl JoinOps for Vec<Line> {
    fn join(self, sep: &str, rest: Vec<Line>) -> Vec<Line> {
        Line::join_lists(IndentMode::Indent, self, sep, rest)
    }

    fn join_no_indent(self, sep: &str, rest: Vec<Line>) -> Vec<Line> {
        Line::join_lists(IndentMode::NoIndent, self, sep, rest)
    }

    fn join_with_break(self, sep: &str, rest: Vec<Line>) -> Vec<Line> {
        if sep.is_empty() && rest.is_empty() {
            return self;
        }
        let mut out = Line::add_suffix(self, " \\");
        out.extend(Line::add_prefix(sep, rest).into_iter().map(indent_in));
        out
    }

    fn add_suffix(self, suffix: &str) -> Vec<Line> {
        Line::add_suffix(self, suffix)
    }

    fn join_opt<T>(self, opt: Option<T>, sep: &str, f: impl FnOnce(T) -> Vec<Line>) -> Vec<Line> {
        match opt {
            Some(t) => self.join(sep, f(t)),
            None => self,
        }
    }

    fn join_opt_with_break<T>(
        self,
        opt: Option<T>,
        sep: &str,
        f: impl FnOnce(T) -> Vec<Line>,
    ) -> Vec<Line> {
        match opt {
            Some(t) => self.join_with_break(sep, f(t)),
            None => self,
        }
    }
}

/// Concatenate lists of lines.
fn concat<const N: usize>(lists: [Vec<Line>; N]) -> Vec<Line> {
    lists.into_iter().flatten().collect()
}

fn indented(ls: Vec<Line>) -> Vec<Line> {
    ls.into_iter().map(indent_in).collect()
}

fn add_braces(ls: Vec<Line>) -> Vec<Line> {
    concat([lines("{"), indented(ls), lines("}")])
}

fn add_braces_if_nonempty(ls: Vec<Line>) -> Vec<Line> {
    if ls.is_empty() { ls } else { add_braces(ls) }
}

/// A heading line that ends with `{`, the blank-separated members, and `}`,
/// with a blank line inside each brace.
fn block<T>(heading: Vec<Line>, member: impl Fn(&T) -> Vec<Line>, members: &[T]) -> Vec<Line> {
    concat([
        heading,
        vec![Line::blank()],
        indented(Line::blank_separated(member, members)),
        vec![Line::blank(), line("}")],
    ])
}

/// Lines of a node with its annotations: the pre-annotations before, and the
/// post-annotations after the last line.
fn annotate(node: &impl AstNode, body: Vec<Line>) -> Vec<Line> {
    let id = node.id();
    let pre = id
        .pre_annotation()
        .into_iter()
        .map(|s| line(format!("@ {s}")));
    let post = id
        .post_annotation()
        .into_iter()
        .map(|s| line(format!("@< {s}")));
    pre.chain(body)
        .collect::<Vec<_>>()
        .join(" ", post.collect())
}

/// An identifier, escaped with `$` if it is spelled as a keyword.
fn ident(id: &str) -> String {
    fpp_lexer::escaped_identifier(id)
}

fn ident_as_lines(id: &str) -> Vec<Line> {
    lines(&ident(id))
}

fn prefix_with_dictionary(s: &str, is_dictionary_def: bool) -> String {
    if is_dictionary_def {
        format!("dictionary {s}")
    } else {
        s.to_string()
    }
}

fn qual_ident_string(qid: &QualIdent) -> String {
    let names: Vec<String> = qid.to_ident_list().iter().map(|id| ident(id)).collect();
    let dot = if qid.is_absolute() { "." } else { "" };
    format!("{dot}{}", names.join("."))
}

fn qual_ident(qid: &QualIdent) -> Vec<Line> {
    lines(&qual_ident_string(qid))
}

fn port_instance_id(pii: &PortInstanceIdentifier) -> Vec<Line> {
    qual_ident(&pii.interface_instance).add_suffix(&format!(".{}", ident(&pii.port_name.data)))
}

fn tlm_channel_id(tci: &TlmChannelIdentifier) -> Vec<Line> {
    qual_ident(&tci.component_instance).add_suffix(&format!(".{}", ident(&tci.channel_name.data)))
}

fn queue_full(qf: &QueueFull) -> Vec<Line> {
    lines(&qf.to_string())
}

/// A string literal: on one line in double quotes, or, if it has several
/// lines, between lines of three double quotes. As Scala's `split("\n")`,
/// this drops trailing empty lines.
fn string(s: &str) -> Vec<Line> {
    let escaped = s.replace('\\', "\\\\").replace('"', "\\\"");
    let mut parts: Vec<&str> = escaped.split('\n').collect();
    while parts.len() > 1 && parts.last().is_some_and(|part| part.is_empty()) {
        parts.pop();
    }
    match parts.as_slice() {
        [part] => lines(&format!("\"{part}\"")),
        parts => concat([
            vec![line("\"\"\"")],
            parts.iter().map(|part| line(*part)).collect(),
            vec![line("\"\"\"")],
        ]),
    }
}

fn lit_string(s: &LitString) -> Vec<Line> {
    string(&s.data)
}

fn action_list(actions: &[Ident]) -> Vec<Line> {
    if actions.is_empty() {
        return lines("");
    }
    let names = actions
        .iter()
        .flat_map(|a| ident_as_lines(&a.data))
        .collect();
    lines("do").join(" ", add_braces(names))
}

fn do_expr(actions: &DoExpr) -> Vec<Line> {
    action_list(&actions.actions)
}

fn transition_expr(transition: &TransitionExpr) -> Vec<Line> {
    let actions = transition.actions.as_ref().map_or(&[][..], |d| &d.actions);
    let sep = if actions.is_empty() {
        "enter "
    } else {
        " enter "
    };
    action_list(actions).join(sep, qual_ident(&transition.target))
}

fn transition_or_do(tod: &TransitionOrDo) -> Vec<Line> {
    match tod {
        TransitionOrDo::Transition(transition) => transition_expr(transition),
        TransitionOrDo::Do(actions) => do_expr(actions),
    }
}

fn type_name(tn: &TypeName) -> Vec<Line> {
    match &tn.kind {
        TypeNameKind::Bool => lines("bool"),
        TypeNameKind::Floating(kind) => lines(&kind.to_string()),
        TypeNameKind::Integer(kind) => lines(&kind.to_string()),
        TypeNameKind::QualIdent(qid) => qual_ident(qid),
        TypeNameKind::Range {
            type_name: base,
            lower_kind,
            lower,
            upper,
            upper_kind,
        } => {
            let bound = |value: &Option<Expr>| match value {
                Some(e) => expr(e),
                None => lines("--"),
            };
            let open = match lower_kind {
                RangeBoundKind::Inclusive => "[",
                RangeBoundKind::Exclusive => "(",
            };
            let close = match upper_kind {
                RangeBoundKind::Inclusive => "]",
                RangeBoundKind::Exclusive => ")",
            };
            let range =
                Line::add_prefix_and_suffix(open, bound(lower).join(", ", bound(upper)), close);
            type_name(base).join(" in ", range)
        }
        TypeNameKind::String(size) => lines("string").join_opt(size.as_ref(), " size ", expr),
    }
}

fn expr(e: &Expr) -> Vec<Line> {
    fpp_core::stack::grow(|| match &e.kind {
        ExprKind::Array(elts) => concat([
            lines("["),
            indented(elts.iter().flat_map(expr).collect()),
            lines("]"),
        ]),
        ExprKind::Vector(elts) => concat([
            lines("<"),
            indented(elts.iter().flat_map(expr).collect()),
            lines(">"),
        ]),
        ExprKind::ArraySubscript { e1, e2 } => expr(e1).join("", bracket_expr(e2)),
        ExprKind::Binop { left, op, right } => expr(left).join(&format!(" {op} "), expr(right)),
        ExprKind::Dot { e, id } => expr(e).join(".", ident_as_lines(&id.data)),
        ExprKind::Ident { value, is_absolute } => {
            let dot = if *is_absolute { "." } else { "" };
            lines(&format!("{dot}{}", ident(value)))
        }
        ExprKind::LiteralBool(value) => lines(&value.to_string()),
        ExprKind::LiteralFloat(value) => lines(value),
        ExprKind::LiteralInt(value) => lines(value),
        ExprKind::LiteralString(value) => string(value),
        ExprKind::Paren(e) => Line::add_prefix_and_suffix("(", expr(e), ")"),
        ExprKind::SizeOf(tn) => Line::add_prefix_and_suffix("sizeof(", type_name(tn), ")"),
        ExprKind::Struct(members) => add_braces(members.iter().flat_map(struct_member).collect()),
        ExprKind::Unop { op, e } => lines(&op.to_string()).join("", expr(e)),
    })
}

fn bracket_expr(e: &Expr) -> Vec<Line> {
    Line::add_prefix_and_suffix("[", expr(e), "]")
}

fn struct_member(member: &StructExprMember) -> Vec<Line> {
    lines(&ident(&member.name.data)).join(" = ", expr(&member.value))
}

fn formal_param(fp: &FormalParam) -> Vec<Line> {
    let prefix = match fp.kind {
        FormalParamKind::Ref => "ref ",
        FormalParamKind::Value => "",
    };
    lines(&format!("{prefix}{}", ident(&fp.name.data))).join(": ", type_name(&fp.type_name))
}

/// A parenthesized list of annotated parameters; no lines if there are none.
fn param_list<T: AstNode>(f: impl Fn(&T) -> Vec<Line>, params: &[T]) -> Vec<Line> {
    if params.is_empty() {
        return vec![];
    }
    let params = params.iter().flat_map(|p| annotate(p, f(p))).collect();
    concat([lines("("), indented(params), lines(")")])
}

fn formal_param_list(params: &[FormalParam]) -> Vec<Line> {
    param_list(formal_param, params)
}

fn template_param(tp: &TemplateParam) -> Vec<Line> {
    match tp {
        TemplateParam::Constant(p) => {
            lines(&format!("constant {}: ", ident(&p.name.data))).join("", type_name(&p.type_name))
        }
        TemplateParam::Type(p) => lines(&format!("type {}", ident(&p.name.data))),
        TemplateParam::Interface(p) => {
            lines(&format!("instance {}: ", ident(&p.name.data))).join("", qual_ident(&p.interface))
        }
    }
}

fn template_arg(arg: &TemplateArg) -> Vec<Line> {
    match &arg.kind {
        TemplateArgKind::Constant(e) => lines("constant").join(" ", expr(e)),
        TemplateArgKind::Type(tn) => lines("type").join(" ", type_name(tn)),
        TemplateArgKind::Interface(qid) => lines("instance").join(" ", qual_ident(qid)),
    }
}

fn template_arg_list(args: &[TemplateArg]) -> Vec<Line> {
    if args.is_empty() {
        return vec![];
    }
    let args = args.iter().flat_map(template_arg).collect();
    concat([lines("("), indented(args), lines(")")])
}

fn module_member(member: &ModuleMember) -> Vec<Line> {
    fpp_core::stack::grow(|| {
        let body = match member {
            ModuleMember::DefAbsType(d) => def_abs_type(d),
            ModuleMember::DefAliasType(d) => def_alias_type(d),
            ModuleMember::DefArray(d) => def_array(d),
            ModuleMember::DefVector(d) => def_vector(d),
            ModuleMember::DefComponent(d) => block(
                vec![line(format!(
                    "{} component {} {{",
                    d.kind,
                    ident(&d.name.data)
                ))],
                component_member,
                &d.members,
            ),
            ModuleMember::DefComponentInstance(d) => def_component_instance(d),
            ModuleMember::DefConstant(d) => def_constant(d),
            ModuleMember::DefEnum(d) => def_enum(d),
            ModuleMember::DefInterface(d) => block(
                vec![line(format!("interface {} {{", ident(&d.name.data)))],
                interface_member,
                &d.members,
            ),
            ModuleMember::DefModule(d) => block(
                vec![line(format!("module {} {{", ident(&d.name.data)))],
                module_member,
                &d.members,
            ),
            ModuleMember::DefModuleTemplate(d) => block(
                lines(&format!("module template {}", ident(&d.name.data)))
                    .join("", param_list(template_param, &d.params))
                    .add_suffix(" {"),
                module_member,
                &d.members,
            ),
            ModuleMember::DefPort(d) => lines(&format!("port {}", ident(&d.name.data)))
                .join("", formal_param_list(&d.params))
                .join_opt(d.return_type.as_ref(), " -> ", type_name),
            ModuleMember::DefStateMachine(d) => def_state_machine(d),
            ModuleMember::DefStruct(d) => def_struct(d),
            ModuleMember::DefSystem(d) => lines(&format!("system {}:", ident(&d.name.data)))
                .join(" ", qual_ident(&d.topology)),
            ModuleMember::DefTopology(d) => def_topology(d),
            ModuleMember::SpecInclude(s) => spec_include(s),
            ModuleMember::SpecLoc(s) => {
                let kind = prefix_with_dictionary(&s.kind.to_string(), s.is_dictionary_def);
                lines(&format!("locate {kind}"))
                    .join(" ", qual_ident(&s.symbol))
                    .join(" at ", lit_string(&s.file))
            }
            ModuleMember::SpecTemplateExpand(s) => spec_template_expand(s),
        };
        annotate(member, body)
    })
}

fn spec_template_expand(s: &SpecTemplateExpand) -> Vec<Line> {
    let header = lines("expand")
        .join(" ", qual_ident(&s.template))
        .join("", template_arg_list(&s.args));
    match &s.members {
        None => header,
        Some(members) => concat([
            header.add_suffix(" {"),
            indented(concat([
                vec![Line::blank()],
                Line::blank_separated(module_member, members),
            ])),
            vec![Line::blank(), line("}")],
        ]),
    }
}

fn def_abs_type(d: &DefAbsType) -> Vec<Line> {
    lines(&format!("type {}", ident(&d.name.data)))
}

fn def_alias_type(d: &DefAliasType) -> Vec<Line> {
    let heading = format!("type {} = ", ident(&d.name.data));
    lines(&prefix_with_dictionary(&heading, d.is_dictionary_def)).join("", type_name(&d.type_name))
}

fn def_array(d: &DefArray) -> Vec<Line> {
    let heading = format!("array {} = [", ident(&d.name.data));
    lines(&prefix_with_dictionary(&heading, d.is_dictionary_def))
        .join("", expr(&d.size))
        .join("] ", type_name(&d.elt_type))
        .join_opt(d.default.as_ref(), " default ", expr)
        .join_opt(d.format.as_ref(), " format ", lit_string)
}

fn def_vector(d: &DefVector) -> Vec<Line> {
    let size = expr(&d.size);
    // A space keeps `<` and `>` apart from a size that starts or ends with
    // one: `<<` and `>>` are other tokens
    let open = match size.first() {
        Some(l) if l.string.starts_with('<') => "< ",
        _ => "<",
    };
    let close = match (&d.length_rep_type, size.last()) {
        (None, Some(l)) if l.string.ends_with('>') => " > ",
        _ => "> ",
    };
    let heading = format!("vector {} = {open}", ident(&d.name.data));
    lines(&prefix_with_dictionary(&heading, d.is_dictionary_def))
        .join("", size)
        .join_opt(d.length_rep_type.as_ref(), ": ", type_name)
        .join(close, type_name(&d.elt_type))
        .join_opt(d.default.as_ref(), " default ", expr)
        .join_opt(d.format.as_ref(), " format ", lit_string)
}

fn def_constant(d: &DefConstant) -> Vec<Line> {
    let heading = format!("constant {}", ident(&d.name.data));
    lines(&prefix_with_dictionary(&heading, d.is_dictionary_def)).join(" = ", expr(&d.value))
}

fn def_enum(d: &DefEnum) -> Vec<Line> {
    let constant = |c: &DefEnumConstant| {
        let body = lines(&ident(&c.name.data)).join_opt(c.value.as_ref(), " = ", expr);
        annotate(c, body)
    };
    let heading = format!("enum {}", ident(&d.name.data));
    lines(&prefix_with_dictionary(&heading, d.is_dictionary_def))
        .join_opt(d.type_name.as_ref(), ": ", type_name)
        .join_no_indent(
            " ",
            add_braces(d.constants.iter().flat_map(constant).collect()),
        )
        .join_opt(d.default.as_ref(), " default ", expr)
}

fn def_struct(d: &DefStruct) -> Vec<Line> {
    let member = |m: &StructTypeMember| {
        let body = lines(&format!("{}:", ident(&m.name.data)))
            .join_opt(m.size.as_ref(), " ", bracket_expr)
            .join(" ", type_name(&m.type_name))
            .join_opt(m.format.as_ref(), " format ", lit_string);
        annotate(m, body)
    };
    let heading = format!("struct {}", ident(&d.name.data));
    lines(&prefix_with_dictionary(&heading, d.is_dictionary_def))
        .join_no_indent(" ", add_braces(d.members.iter().flat_map(member).collect()))
        .join_opt(d.default.as_ref(), " default ", expr)
}

fn def_component_instance(d: &DefComponentInstance) -> Vec<Line> {
    let init = |s: &SpecInit| {
        let body = Line::add_prefix("phase ", expr(&s.phase)).join(" ", lit_string(&s.code));
        annotate(s, body)
    };
    lines(&format!("instance {}", ident(&d.name.data)))
        .join(": ", qual_ident(&d.component))
        .join(" base id ", expr(&d.base_id))
        .join_opt_with_break(d.impl_type.as_ref(), "type ", lit_string)
        .join_opt_with_break(d.file.as_ref(), "at ", lit_string)
        .join_opt_with_break(d.queue_size.as_ref(), "queue size ", expr)
        .join_opt_with_break(d.stack_size.as_ref(), "stack size ", expr)
        .join_opt_with_break(d.priority.as_ref(), "priority ", expr)
        .join_opt_with_break(d.cpu.as_ref(), "cpu ", expr)
        .join_with_break(
            "",
            add_braces_if_nonempty(d.init_specs.iter().flat_map(init).collect()),
        )
}

fn interface_member(member: &InterfaceMember) -> Vec<Line> {
    let body = match member {
        InterfaceMember::SpecPortInstance(s) => spec_port_instance(s),
        InterfaceMember::SpecInterfaceImport(s) => spec_interface_import(s),
    };
    annotate(member, body)
}

/// Writes a component member as lines.
pub fn component_member(member: &ComponentMember) -> Vec<Line> {
    let body = match member {
        ComponentMember::DefAbsType(d) => def_abs_type(d),
        ComponentMember::DefAliasType(d) => def_alias_type(d),
        ComponentMember::DefArray(d) => def_array(d),
        ComponentMember::DefVector(d) => def_vector(d),
        ComponentMember::DefConstant(d) => def_constant(d),
        ComponentMember::DefEnum(d) => def_enum(d),
        ComponentMember::DefStateMachine(d) => def_state_machine(d),
        ComponentMember::DefStruct(d) => def_struct(d),
        ComponentMember::SpecCommand(s) => {
            lines(&format!("{} command {}", s.kind, ident(&s.name.data)))
                .join("", formal_param_list(&s.params))
                .join_opt_with_break(s.opcode.as_ref(), "opcode ", expr)
                .join_opt_with_break(s.priority.as_ref(), "priority ", expr)
                .join_opt_with_break(s.queue_full.as_ref(), "", |q| queue_full(&q.kind))
        }
        ComponentMember::SpecContainer(s) => {
            lines(&format!("product container {}", ident(&s.name.data)))
                .join_opt(s.id.as_ref(), " id ", expr)
                .join_opt(s.default_priority.as_ref(), " default priority ", expr)
        }
        ComponentMember::SpecEvent(s) => spec_event(s),
        ComponentMember::SpecInclude(s) => spec_include(s),
        ComponentMember::SpecInternalPort(s) => {
            lines(&format!("internal port {}", ident(&s.name.data)))
                .join("", formal_param_list(&s.params))
                .join_opt_with_break(s.priority.as_ref(), "priority ", expr)
                .join_opt_with_break(s.queue_full.as_ref(), "", queue_full)
        }
        ComponentMember::SpecParam(s) => {
            let external = if s.is_external { "external " } else { "" };
            lines(&format!("{external}param {}", ident(&s.name.data)))
                .join(": ", type_name(&s.type_name))
                .join_opt(s.default.as_ref(), " default ", expr)
                .join_opt(s.id.as_ref(), " id ", expr)
                .join_opt_with_break(s.set_opcode.as_ref(), "set opcode ", expr)
                .join_opt_with_break(s.save_opcode.as_ref(), "save opcode ", expr)
        }
        ComponentMember::SpecPortInstance(s) => spec_port_instance(s),
        ComponentMember::SpecPortMatching(s) => {
            lines(&format!("match {} with {}", s.port1.data, s.port2.data))
        }
        ComponentMember::SpecRecord(s) => {
            let mut record_type = type_name(&s.record_type);
            if s.is_array {
                record_type = record_type.add_suffix(" array");
            }
            lines(&format!("product record {}", ident(&s.name.data)))
                .join(": ", record_type)
                .join_opt(s.id.as_ref(), " id ", expr)
        }
        ComponentMember::SpecStateMachineInstance(s) => {
            lines(&format!("state machine instance {}", ident(&s.name.data)))
                .join(": ", qual_ident(&s.state_machine))
                .join_opt_with_break(s.priority.as_ref(), "priority ", expr)
                .join_opt_with_break(s.queue_full.as_ref(), "", queue_full)
        }
        ComponentMember::SpecTlmChannel(s) => spec_tlm_channel(s),
        ComponentMember::SpecInterfaceImport(s) => spec_interface_import(s),
    };
    annotate(member, body)
}

fn spec_event(s: &SpecEvent) -> Vec<Line> {
    let throttle = |t: &EventThrottle| {
        Line::add_prefix("throttle ", expr(&t.count)).join_opt(t.every.as_ref(), " every ", expr)
    };
    lines(&format!("event {}", ident(&s.name.data)))
        .join("", formal_param_list(&s.params))
        .join_with_break("severity ", lines(&s.severity.to_string()))
        .join_opt_with_break(s.id.as_ref(), "id ", expr)
        .join_with_break("format ", lit_string(&s.format))
        .join_opt_with_break(s.throttle.as_ref(), "", throttle)
}

fn spec_include(s: &SpecInclude) -> Vec<Line> {
    lines("include").join(" ", lit_string(&s.file))
}

fn spec_interface_import(s: &SpecInterfaceImport) -> Vec<Line> {
    Line::add_prefix("import ", qual_ident(&s.interface))
}

fn spec_port_instance(s: &SpecPortInstance) -> Vec<Line> {
    let queue_full = |q: &QueueFullSpecifier| queue_full(&q.kind);
    match s {
        SpecPortInstance::General(i) => {
            let port = match &i.port {
                Some(qid) => qual_ident(qid),
                None => lines("serial"),
            };
            lines(&format!("{} port {}:", i.kind, ident(&i.name.data)))
                .join_opt(i.size.as_ref(), " ", bracket_expr)
                .join(" ", port)
                .join_opt_with_break(i.priority.as_ref(), "priority ", expr)
                .join_opt_with_break(i.queue_full.as_ref(), "", queue_full)
        }
        SpecPortInstance::Special(i) => {
            let input_kind = match &i.input_kind {
                Some(kind) => format!("{kind} "),
                None => String::new(),
            };
            lines(&format!(
                "{input_kind}{} port {}",
                i.kind,
                ident(&i.name.data)
            ))
            .join_opt_with_break(i.priority.as_ref(), "priority ", expr)
            .join_opt_with_break(i.queue_full.as_ref(), "", queue_full)
        }
    }
}

fn spec_tlm_channel(s: &SpecTlmChannel) -> Vec<Line> {
    let limit = |l: &TlmChannelLimit| lines(&l.kind.to_string()).join(" ", expr(&l.value));
    let limit_seq =
        |ls: &Vec<TlmChannelLimit>| add_braces(ls.iter().flat_map(limit).collect::<Vec<_>>());
    let opt_list = |ls| Some(ls).filter(|ls: &&Vec<TlmChannelLimit>| !ls.is_empty());
    lines(&format!("telemetry {}", ident(&s.name.data)))
        .join(": ", type_name(&s.type_name))
        .join_opt(s.id.as_ref(), " id ", expr)
        .join_opt(s.update.as_ref(), " update ", |u| lines(&u.to_string()))
        .join_opt_with_break(s.format.as_ref(), "format ", lit_string)
        .join_opt_with_break(opt_list(&s.low), "low ", limit_seq)
        .join_opt_with_break(opt_list(&s.high), "high ", limit_seq)
}

fn def_state_machine(d: &DefStateMachine) -> Vec<Line> {
    let name = ident(&d.name.data);
    let Some(members) = &d.members else {
        return vec![line(format!("state machine {name}"))];
    };
    // Leave out the state enum added during syntax expansion
    let members: Vec<&StateMachineMember> = members
        .iter()
        .filter(|m| !matches!(m, StateMachineMember::DefEnum(e) if is_state_enum(e)))
        .collect();
    block(
        vec![line(format!("state machine {name} {{"))],
        |m: &&StateMachineMember| state_machine_member(m),
        &members,
    )
}

fn state_machine_member(member: &StateMachineMember) -> Vec<Line> {
    let typed = |keyword: &str, name: &Name, tn: &Option<TypeName>| {
        lines(&format!("{keyword} {}", ident(&name.data))).join_opt(tn.as_ref(), ": ", type_name)
    };
    let body = match member {
        StateMachineMember::DefAbsType(d) => def_abs_type(d),
        StateMachineMember::DefAliasType(d) => def_alias_type(d),
        StateMachineMember::DefArray(d) => def_array(d),
        StateMachineMember::DefVector(d) => def_vector(d),
        StateMachineMember::DefAction(d) => typed("action", &d.name, &d.type_name),
        StateMachineMember::DefChoice(d) => def_choice(d),
        StateMachineMember::DefConstant(d) => def_constant(d),
        StateMachineMember::DefEnum(d) => def_enum(d),
        StateMachineMember::DefGuard(d) => typed("guard", &d.name, &d.type_name),
        StateMachineMember::DefSignal(d) => typed("signal", &d.name, &d.type_name),
        StateMachineMember::DefState(d) => def_state(d),
        StateMachineMember::DefStruct(d) => def_struct(d),
        StateMachineMember::SpecInclude(s) => spec_include(s),
        StateMachineMember::SpecInitialTransition(s) => spec_initial_transition(s),
    };
    annotate(member, body)
}

fn def_choice(d: &DefChoice) -> Vec<Line> {
    let if_transition =
        lines(&format!("if {}", d.guard.data)).join(" ", transition_expr(&d.if_transition));
    concat([
        lines(&format!("choice {} {{", ident(&d.name.data))),
        indented(if_transition)
            .join_with_break("", lines("else"))
            .join(" ", transition_expr(&d.else_transition)),
        lines("}"),
    ])
}

fn def_state(d: &DefState) -> Vec<Line> {
    let name = ident(&d.name.data);
    if d.members.is_empty() {
        return lines(&format!("state {name}"));
    }
    block(
        vec![line(format!("state {name} {{"))],
        state_member,
        &d.members,
    )
}

fn spec_initial_transition(s: &SpecInitialTransition) -> Vec<Line> {
    lines("initial ").join("", transition_expr(&s.transition))
}

fn state_member(member: &StateMember) -> Vec<Line> {
    fpp_core::stack::grow(|| {
        let body = match member {
            StateMember::DefChoice(d) => def_choice(d),
            StateMember::DefState(d) => def_state(d),
            StateMember::SpecInclude(s) => spec_include(s),
            StateMember::SpecInitialTransition(s) => spec_initial_transition(s),
            StateMember::SpecStateEntry(s) => lines("entry ").join("", do_expr(&s.actions)),
            StateMember::SpecStateExit(s) => lines("exit ").join("", do_expr(&s.actions)),
            StateMember::SpecStateTransition(s) => lines(&format!("on {}", ident(&s.signal.data)))
                .join_opt(s.guard.as_ref(), " if ", |g| ident_as_lines(&g.data))
                .join(" ", transition_or_do(&s.transition_or_do)),
        };
        annotate(member, body)
    })
}

fn def_topology(d: &DefTopology) -> Vec<Line> {
    let topology = if d.is_deployment {
        "deployment topology"
    } else {
        "topology"
    };
    let name = ident(&d.name.data);
    let heading = if d.implements.is_empty() {
        lines(&format!("{topology} {name} {{"))
    } else {
        concat([
            lines(&format!("{topology} {name} implements"))
                .join_with_break("", d.implements.iter().flat_map(qual_ident).collect()),
            lines("{"),
        ])
    };
    block(heading, topology_member, &d.members)
}

/// Writes a topology member as lines.
pub fn topology_member(member: &TopologyMember) -> Vec<Line> {
    let body = match member {
        TopologyMember::SpecInstance(s) => lines("instance ").join("", qual_ident(&s.instance)),
        TopologyMember::SpecDirectConnectionGraph(g) => {
            lines(&format!("connections {}", ident(&g.name.data))).join_no_indent(
                " ",
                add_braces(
                    g.connections
                        .iter()
                        .flat_map(|c| annotate(c, connection(c)))
                        .collect(),
                ),
            )
        }
        TopologyMember::SpecPatternConnectionGraph(g) => Line::add_prefix(
            &format!("{} connections instance ", g.kind),
            qual_ident(&g.source).join_no_indent(
                " ",
                add_braces_if_nonempty(g.targets.iter().flat_map(qual_ident).collect()),
            ),
        ),
        TopologyMember::SpecInclude(s) => spec_include(s),
        TopologyMember::SpecTopPort(s) => lines(&format!("port {} = ", ident(&s.name.data)))
            .join("", port_instance_id(&s.underlying_port)),
        TopologyMember::SpecTlmPacketSet(s) => spec_tlm_packet_set(s),
    };
    annotate(member, body)
}

fn connection(c: &Connection) -> Vec<Line> {
    lines(if c.is_unmatched { "unmatched " } else { "" })
        .join("", port_instance_id(&c.from_port))
        .join_opt(c.from_index.as_ref(), "", bracket_expr)
        .join(" -> ", port_instance_id(&c.to_port))
        .join_opt(c.to_index.as_ref(), "", bracket_expr)
}

fn spec_tlm_packet_set(s: &SpecTlmPacketSet) -> Vec<Line> {
    let member = |m: &TlmPacketSetMember| {
        let body = match m {
            TlmPacketSetMember::SpecInclude(s) => spec_include(s),
            TlmPacketSetMember::SpecTlmPacket(p) => {
                lines(&format!("packet {}", ident(&p.name.data)))
                    .join_opt(p.id.as_ref(), " id ", expr)
                    .join(" group ", expr(&p.group))
                    .join_no_indent(
                        " ",
                        add_braces(p.members.iter().flat_map(tlm_packet_member).collect()),
                    )
            }
        };
        annotate(m, body)
    };
    let members = concat([
        vec![Line::blank()],
        Line::blank_separated(member, &s.members),
        vec![Line::blank()],
    ]);
    lines(&format!("telemetry packets {}", ident(&s.name.data)))
        .join_no_indent(" ", add_braces(members))
        .join_no_indent(
            " omit ",
            add_braces_if_nonempty(s.omitted.iter().flat_map(tlm_channel_id).collect()),
        )
}

fn tlm_packet_member(member: &TlmPacketMember) -> Vec<Line> {
    match member {
        TlmPacketMember::SpecInclude(s) => spec_include(s),
        TlmPacketMember::TlmChannelIdentifier(t) => tlm_channel_id(t),
    }
}
