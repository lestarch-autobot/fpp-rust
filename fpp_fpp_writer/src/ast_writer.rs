//! Writes an AST as indented text (`fpp-syntax --ast`).
//!
//! Ports `codegen/AstWriter.scala` of the Scala implementation: one function
//! per AST node kind, each returning the lines of that node, with the
//! children indented one level under a heading line.

use fpp_ast::*;
use fpp_codegen::{IndentMode, Line, indent_in, line, lines, lines_opt};
use fpp_core::Annotated;

/// The lines of the AST of a translation unit.
pub fn trans_unit(tu: &TransUnit) -> Vec<Line> {
    tu.0.iter().flat_map(module_member).collect()
}

/// A heading line followed by its children, indented one level.
fn node(heading: &str, children: Vec<Line>) -> Vec<Line> {
    let mut out = lines(heading);
    out.extend(children.into_iter().map(indent_in));
    out
}

/// Concatenate lists of lines.
fn concat<const N: usize>(lists: [Vec<Line>; N]) -> Vec<Line> {
    lists.into_iter().flatten().collect()
}

/// Put `prefix` and a space before the first line and line the others up
/// after it.
fn add_prefix(prefix: &str, body: Vec<Line>) -> Vec<Line> {
    Line::join_lists(IndentMode::Indent, lines(prefix), " ", body)
}

/// As [`add_prefix`], leaving the indentation of the other lines alone.
fn add_prefix_no_indent(prefix: &str, body: Vec<Line>) -> Vec<Line> {
    Line::join_lists(IndentMode::NoIndent, lines(prefix), " ", body)
}

/// Lines of a node between the lines of its annotations.
fn annotate(annotated: &impl AstNode, body: Vec<Line>) -> Vec<Line> {
    let id = annotated.id();
    let pre = id
        .pre_annotation()
        .into_iter()
        .map(|s| line(format!("@ {s}")));
    let post = id
        .post_annotation()
        .into_iter()
        .map(|s| line(format!("@< {s}")));
    pre.chain(body).chain(post).collect()
}

fn with_dictionary(heading: &str, is_dictionary_def: bool) -> String {
    if is_dictionary_def {
        format!("dictionary {heading}")
    } else {
        heading.to_string()
    }
}

fn ident(name: &str) -> Vec<Line> {
    lines(&format!("ident {name}"))
}

fn qual_ident(qid: &QualIdent) -> Vec<Line> {
    lines(&format!("qual ident {qid}"))
}

fn dotted(qualifier: &QualIdent, name: &Ident) -> Vec<Line> {
    lines(&format!("qual ident {qualifier}.{}", name.data))
}

fn port_instance_identifier(pii: &PortInstanceIdentifier) -> Vec<Line> {
    dotted(&pii.interface_instance, &pii.port_name)
}

fn tlm_channel_identifier(tci: &TlmChannelIdentifier) -> Vec<Line> {
    dotted(&tci.component_instance, &tci.channel_name)
}

/// The lines of a string, as Scala's `split('\n')` produces them: trailing
/// empty lines are dropped, and the empty string is one empty line.
fn string(s: &str) -> Vec<Line> {
    if s.is_empty() {
        return vec![Line::blank()];
    }
    let mut out: Vec<Line> = s.split('\n').map(line).collect();
    while out.last().is_some_and(|l| l.string.is_empty()) {
        out.pop();
    }
    out
}

fn file_string(s: &str) -> Vec<Line> {
    lines(&format!("file {s}"))
}

fn queue_full(qf: &QueueFull) -> Vec<Line> {
    lines(&format!("queue full {qf}"))
}

fn opt_expr(prefix: &str, e: &Option<Expr>) -> Vec<Line> {
    lines_opt(|e| add_prefix(prefix, expr(e)), e.as_ref())
}

fn opt_format(format: &Option<LitString>) -> Vec<Line> {
    lines_opt(|f| add_prefix("format", string(&f.data)), format.as_ref())
}

fn opt_type_name(tn: &Option<TypeName>) -> Vec<Line> {
    lines_opt(type_name, tn.as_ref())
}

fn action_list(actions: &[Ident]) -> Vec<Line> {
    actions
        .iter()
        .map(|a| line(format!("action ident {}", a.data)))
        .collect()
}

fn opt_action_list(actions: &Option<DoExpr>) -> Vec<Line> {
    lines_opt(|d| action_list(&d.actions), actions.as_ref())
}

fn transition_expr(t: &TransitionExpr) -> Vec<Line> {
    concat([
        opt_action_list(&t.actions),
        add_prefix("target", qual_ident(&t.target)),
    ])
}

fn transition_or_do(tod: &TransitionOrDo) -> Vec<Line> {
    match tod {
        TransitionOrDo::Transition(t) => transition_expr(t),
        TransitionOrDo::Do(d) => action_list(&d.actions),
    }
}

fn type_name(tn: &TypeName) -> Vec<Line> {
    match &tn.kind {
        TypeNameKind::Bool => lines("type name bool"),
        TypeNameKind::Floating(kind) => lines(&format!("type name {kind}")),
        TypeNameKind::Integer(kind) => lines(&format!("type name {kind}")),
        TypeNameKind::QualIdent(qid) => add_prefix("type name", qual_ident(qid)),
        TypeNameKind::Range {
            type_name: base,
            lower_kind,
            lower,
            upper,
            upper_kind,
        } => {
            let bound = |position: &str, kind: &RangeBoundKind, value: &Option<Expr>| {
                let prefix = format!("{kind} {position} bound");
                match value {
                    Some(e) => add_prefix(&prefix, expr(e)),
                    None => lines(&format!("{prefix} --")),
                }
            };
            node(
                "type name range",
                concat([
                    type_name(base),
                    bound("lower", lower_kind, lower),
                    bound("upper", upper_kind, upper),
                ]),
            )
        }
        TypeNameKind::String(size) => node("type name string", opt_expr("size", size)),
    }
}

fn expr(e: &Expr) -> Vec<Line> {
    fpp_core::stack::grow(|| match &e.kind {
        ExprKind::Array(elts) => node("expr array", elts.iter().flat_map(expr).collect()),
        ExprKind::Vector(elts) => node("expr vector", elts.iter().flat_map(expr).collect()),
        ExprKind::ArraySubscript { e1, e2 } => {
            node("expr array subscript", concat([expr(e1), expr(e2)]))
        }
        ExprKind::Binop { left, op, right } => node(
            "expr binop",
            concat([expr(left), lines(&format!("binop {op}")), expr(right)]),
        ),
        ExprKind::Dot { e, id } => node("expr dot", concat([expr(e), ident(&id.data)])),
        ExprKind::Ident { value, is_absolute } => {
            let dot = if *is_absolute { "." } else { "" };
            ident(&format!("{dot}{value}"))
        }
        ExprKind::LiteralBool(value) => lines(&format!("literal bool {value}")),
        ExprKind::LiteralFloat(value) => lines(&format!("literal float {value}")),
        ExprKind::LiteralInt(value) => lines(&format!("literal int {value}")),
        ExprKind::LiteralString(value) => add_prefix("literal string", string(value)),
        ExprKind::Paren(e) => node("expr paren", expr(e)),
        ExprKind::SizeOf(tn) => node("expr sizeof", type_name(tn)),
        ExprKind::Struct(members) => node(
            "expr struct",
            members.iter().flat_map(struct_member).collect(),
        ),
        ExprKind::Unop { op, e } => {
            node("expr unop", concat([lines(&format!("unop {op}")), expr(e)]))
        }
    })
}

fn struct_member(sm: &StructExprMember) -> Vec<Line> {
    node(
        "struct member",
        concat([ident(&sm.name.data), expr(&sm.value)]),
    )
}

fn formal_param_list(params: &[FormalParam]) -> Vec<Line> {
    params.iter().flat_map(formal_param).collect()
}

fn formal_param(fp: &FormalParam) -> Vec<Line> {
    let kind = match fp.kind {
        FormalParamKind::Ref => "kind ref",
        FormalParamKind::Value => "kind value",
    };
    let body = node(
        "formal param",
        concat([lines(kind), ident(&fp.name.data), type_name(&fp.type_name)]),
    );
    annotate(fp, body)
}

fn template_param(tp: &TemplateParam) -> Vec<Line> {
    let body = match tp {
        TemplateParam::Constant(p) => node(
            "constant template param",
            concat([ident(&p.name.data), type_name(&p.type_name)]),
        ),
        TemplateParam::Type(p) => node("type template param", ident(&p.name.data)),
        TemplateParam::Interface(p) => node(
            "instance template param",
            concat([ident(&p.name.data), qual_ident(&p.interface)]),
        ),
    };
    annotate(tp, body)
}

fn template_arg(arg: &TemplateArg) -> Vec<Line> {
    match &arg.kind {
        TemplateArgKind::Constant(e) => node("constant template arg", expr(e)),
        TemplateArgKind::Type(tn) => node("type template arg", type_name(tn)),
        TemplateArgKind::Interface(qid) => node("instance template arg", qual_ident(qid)),
    }
}

fn module_members(members: &[ModuleMember]) -> Vec<Line> {
    members.iter().flat_map(module_member).collect()
}

fn module_member(member: &ModuleMember) -> Vec<Line> {
    fpp_core::stack::grow(|| {
        let body = match member {
            ModuleMember::DefAbsType(d) => def_abs_type(d),
            ModuleMember::DefAliasType(d) => def_alias_type(d),
            ModuleMember::DefArray(d) => def_array(d),
            ModuleMember::DefVector(d) => def_vector(d),
            ModuleMember::DefComponent(d) => def_component(d),
            ModuleMember::DefComponentInstance(d) => def_component_instance(d),
            ModuleMember::DefConstant(d) => def_constant(d),
            ModuleMember::DefEnum(d) => def_enum(d),
            ModuleMember::DefInterface(d) => def_interface(d),
            ModuleMember::DefModule(d) => node(
                "def module",
                concat([ident(&d.name.data), module_members(&d.members)]),
            ),
            ModuleMember::DefModuleTemplate(d) => node(
                "def module template",
                concat([
                    ident(&d.name.data),
                    d.params.iter().flat_map(template_param).collect(),
                    module_members(&d.members),
                ]),
            ),
            ModuleMember::DefPort(d) => node(
                "def port",
                concat([
                    ident(&d.name.data),
                    formal_param_list(&d.params),
                    lines_opt(
                        |t| add_prefix("return", type_name(t)),
                        d.return_type.as_ref(),
                    ),
                ]),
            ),
            ModuleMember::DefStateMachine(d) => def_state_machine(d),
            ModuleMember::DefStruct(d) => def_struct(d),
            ModuleMember::DefSystem(d) => node(
                "def system",
                concat([ident(&d.name.data), qual_ident(&d.topology)]),
            ),
            ModuleMember::DefTopology(d) => def_topology(d),
            ModuleMember::SpecInclude(s) => spec_include(s),
            ModuleMember::SpecLoc(s) => node(
                "spec loc",
                concat([
                    lines(&format!("kind {}", s.kind)),
                    add_prefix("symbol", qual_ident(&s.symbol)),
                    file_string(&s.file.data),
                ]),
            ),
            ModuleMember::SpecTemplateExpand(s) => node(
                "expand",
                concat([
                    qual_ident(&s.template),
                    s.args.iter().flat_map(template_arg).collect(),
                    module_members(s.members.as_deref().unwrap_or_default()),
                ]),
            ),
        };
        annotate(member, body)
    })
}

fn def_abs_type(d: &DefAbsType) -> Vec<Line> {
    node("def abs type", ident(&d.name.data))
}

fn def_alias_type(d: &DefAliasType) -> Vec<Line> {
    node(
        &with_dictionary("def alias type", d.is_dictionary_def),
        concat([ident(&d.name.data), type_name(&d.type_name)]),
    )
}

fn def_array(d: &DefArray) -> Vec<Line> {
    node(
        &with_dictionary("def array", d.is_dictionary_def),
        concat([
            ident(&d.name.data),
            add_prefix("size", expr(&d.size)),
            type_name(&d.elt_type),
            opt_expr("default", &d.default),
            opt_format(&d.format),
        ]),
    )
}

fn def_vector(d: &DefVector) -> Vec<Line> {
    node(
        &with_dictionary("def vector", d.is_dictionary_def),
        concat([
            ident(&d.name.data),
            add_prefix("size", expr(&d.size)),
            (d.length_rep_type.as_ref())
                .map(|t| add_prefix("length representation type", type_name(t)))
                .unwrap_or_default(),
            type_name(&d.elt_type),
            opt_expr("default", &d.default),
            opt_format(&d.format),
        ]),
    )
}

fn def_constant(d: &DefConstant) -> Vec<Line> {
    node(
        &with_dictionary("def constant", d.is_dictionary_def),
        concat([ident(&d.name.data), expr(&d.value)]),
    )
}

fn def_enum(d: &DefEnum) -> Vec<Line> {
    let constant = |c: &DefEnumConstant| {
        let value = lines_opt(expr, c.value.as_ref());
        annotate(
            c,
            node("def enum constant", concat([ident(&c.name.data), value])),
        )
    };
    node(
        &with_dictionary("def enum", d.is_dictionary_def),
        concat([
            ident(&d.name.data),
            opt_type_name(&d.type_name),
            d.constants.iter().flat_map(constant).collect(),
            opt_expr("default", &d.default),
        ]),
    )
}

fn def_struct(d: &DefStruct) -> Vec<Line> {
    let member = |m: &StructTypeMember| {
        let body = node(
            "struct type member",
            concat([
                ident(&m.name.data),
                opt_expr("array size", &m.size),
                type_name(&m.type_name),
                opt_format(&m.format),
            ]),
        );
        annotate(m, body)
    };
    node(
        &with_dictionary("def struct", d.is_dictionary_def),
        concat([
            ident(&d.name.data),
            d.members.iter().flat_map(member).collect(),
            lines_opt(expr, d.default.as_ref()),
        ]),
    )
}

fn def_component(d: &DefComponent) -> Vec<Line> {
    node(
        "def component",
        concat([
            lines(&format!("kind {}", d.kind)),
            ident(&d.name.data),
            d.members.iter().flat_map(component_member).collect(),
        ]),
    )
}

fn def_interface(d: &DefInterface) -> Vec<Line> {
    let member = |m: &InterfaceMember| {
        let body = match m {
            InterfaceMember::SpecPortInstance(s) => spec_port_instance(s),
            InterfaceMember::SpecInterfaceImport(s) => spec_interface_import(s),
        };
        annotate(m, body)
    };
    node(
        "def interface",
        concat([
            ident(&d.name.data),
            d.members.iter().flat_map(member).collect(),
        ]),
    )
}

fn def_component_instance(d: &DefComponentInstance) -> Vec<Line> {
    let init = |s: &SpecInit| {
        let body = node(
            "spec init",
            concat([
                add_prefix("phase", expr(&s.phase)),
                add_prefix("code", string(&s.code.data)),
            ]),
        );
        annotate(s, body)
    };
    node(
        "def component instance",
        concat([
            ident(&d.name.data),
            add_prefix("component", qual_ident(&d.component)),
            add_prefix("base id", expr(&d.base_id)),
            lines_opt(
                |t| add_prefix("type", string(&t.data)),
                d.impl_type.as_ref(),
            ),
            lines_opt(|f| file_string(&f.data), d.file.as_ref()),
            opt_expr("queue size", &d.queue_size),
            opt_expr("stack size", &d.stack_size),
            opt_expr("priority", &d.priority),
            opt_expr("cpu", &d.cpu),
            d.init_specs.iter().flat_map(init).collect(),
        ]),
    )
}

fn component_member(member: &ComponentMember) -> Vec<Line> {
    let body = match member {
        ComponentMember::DefAbsType(d) => def_abs_type(d),
        ComponentMember::DefAliasType(d) => def_alias_type(d),
        ComponentMember::DefArray(d) => def_array(d),
        ComponentMember::DefVector(d) => def_vector(d),
        ComponentMember::DefConstant(d) => def_constant(d),
        ComponentMember::DefEnum(d) => def_enum(d),
        ComponentMember::DefStateMachine(d) => def_state_machine(d),
        ComponentMember::DefStruct(d) => def_struct(d),
        ComponentMember::SpecCommand(s) => node(
            "spec command",
            concat([
                lines(&format!("kind {}", s.kind)),
                add_prefix("name", ident(&s.name.data)),
                formal_param_list(&s.params),
                opt_expr("opcode", &s.opcode),
                opt_expr("priority", &s.priority),
                lines_opt(|q| queue_full(&q.kind), s.queue_full.as_ref()),
            ]),
        ),
        ComponentMember::SpecContainer(s) => node(
            "spec container",
            concat([
                ident(&s.name.data),
                opt_expr("id", &s.id),
                opt_expr("default priority", &s.default_priority),
            ]),
        ),
        ComponentMember::SpecEvent(s) => spec_event(s),
        ComponentMember::SpecInclude(s) => spec_include(s),
        ComponentMember::SpecInternalPort(s) => node(
            "spec internal port",
            concat([
                ident(&s.name.data),
                formal_param_list(&s.params),
                opt_expr("priority", &s.priority),
                lines_opt(queue_full, s.queue_full.as_ref()),
            ]),
        ),
        ComponentMember::SpecParam(s) => node(
            if s.is_external {
                "external spec param"
            } else {
                "spec param"
            },
            concat([
                ident(&s.name.data),
                type_name(&s.type_name),
                opt_expr("default", &s.default),
                opt_expr("id", &s.id),
                opt_expr("set opcode", &s.set_opcode),
                opt_expr("save opcode", &s.save_opcode),
            ]),
        ),
        ComponentMember::SpecPortInstance(s) => spec_port_instance(s),
        ComponentMember::SpecPortMatching(s) => node(
            "spec port matching",
            concat([ident(&s.port1.data), ident(&s.port2.data)]),
        ),
        ComponentMember::SpecRecord(s) => {
            let mut record_type = type_name(&s.record_type);
            if s.is_array {
                record_type =
                    Line::join_lists(IndentMode::Indent, record_type, " ", lines("array"));
            }
            node(
                "spec record",
                concat([ident(&s.name.data), record_type, opt_expr("id", &s.id)]),
            )
        }
        ComponentMember::SpecStateMachineInstance(s) => node(
            "spec state machine instance",
            concat([
                ident(&s.name.data),
                add_prefix("state machine", qual_ident(&s.state_machine)),
                opt_expr("priority", &s.priority),
                lines_opt(queue_full, s.queue_full.as_ref()),
            ]),
        ),
        ComponentMember::SpecTlmChannel(s) => spec_tlm_channel(s),
        ComponentMember::SpecInterfaceImport(s) => spec_interface_import(s),
    };
    annotate(member, body)
}

fn spec_event(s: &SpecEvent) -> Vec<Line> {
    let throttle = |t: &EventThrottle| {
        concat([
            add_prefix("throttle", expr(&t.count)),
            opt_expr("every", &t.every),
        ])
    };
    node(
        "spec event",
        concat([
            ident(&s.name.data),
            formal_param_list(&s.params),
            lines(&format!("severity {}", s.severity)),
            opt_expr("id", &s.id),
            add_prefix("format", string(&s.format.data)),
            lines_opt(throttle, s.throttle.as_ref()),
        ]),
    )
}

fn spec_include(s: &SpecInclude) -> Vec<Line> {
    node("spec include", file_string(&s.file.data))
}

fn spec_interface_import(s: &SpecInterfaceImport) -> Vec<Line> {
    node("spec interface import", qual_ident(&s.interface))
}

fn spec_port_instance(s: &SpecPortInstance) -> Vec<Line> {
    let queue_full =
        |q: &Option<QueueFullSpecifier>| lines_opt(|q| queue_full(&q.kind), q.as_ref());
    match s {
        SpecPortInstance::General(i) => node(
            "spec port instance general",
            concat([
                lines(&format!("kind {}", i.kind)),
                ident(&i.name.data),
                opt_expr("array size", &i.size),
                lines_opt(|p| add_prefix("port type", qual_ident(p)), i.port.as_ref()),
                opt_expr("priority", &i.priority),
                queue_full(&i.queue_full),
            ]),
        ),
        SpecPortInstance::Special(i) => node(
            "spec port instance special",
            concat([
                lines_opt(
                    |k| add_prefix("input kind", string(&k.to_string())),
                    i.input_kind.as_ref(),
                ),
                lines(&format!("kind {}", i.kind)),
                ident(&i.name.data),
                opt_expr("priority", &i.priority),
                queue_full(&i.queue_full),
            ]),
        ),
    }
}

fn spec_tlm_channel(s: &SpecTlmChannel) -> Vec<Line> {
    let limits = |name: &str, limits: &[TlmChannelLimit]| -> Vec<Line> {
        limits
            .iter()
            .flat_map(|l| {
                let limit = node(
                    "limit",
                    concat([lines(&l.kind.to_string()), expr(&l.value)]),
                );
                add_prefix_no_indent(name, limit)
            })
            .collect()
    };
    node(
        "spec tlm channel",
        concat([
            ident(&s.name.data),
            type_name(&s.type_name),
            opt_expr("id", &s.id),
            lines_opt(|u| lines(&format!("update {u}")), s.update.as_ref()),
            opt_format(&s.format),
            limits("low", &s.low),
            limits("high", &s.high),
        ]),
    )
}

fn def_state_machine(d: &DefStateMachine) -> Vec<Line> {
    let members = d.members.as_deref().unwrap_or_default();
    node(
        "def state machine",
        concat([
            ident(&d.name.data),
            members.iter().flat_map(state_machine_member).collect(),
        ]),
    )
}

fn state_machine_member(member: &StateMachineMember) -> Vec<Line> {
    let typed = |heading: &str, name: &Name, tn: &Option<TypeName>| {
        node(heading, concat([ident(&name.data), opt_type_name(tn)]))
    };
    let body = match member {
        StateMachineMember::DefAbsType(d) => def_abs_type(d),
        StateMachineMember::DefAliasType(d) => def_alias_type(d),
        StateMachineMember::DefArray(d) => def_array(d),
        StateMachineMember::DefVector(d) => def_vector(d),
        StateMachineMember::DefAction(d) => typed("def action", &d.name, &d.type_name),
        StateMachineMember::DefChoice(d) => def_choice(d),
        StateMachineMember::DefConstant(d) => def_constant(d),
        StateMachineMember::DefEnum(d) => def_enum(d),
        StateMachineMember::DefGuard(d) => typed("def guard", &d.name, &d.type_name),
        StateMachineMember::DefSignal(d) => typed("def signal", &d.name, &d.type_name),
        StateMachineMember::DefState(d) => def_state(d),
        StateMachineMember::DefStruct(d) => def_struct(d),
        StateMachineMember::SpecInclude(s) => spec_include(s),
        StateMachineMember::SpecInitialTransition(s) => spec_initial_transition(s),
    };
    annotate(member, body)
}

fn def_choice(d: &DefChoice) -> Vec<Line> {
    node(
        "def choice",
        concat([
            ident(&d.name.data),
            add_prefix("guard", ident(&d.guard.data)),
            transition_expr(&d.if_transition),
            transition_expr(&d.else_transition),
        ]),
    )
}

fn def_state(d: &DefState) -> Vec<Line> {
    node(
        "def state",
        concat([
            ident(&d.name.data),
            d.members.iter().flat_map(state_member).collect(),
        ]),
    )
}

fn spec_initial_transition(s: &SpecInitialTransition) -> Vec<Line> {
    node("spec initial", transition_expr(&s.transition))
}

fn state_member(member: &StateMember) -> Vec<Line> {
    fpp_core::stack::grow(|| {
        let body = match member {
            StateMember::DefChoice(d) => def_choice(d),
            StateMember::DefState(d) => def_state(d),
            StateMember::SpecInclude(s) => spec_include(s),
            StateMember::SpecInitialTransition(s) => spec_initial_transition(s),
            StateMember::SpecStateEntry(s) => {
                node("spec state entry", action_list(&s.actions.actions))
            }
            StateMember::SpecStateExit(s) => {
                node("spec state exit", action_list(&s.actions.actions))
            }
            StateMember::SpecStateTransition(s) => node(
                "spec state transition",
                concat([
                    add_prefix("signal", ident(&s.signal.data)),
                    lines_opt(|g| add_prefix("guard", ident(&g.data)), s.guard.as_ref()),
                    transition_or_do(&s.transition_or_do),
                ]),
            ),
        };
        annotate(member, body)
    })
}

fn def_topology(d: &DefTopology) -> Vec<Line> {
    let heading = if d.is_deployment {
        "def deployment topology"
    } else {
        "def topology"
    };
    let implements = if d.implements.is_empty() {
        vec![]
    } else {
        node(
            "implements",
            d.implements.iter().flat_map(qual_ident).collect(),
        )
    };
    node(
        heading,
        concat([
            ident(&d.name.data),
            implements,
            d.members.iter().flat_map(topology_member).collect(),
        ]),
    )
}

fn topology_member(member: &TopologyMember) -> Vec<Line> {
    let body = match member {
        TopologyMember::SpecInstance(s) => node("spec interface instance", qual_ident(&s.instance)),
        TopologyMember::SpecDirectConnectionGraph(g) => node(
            "spec connection graph direct",
            concat([
                ident(&g.name.data),
                g.connections
                    .iter()
                    .flat_map(|c| annotate(c, connection(c)))
                    .collect(),
            ]),
        ),
        TopologyMember::SpecPatternConnectionGraph(g) => node(
            "spec connection graph pattern",
            concat([
                lines(&format!("kind {}", g.kind)),
                add_prefix("source", qual_ident(&g.source)),
                g.targets
                    .iter()
                    .flat_map(|t| add_prefix("target", qual_ident(t)))
                    .collect(),
            ]),
        ),
        TopologyMember::SpecInclude(s) => spec_include(s),
        TopologyMember::SpecTopPort(s) => node(
            "spec top port",
            concat([
                ident(&s.name.data),
                port_instance_identifier(&s.underlying_port),
            ]),
        ),
        TopologyMember::SpecTlmPacketSet(s) => spec_tlm_packet_set(s),
    };
    annotate(member, body)
}

fn connection(c: &Connection) -> Vec<Line> {
    node(
        if c.is_unmatched {
            "unmatched connection"
        } else {
            "connection"
        },
        concat([
            add_prefix("from port", port_instance_identifier(&c.from_port)),
            opt_expr("index", &c.from_index),
            add_prefix("to port", port_instance_identifier(&c.to_port)),
            opt_expr("index", &c.to_index),
        ]),
    )
}

fn spec_tlm_packet_set(s: &SpecTlmPacketSet) -> Vec<Line> {
    let member = |m: &TlmPacketSetMember| {
        let body = match m {
            TlmPacketSetMember::SpecInclude(s) => spec_include(s),
            TlmPacketSetMember::SpecTlmPacket(p) => node(
                "spec tlm packet",
                concat([
                    ident(&p.name.data),
                    opt_expr("id", &p.id),
                    add_prefix("group", expr(&p.group)),
                    p.members.iter().flat_map(tlm_packet_member).collect(),
                ]),
            ),
        };
        annotate(m, body)
    };
    node(
        "spec tlm packet set",
        concat([
            ident(&s.name.data),
            node("members", s.members.iter().flat_map(member).collect()),
            node(
                "omitted",
                s.omitted.iter().flat_map(tlm_channel_identifier).collect(),
            ),
        ]),
    )
}

fn tlm_packet_member(member: &TlmPacketMember) -> Vec<Line> {
    match member {
        TlmPacketMember::SpecInclude(s) => spec_include(s),
        TlmPacketMember::TlmChannelIdentifier(t) => {
            node("tlm channel identifier", tlm_channel_identifier(t))
        }
    }
}
