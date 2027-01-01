use crate::Analysis;
use crate::semantics::{IntegerValue, Type, Value};
use fpp_ast::*;
use fpp_core::{Diagnostic, Span, Spanned};
use std::sync::Arc;

/// The name of what is defined for a parameter of a trial expansion. A name
/// in the source that starts so is not expected.
const PREFIX: &str = "__fpp_template_argument";

/// The value of the placeholder of a constant template parameter of type
/// `ty`: 1, which a size may be, or the default value of a type that does
/// not have it
pub(crate) fn placeholder_value(ty: &Arc<Type>) -> Option<Value> {
    Value::Integer(IntegerValue(1.into()))
        .convert(ty)
        .or_else(|| ty.default_value())
}

/// Check the templates of `tul` that no specifier expands, as the
/// specification asks for (Module Template Definitions, "Semantics"), and
/// give the first error of each. The reference does not do it
/// ("Implementation Gap" there), so no compiler tool may call this.
///
/// `tul` is the model after [`crate::resolve_templates`], in which the other
/// analysis of it found no error. Each such template is expanded where it is
/// defined, with an argument for each parameter that satisfies it and no
/// more: a value of the type, an abstract type, an instance of a component
/// that has the ports of the interface. The expansions are in `tul` after the
/// call, which is of no other use then.
///
/// `limit` prepares the analysis as [`Analysis::stop_after_error_when`] and
/// the like do for the caller.
pub fn check_unexpanded_templates(
    tul: &mut [TransUnit],
    limit: impl FnOnce(&mut Analysis),
) -> Vec<Diagnostic> {
    let mut expanded = Vec::new();
    for tu in tul.iter() {
        expanded_names(&tu.0, &mut expanded);
    }
    let mut a = Analysis::new();
    limit(&mut a);
    let mut trials = Vec::new();
    for tu in tul.iter_mut() {
        add_trials(&mut a, &mut tu.0, &mut trials, &expanded);
    }
    if trials.is_empty() {
        return Vec::new();
    }
    fn goes_on() {}
    a.go_on_past_errors(goes_on);
    let errors = crate::errors::collect_errors(|| {
        if crate::resolve_templates(&mut a, tul).is_continue() {
            let _ = crate::check_semantics(&mut a, tul.iter().collect());
        }
    });
    let mut reported = vec![false; trials.len()];
    let mut first = Vec::new();
    for error in errors {
        let at = error.span();
        let of = trials.iter().position(|trial| trial.holds(&at));
        if let Some(of) = of
            && !std::mem::replace(&mut reported[of], true)
        {
            first.push(error);
        }
    }
    first
}

/// A template that is expanded to check it
struct Trial {
    name: Span,
    def: Span,
}

impl Trial {
    /// Whether `at` is in the text of the template
    fn holds(&self, at: &Span) -> bool {
        let is = |one: &Span, other: &Span| {
            one.start().pos() == other.start().pos() && one.file() == other.file()
        };
        match at.expanding_span() {
            Some(site) => is(&site, &self.name),
            // (what is defined for a parameter is at the name)
            None => {
                !is(at, &self.name)
                    && at.file() == self.def.file()
                    && (self.def.start().pos()..=self.def.end().pos()).contains(&at.start().pos())
            }
        }
    }
}

/// The last names of the templates that the specifiers in `members` name. A
/// template whose name is among them may be expanded and is left to that
/// expansion.
fn expanded_names(members: &[ModuleMember], names: &mut Vec<String>) {
    for member in members {
        match member {
            ModuleMember::DefModule(def) => expanded_names(&def.members, names),
            ModuleMember::SpecTemplateExpand(spec) => names.push(match &spec.template {
                QualIdent::Unqualified(name) => name.name.data.clone(),
                QualIdent::Qualified(name) => name.name.data.clone(),
            }),
            _ => {}
        }
    }
}

fn add_trials(
    a: &mut Analysis,
    members: &mut Vec<ModuleMember>,
    trials: &mut Vec<Trial>,
    expanded: &[String],
) {
    let mut added = Vec::new();
    for member in members.iter_mut() {
        match member {
            ModuleMember::DefModule(def) => add_trials(a, &mut def.members, trials, expanded),
            ModuleMember::DefModuleTemplate(def) if !expanded.contains(&def.name.data) => {
                let site = Site {
                    span: def.name.span(),
                    index: trials.len(),
                };
                trials.push(Trial {
                    name: site.span,
                    def: def.span(),
                });
                added.extend(site.expansion(a, def));
            }
            _ => {}
        }
    }
    members.extend(added);
}

/// Where a trial expansion is: all its syntax has the span of the name of
/// the template
struct Site {
    span: Span,
    index: usize,
}

impl Site {
    fn node(&self) -> fpp_core::Node {
        fpp_core::Node::new(self.span)
    }

    fn name(&self, data: &str) -> Name {
        Name {
            node_id: self.node(),
            data: data.to_string(),
        }
    }

    fn ident(&self, data: &str) -> QualIdent {
        QualIdent::Unqualified(Unqualified {
            node_id: self.node(),
            name: Ident {
                node_id: self.node(),
                data: data.to_string(),
            },
            is_absolute: false,
        })
    }

    fn number(&self, value: u32) -> Expr {
        Expr {
            node_id: self.node(),
            kind: ExprKind::LiteralInt(value.to_string()),
        }
    }

    /// The definitions for the parameters, and the specifier
    fn expansion(&self, a: &mut Analysis, def: &DefModuleTemplate) -> Vec<ModuleMember> {
        let mut members = Vec::new();
        let mut args = Vec::new();
        for (index, param) in def.params.iter().enumerate() {
            let name = format!("{PREFIX}_{}_{index}", self.index);
            let kind = match param {
                TemplateParam::Constant(_) => {
                    let value = self.number(1);
                    a.placeholders.insert(value.node_id);
                    TemplateArgKind::Constant(value)
                }
                TemplateParam::Type(_) => {
                    members.push(ModuleMember::DefAbsType(DefAbsType {
                        node_id: self.node(),
                        name: self.name(&name),
                    }));
                    TemplateArgKind::Type(TypeName {
                        node_id: self.node(),
                        kind: TypeNameKind::QualIdent(self.ident(&name)),
                    })
                }
                TemplateParam::Interface(param) => {
                    members.extend(self.instance(&name, param));
                    TemplateArgKind::Interface(self.ident(&name))
                }
            };
            args.push(TemplateArg {
                node_id: self.node(),
                kind,
            });
        }
        let node_id = self.node();
        a.trial_expansions.insert(node_id);
        members.push(ModuleMember::SpecTemplateExpand(SpecTemplateExpand {
            node_id,
            template: self.ident(&def.name.data),
            args,
            members: None,
        }));
        members
    }

    /// An instance of a component with the ports of the interface of
    /// `param`. The component is active and has an internal port, so an
    /// interface with and one without asynchronous ports are both allowed.
    fn instance(&self, name: &str, param: &TemplateParamInterface) -> [ModuleMember; 2] {
        let component = format!("{name}_component");
        let mut interface = param.interface.clone();
        Replicator::new(self.span).apply(&mut interface);
        [
            ModuleMember::DefComponent(DefComponent {
                node_id: self.node(),
                kind: ComponentKind::Active,
                name: self.name(&component),
                members: vec![
                    ComponentMember::SpecInterfaceImport(SpecInterfaceImport {
                        node_id: self.node(),
                        interface,
                    }),
                    ComponentMember::SpecInternalPort(SpecInternalPort {
                        node_id: self.node(),
                        name: self.name(PREFIX),
                        params: Vec::new(),
                        priority: None,
                        queue_full: None,
                    }),
                ],
            }),
            ModuleMember::DefComponentInstance(DefComponentInstance {
                node_id: self.node(),
                name: self.name(name),
                component: self.ident(&component),
                base_id: self.number(0),
                impl_type: None,
                file: None,
                queue_size: Some(self.number(1)),
                stack_size: None,
                priority: None,
                cpu: None,
                init_specs: Vec::new(),
            }),
        ]
    }
}
