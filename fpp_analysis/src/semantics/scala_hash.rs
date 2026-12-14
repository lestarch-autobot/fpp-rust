//! The hash codes that the Scala implementation gives the semantic objects.
//!
//! The reference keeps component instances, telemetry channel entries and
//! other semantic objects in hashed sets and maps, and its output follows
//! their iteration order (`fpp_scala::collections`). The objects are Scala
//! case classes, whose hashes cover every field. Each function here names
//! the case class it hashes and lists the fields in the order of the Scala
//! definition (`analysis/Semantics/*.scala`); the hashes of the syntax tree
//! come from `fpp_ast::scala_hash`.

use fpp_ast::scala_hash::{ScalaHash, annotated_node, node};
use fpp_ast::{AstNode, TypeName, TypeNameKind};
use fpp_scala::hash::{
    boolean_hash, case_object_hash, double_hash, list_hash, long_hash, map_hash, option_hash,
    product_hash, string_hash, tuple_hash,
};

use crate::Analysis;
use std::collections::HashMap;

use crate::semantics::AnonArrayValue;
use crate::semantics::command::{Command, NonParamKind, ParamKind};
use crate::semantics::component::{Component, PortMatching};
use crate::semantics::component_instance::ComponentInstance;
use crate::semantics::container::Container;
use crate::semantics::dictionary::TlmChannelEntry;
use crate::semantics::event::Event;
use crate::semantics::format::{
    Format, FormatPart, FormatReplacementKind, IntegerFormatKind, RationalFormatKind,
};
use crate::semantics::init_specifier::InitSpecifier;
use crate::semantics::param::Param;
use crate::semantics::port_instance::{PortInstance, PortInstanceType};
use crate::semantics::port_interface::PortInterface;
use crate::semantics::record::Record;
use crate::semantics::state_machine::StateMachineInstance;
use crate::semantics::symbol::Symbol;
use crate::semantics::tlm_channel::{Limits, TlmChannel};
use crate::semantics::types::{
    AnonArrayType, AnonStructType, ArrayType, EnumType, StructType, Type,
};
use crate::semantics::value::{AnonStructValue, ArrayValue, EnumConstantValue, StructValue, Value};
use crate::semantics::{GeneralKind, GeneralPortInstance, SpecialPortInstance};

/// The hash of a `scala.math.BigInt` of any width
pub fn big_int_scala_hash(value: &num_bigint::BigInt) -> i32 {
    match i128::try_from(value) {
        Ok(value) => fpp_scala::hash::big_int_hash(value),
        Err(_) => fpp_scala::hash::big_integer_hash(
            value.sign() == num_bigint::Sign::Minus,
            &value.magnitude().to_string(),
        ),
    }
}

/// The hash of a key of `Analysis.locationSpecifierMap`: a
/// `(Ast.SpecLoc.Kind, Name.Qualified)`
pub(crate) fn location_specifier_key_scala_hash(
    kind: &fpp_ast::SpecLocKind,
    name: &crate::semantics::QualifiedName,
) -> i32 {
    let qualifier: Vec<i32> = name.qualifier().iter().map(|s| string_hash(s)).collect();
    let name = product_hash(
        "Qualified",
        &[list_hash(&qualifier), string_hash(name.base())],
    );
    tuple_hash(&[kind.scala_hash(), name])
}

/// The values of a Scala `Map[BigInt, V]` in iteration order, given its
/// entries in insertion order
pub(crate) fn big_int_map_values<'a, V: 'a>(
    entries: impl IntoIterator<Item = (&'a num_bigint::BigInt, &'a V)>,
) -> Vec<&'a V> {
    let entries =
        fpp_scala::collections::collection_order(entries.into_iter().collect(), |(key, _)| {
            big_int_scala_hash(key)
        });
    entries.into_iter().map(|(_, value)| value).collect()
}

fn option<T>(value: Option<&T>, hash: impl FnOnce(&T) -> i32) -> i32 {
    option_hash(value.map(hash))
}

fn big_int_option(value: Option<&num_bigint::BigInt>) -> i32 {
    option_hash(value.map(big_int_scala_hash))
}

fn list<T>(elements: &[T], hash: impl Fn(&T) -> i32) -> i32 {
    list_hash(&elements.iter().map(hash).collect::<Vec<_>>())
}

/// The hash of a map with string keys
fn name_map<'a, V: 'a>(
    entries: impl IntoIterator<Item = (&'a String, &'a V)>,
    hash: impl Fn(&V) -> i32,
) -> i32 {
    map_hash(entries.into_iter().map(|(k, v)| (string_hash(k), hash(v))))
}

/// The hash of a map with `BigInt` keys
fn id_map<'a, V: 'a>(
    entries: impl IntoIterator<Item = (&'a num_bigint::BigInt, &'a V)>,
    hash: impl Fn(&V) -> i32,
) -> i32 {
    map_hash(
        entries
            .into_iter()
            .map(|(k, v)| (big_int_scala_hash(k), hash(v))),
    )
}

/// The elements of an array filled with one element that a developer tool
/// hashes when the analysis asks for a hash by itself (the order of the
/// component instances of a matched port, `matched_port_numbering.rs`).
///
/// The reference hashes every element, 2^31 - 1 of them in about three
/// seconds, and the compiler tools do as it does. An editor cannot wait
/// that long on every change of the document, so a developer tool hashes
/// the first 65,536 elements and the size: beyond that size the order in
/// which it visits those instances, and so which of several missing
/// connections it reports, may differ from the reference
/// (`docs/MODEL-SIZES.md`). A hash that is asked for by name
/// ([`Analysis::type_scala_hash`]) is always the one of the reference.
pub const IMPLIED_HASH_ELEMENTS: usize = 1 << 16;

/// Makes this process a developer tool for [`IMPLIED_HASH_ELEMENTS`].
pub fn bound_implied_hashes() {
    implied::PROCESS.store(true, std::sync::atomic::Ordering::Relaxed);
}

mod implied {
    use std::cell::Cell;
    use std::sync::atomic::{AtomicBool, Ordering};

    pub(super) static PROCESS: AtomicBool = AtomicBool::new(false);

    thread_local! {
        static IMPLIED: Cell<bool> = const { Cell::new(false) };
    }

    /// A hash that the analysis asks for by itself, for as long as it lives
    pub(super) struct Implied(bool);

    impl Implied {
        pub(super) fn begin() -> Implied {
            Implied(IMPLIED.replace(true))
        }
    }

    impl Drop for Implied {
        fn drop(&mut self) {
            IMPLIED.set(self.0);
        }
    }

    pub(super) fn is_bounded() -> bool {
        IMPLIED.get() && PROCESS.load(Ordering::Relaxed)
    }
}

/// For a pass that orders objects of one analysis by their hashes: until
/// it is dropped the hashes are implied ([`IMPLIED_HASH_ELEMENTS`]) and
/// those of types and values are kept, so a shared one is computed once
pub(crate) fn implied_hashes() -> impl Drop {
    struct Both {
        _call: memo::Call,
        _implied: implied::Implied,
    }
    impl Drop for Both {
        fn drop(&mut self) {}
    }
    Both {
        _call: memo::Call::begin(),
        _implied: implied::Implied::begin(),
    }
}

/// The hashes of the types and values that one call from outside has
/// already hashed, by their place in memory.
///
/// A type holds its default value, the value holds the default values of
/// the member types and each of those holds its type again: without this, a
/// chain of n struct types is hashed in 2^n steps. The types and values of
/// an analysis are shared (`Arc`), so one place in memory is one object for
/// as long as the analysis is borrowed, which the outermost call does; the
/// table is emptied when that call returns, so that no address in it
/// outlives its object.
mod memo {
    use std::cell::RefCell;
    use std::collections::HashMap;

    #[derive(Default)]
    struct Table {
        depth: usize,
        hashes: HashMap<(Kind, usize), i32>,
    }

    #[derive(Clone, Copy, PartialEq, Eq, Hash)]
    pub(super) enum Kind {
        Array,
        Struct,
        Enum,
        Value,
        Members,
        Elements,
    }

    thread_local! {
        static TABLE: RefCell<Table> = RefCell::default();
    }

    /// One call from outside, for as long as it lives
    pub(super) struct Call;

    impl Call {
        pub(super) fn begin() -> Call {
            TABLE.with_borrow_mut(|table| table.depth += 1);
            Call
        }
    }

    impl Drop for Call {
        fn drop(&mut self) {
            TABLE.with_borrow_mut(|table| {
                table.depth -= 1;
                if table.depth == 0 {
                    table.hashes = HashMap::new();
                }
            });
        }
    }

    /// The hash of `object`, computed by `hash` the first time in this call
    pub(super) fn once<T>(kind: Kind, object: &T, hash: impl FnOnce() -> i32) -> i32 {
        once_at(kind, std::ptr::from_ref(object) as usize, hash)
    }

    /// The hash of the object at `address`, computed by `hash` the first
    /// time in this call
    pub(super) fn once_at(kind: Kind, address: usize, hash: impl FnOnce() -> i32) -> i32 {
        let _call = Call::begin();
        let key = (kind, address);
        if let Some(known) = TABLE.with_borrow(|table| table.hashes.get(&key).copied()) {
            return known;
        }
        let computed = hash();
        TABLE.with_borrow_mut(|table| table.hashes.insert(key, computed));
        computed
    }
}

impl Analysis {
    /// The hash of a `Dictionary.TlmChannelEntry`
    pub fn tlm_channel_entry_scala_hash(&self, entry: &TlmChannelEntry) -> i32 {
        self.tlm_channel_entry_scala_hashes(&[entry])[0]
    }

    /// The hashes of some `Dictionary.TlmChannelEntry`s, in their order.
    ///
    /// The hash of an entry holds the hash of its instance, which holds the
    /// hash of its whole component: each is computed once for all entries.
    pub fn tlm_channel_entry_scala_hashes(&self, entries: &[&TlmChannelEntry]) -> Vec<i32> {
        let _call = memo::Call::begin();
        let mut components: HashMap<&Symbol, i32> = HashMap::new();
        let mut instances: HashMap<fpp_core::Node, i32> = HashMap::new();
        entries
            .iter()
            .map(|entry| {
                let instance = &entry.instance;
                let instance_hash = *instances.entry(instance.node.node_id).or_insert_with(|| {
                    let component =
                        *components
                            .entry(&instance.component_symbol)
                            .or_insert_with(|| {
                                self.component_hash(&self.component_map[&instance.component_symbol])
                            });
                    Self::component_instance_hash(instance, component)
                });
                product_hash(
                    "TlmChannelEntry",
                    &[instance_hash, self.tlm_channel_hash(&entry.tlm_channel)],
                )
            })
            .collect()
    }

    /// The hash of the `Type` that `ty` is, where it is not a string type
    /// that a type name gives a size
    pub fn type_scala_hash(&self, ty: &Type) -> i32 {
        let _call = memo::Call::begin();
        self.type_hash(ty, None)
    }

    /// The hash of a `ComponentInstance`
    pub fn component_instance_scala_hash(&self, instance: &ComponentInstance) -> i32 {
        let _call = memo::Call::begin();
        let component = &self.component_map[&instance.component_symbol];
        Self::component_instance_hash(instance, self.component_hash(component))
    }

    /// The hash of a `ComponentInstance` whose component has the hash
    /// `component`
    fn component_instance_hash(instance: &ComponentInstance, component: i32) -> i32 {
        // A qualified name has a base name; an empty name hashes as the
        // empty string, as `split` gives one part for any string
        let names: Vec<i32> = instance
            .qualified_name
            .split('.')
            .map(string_hash)
            .collect();
        let (base, qualifier) = match names.split_last() {
            Some((base, qualifier)) => (*base, qualifier),
            None => (string_hash(""), &[][..]),
        };
        product_hash(
            "ComponentInstance",
            &[
                annotated_node(&*instance.node),
                product_hash("Qualified", &[list_hash(qualifier), base]),
                component,
                big_int_scala_hash(&instance.base_id),
                big_int_scala_hash(&instance.max_id),
                option(instance.file.as_ref(), |file| string_hash(file)),
                big_int_option(instance.queue_size.as_ref()),
                big_int_option(instance.stack_size.as_ref()),
                big_int_option(instance.priority.as_ref()),
                big_int_option(instance.cpu.as_ref()),
                // The keys are `Int`s, which hash as the `BigInt`s do
                map_hash(
                    instance
                        .init_specifier_map
                        .iter()
                        .map(|(phase, specifier)| {
                            (
                                fpp_scala::hash::big_int_hash(*phase),
                                init_specifier_hash(specifier),
                            )
                        }),
                ),
            ],
        )
    }

    /// The hash of a `Component`
    fn component_hash(&self, c: &Component) -> i32 {
        let _call = memo::Call::begin();
        product_hash(
            "Component",
            &[
                annotated_node(&*c.node),
                self.port_interface_hash(&c.port_interface),
                id_map(&c.command_map, command_hash),
                big_int_scala_hash(&c.default_opcode),
                id_map(&c.tlm_channel_map, |c| self.tlm_channel_hash(c)),
                name_map(&c.tlm_channel_name_map, |c| self.tlm_channel_hash(c)),
                big_int_scala_hash(&c.default_tlm_channel_id),
                id_map(&c.event_map, event_hash),
                big_int_scala_hash(&c.default_event_id),
                id_map(&c.param_map, |p| self.param_hash(p)),
                list(&c.spec_port_matching_list, |m| annotated_node(&**m)),
                name_map(&c.state_machine_instance_map, state_machine_instance_hash),
                list(&c.port_matching_list, |m| self.port_matching_hash(m)),
                big_int_scala_hash(&c.default_param_id),
                id_map(&c.container_map, container_hash),
                big_int_scala_hash(&c.default_container_id),
                id_map(&c.record_map, |r| self.record_hash(r)),
                big_int_scala_hash(&c.default_record_id),
            ],
        )
    }

    /// The hash of a `PortInterface`
    fn port_interface_hash(&self, interface: &PortInterface) -> i32 {
        product_hash(
            "PortInterface",
            &[
                string_hash(&interface.instance_type),
                name_map(&interface.port_map, |p| self.port_instance_hash(p)),
                map_hash(
                    interface
                        .special_port_map
                        .iter()
                        .map(|(kind, port)| (kind.scala_hash(), special_port_instance_hash(port))),
                ),
            ],
        )
    }

    /// The hash of a `PortInstance`
    fn port_instance_hash(&self, port: &PortInstance) -> i32 {
        match port {
            PortInstance::General(port) => self.general_port_instance_hash(port),
            PortInstance::Special(port) => special_port_instance_hash(port),
            PortInstance::Internal(port) => product_hash(
                "Internal",
                &[
                    annotated_node(&*port.node),
                    big_int_option(port.priority.as_ref()),
                    port.queue_full.scala_hash(),
                ],
            ),
            PortInstance::Topology(port) => product_hash(
                "Topology",
                &[
                    annotated_node(&*port.node),
                    self.port_instance_hash(&port.underlying_port),
                ],
            ),
        }
    }

    /// The hash of a `PortInstance.General`
    fn general_port_instance_hash(&self, port: &GeneralPortInstance) -> i32 {
        let kind = match &port.kind {
            GeneralKind::AsyncInput {
                priority,
                queue_full,
            } => product_hash(
                "AsyncInput",
                &[big_int_option(priority.as_ref()), queue_full.scala_hash()],
            ),
            GeneralKind::GuardedInput => case_object_hash("GuardedInput"),
            GeneralKind::Output => case_object_hash("Output"),
            GeneralKind::SyncInput => case_object_hash("SyncInput"),
        };
        let ty = match &port.ty {
            PortInstanceType::DefPort(def) => product_hash("DefPort", &[port_symbol_hash(def)]),
            PortInstanceType::Serial => case_object_hash("Serial"),
        };
        product_hash(
            "General",
            &[
                annotated_node(&*port.node),
                port.node.scala_hash(),
                kind,
                fpp_scala::hash::big_int_hash(port.size),
                ty,
                import_node_ids_hash(&port.import_node_ids.to_vec()),
            ],
        )
    }

    /// The hash of a `Component.PortMatching`
    fn port_matching_hash(&self, matching: &PortMatching) -> i32 {
        product_hash(
            "PortMatching",
            &[
                annotated_node(&*matching.node),
                self.general_port_instance_hash(&matching.instance1),
                self.general_port_instance_hash(&matching.instance2),
            ],
        )
    }

    /// The hash of a `TlmChannel`
    fn tlm_channel_hash(&self, channel: &TlmChannel) -> i32 {
        product_hash(
            "TlmChannel",
            &[
                annotated_node(&*channel.node),
                self.type_hash(&channel.channel_type, Some(&channel.node.type_name)),
                channel.update.scala_hash(),
                option(channel.format.as_ref(), format_hash),
                self.limits_hash(&channel.low_limits),
                self.limits_hash(&channel.high_limits),
            ],
        )
    }

    /// The hash of `TlmChannel.Limits`: a map from the kind of a limit to
    /// the identifier of its node and its value
    fn limits_hash(&self, limits: &Limits) -> i32 {
        map_hash(limits.iter().map(|(kind, (node, value))| {
            let id = fpp_ast::scala_hash::reference_id(*node);
            (kind.scala_hash(), tuple_hash(&[id, self.value_hash(value)]))
        }))
    }

    /// The hash of a `Param`
    fn param_hash(&self, param: &Param) -> i32 {
        product_hash(
            "Param",
            &[
                annotated_node(&*param.node),
                self.type_hash(&param.param_type, Some(&param.node.type_name)),
                option(param.default.as_ref(), |value| self.value_hash(value)),
                big_int_scala_hash(&param.set_opcode),
                big_int_scala_hash(&param.save_opcode),
                boolean_hash(param.is_external),
            ],
        )
    }

    /// The hash of a `Record`
    fn record_hash(&self, record: &Record) -> i32 {
        product_hash(
            "Record",
            &[
                annotated_node(&*record.node),
                self.type_hash(&record.record_type, Some(&record.node.record_type)),
                boolean_hash(record.is_array),
            ],
        )
    }

    /// The size expression of the string type that `name` names, if it
    /// names one: a string type holds the node of its size in the reference
    /// (`Type.String`) and the value of the size here, so the node comes
    /// from the type name.
    fn string_size<'a>(&'a self, name: &'a TypeName) -> Option<&'a fpp_ast::Expr> {
        match &name.kind {
            TypeNameKind::String(size) => size.as_ref(),
            TypeNameKind::QualIdent(q) => match self.use_def_map.get(&q.id()) {
                Some(Symbol::TemplateTypeArg { value, .. }) => self.string_size(value),
                _ => None,
            },
            _ => None,
        }
    }

    /// The hash of the `Type` that `ty` is, named by `name` if it comes from
    /// a type name
    fn type_hash(&self, ty: &Type, name: Option<&TypeName>) -> i32 {
        fpp_core::stack::grow(|| match ty {
            Type::PrimitiveInt(kind) => product_hash("PrimitiveInt", &[kind.scala_hash()]),
            Type::Float(kind) => product_hash("Float", &[kind.scala_hash()]),
            Type::Boolean => case_object_hash("Boolean"),
            Type::String(_) => {
                let size = name.and_then(|name| self.string_size(name));
                product_hash("String", &[option(size, node)])
            }
            Type::Integer => case_object_hash("Integer"),
            Type::Abs(ty) => product_hash("AbsType", &[annotated_node(&*ty.node)]),
            Type::Alias(ty) => product_hash(
                "AliasType",
                &[
                    annotated_node(&*ty.node),
                    self.type_hash(&ty.alias_type, Some(&ty.node.type_name)),
                ],
            ),
            Type::Array(ty) => self.array_type_hash(ty),
            Type::AnonArray(ty) => self.anon_array_type_hash(ty, None),
            Type::Enum(ty) => self.enum_type_hash(ty),
            Type::Struct(ty) => self.struct_type_hash(ty),
            Type::AnonStruct(ty) => self.anon_struct_type_hash(ty, &[]),
        })
    }

    /// The hash of a `Type.Array`
    fn array_type_hash(&self, ty: &ArrayType) -> i32 {
        memo::once(memo::Kind::Array, ty, || {
            product_hash(
                "Array",
                &[
                    annotated_node(&*ty.node),
                    self.anon_array_type_hash(&ty.anon_array, Some(&ty.node.elt_type)),
                    option(ty.default.as_ref(), |value| self.array_value_hash(value)),
                    option(ty.format.as_ref(), format_hash),
                ],
            )
        })
    }

    /// The hash of a `Type.AnonArray` whose element type is named by
    /// `elt_type`
    fn anon_array_type_hash(&self, ty: &AnonArrayType, elt_type: Option<&TypeName>) -> i32 {
        product_hash(
            "AnonArray",
            &[
                option_hash(ty.size.map(|size| size as i32)),
                self.type_hash(&ty.elt_type, elt_type),
            ],
        )
    }

    /// The hash of a `Type.Enum`
    fn enum_type_hash(&self, ty: &EnumType) -> i32 {
        memo::once(memo::Kind::Enum, ty, || {
            product_hash(
                "Enum",
                &[
                    annotated_node(&*ty.node),
                    product_hash("PrimitiveInt", &[ty.rep_type.scala_hash()]),
                    option(ty.default.as_ref(), |value| self.enum_constant_hash(value)),
                ],
            )
        })
    }

    /// The hash of a `Type.Struct`
    fn struct_type_hash(&self, ty: &StructType) -> i32 {
        memo::once(memo::Kind::Struct, ty, || {
            product_hash(
                "Struct",
                &[
                    annotated_node(&*ty.node),
                    self.anon_struct_type_hash(&ty.anon_struct, &ty.node.members),
                    option(ty.default.as_ref(), |value| self.struct_value_hash(value)),
                    name_map(&ty.sizes, |size| *size as i32),
                    name_map(&ty.formats, format_hash),
                ],
            )
        })
    }

    /// The hash of a `Type.AnonStruct`, whose members are a map from names
    /// to types. The types are named in `members` if the struct is that of
    /// a definition.
    fn anon_struct_type_hash(
        &self,
        ty: &AnonStructType,
        members: &[fpp_ast::StructTypeMember],
    ) -> i32 {
        let members = map_hash(ty.members.iter().map(|(name, ty)| {
            let type_name = members
                .iter()
                .find(|member| member.name.data == *name)
                .map(|member| &member.type_name);
            (string_hash(name), self.type_hash(ty, type_name))
        }));
        product_hash("AnonStruct", &[members])
    }

    /// The hash of a `Value`
    fn value_hash(&self, value: &Value) -> i32 {
        memo::once(memo::Kind::Value, value, || self.value_hash_once(value))
    }

    fn value_hash_once(&self, value: &Value) -> i32 {
        fpp_core::stack::grow(|| match value {
            Value::PrimitiveInteger(v) => product_hash(
                "PrimitiveInt",
                &[big_int_scala_hash(&v.value), v.kind.scala_hash()],
            ),
            Value::Integer(v) => product_hash("Integer", &[big_int_scala_hash(&v.0)]),
            Value::Float(v) => product_hash("Float", &[double_hash(v.value), v.kind.scala_hash()]),
            Value::Boolean(v) => product_hash("Boolean", &[boolean_hash(v.0)]),
            Value::String(v) => product_hash("String", &[string_hash(&v.0)]),
            Value::AnonArray(v) => self.anon_array_value_hash(v),
            Value::AbsType(v) => product_hash(
                "AbsType",
                &[product_hash("AbsType", &[annotated_node(&*v.ty.node)])],
            ),
            Value::Array(v) => self.array_value_hash(v),
            Value::EnumConstant(v) => self.enum_constant_hash(v),
            Value::AnonStruct(v) => self.anon_struct_value_hash(v),
            Value::Struct(v) => self.struct_value_hash(v),
        })
    }

    /// The hash of a `Value.AnonArray`
    fn anon_array_value_hash(&self, value: &AnonArrayValue) -> i32 {
        // The elements of an array expression are shared by every copy of
        // its value
        match value.storage() {
            Some(elements) => memo::once_at(memo::Kind::Elements, elements, || {
                self.anon_array_value_hash_once(value)
            }),
            None => self.anon_array_value_hash_once(value),
        }
    }

    fn anon_array_value_hash_once(&self, value: &AnonArrayValue) -> i32 {
        product_hash(
            "AnonArray",
            &[
                self.elements_hash(value),
                option(value.scalar.as_ref(), |scalar| self.value_hash(scalar)),
            ],
        )
    }

    /// The hash of the list of the elements of `value`. An array filled
    /// with one element is hashed in constant memory: its size is a number
    /// of the model, as large as 2^31 - 1 (`docs/MODEL-SIZES.md`). The time
    /// is that of the reference, one step per element, except where
    /// [`bound_implied_hashes`] holds.
    fn elements_hash(&self, value: &AnonArrayValue) -> i32 {
        match value.repeated_element() {
            Some(element) => {
                let hash = self.value_hash(element);
                let size = value.len();
                if size > IMPLIED_HASH_ELEMENTS && implied::is_bounded() {
                    let first = fpp_scala::hash::indexed_seq_hash_of(std::iter::repeat_n(
                        hash,
                        IMPLIED_HASH_ELEMENTS,
                    ));
                    return tuple_hash(&[first, fpp_scala::hash::long_hash(size as i64)]);
                }
                fpp_scala::hash::indexed_seq_hash_of(std::iter::repeat_n(hash, size))
            }
            None => fpp_scala::hash::indexed_seq_hash_of(
                value.iter().map(|element| self.value_hash(element)),
            ),
        }
    }

    /// The hash of a `Value.Array`
    fn array_value_hash(&self, value: &ArrayValue) -> i32 {
        product_hash(
            "Array",
            &[
                self.anon_array_value_hash(&value.anon_array),
                self.array_type_hash(&value.ty),
            ],
        )
    }

    /// The hash of a `Value.EnumConstant`
    fn enum_constant_hash(&self, value: &EnumConstantValue) -> i32 {
        let (name, number) = &value.value;
        product_hash(
            "EnumConstant",
            &[
                tuple_hash(&[string_hash(name), big_int_scala_hash(number)]),
                self.enum_type_hash(&value.ty),
            ],
        )
    }

    /// The hash of a `Value.AnonStruct`
    fn anon_struct_value_hash(&self, value: &AnonStructValue) -> i32 {
        memo::once(memo::Kind::Members, &*value.members, || {
            let members = name_map(value.members.iter(), |member| self.value_hash(member));
            product_hash("AnonStruct", &[members])
        })
    }

    /// The hash of a `Value.Struct`
    fn struct_value_hash(&self, value: &StructValue) -> i32 {
        product_hash(
            "Struct",
            &[
                self.anon_struct_value_hash(&value.anon_struct),
                self.struct_type_hash(&value.ty),
            ],
        )
    }
}

/// The hash of the list of the identifiers of the nodes that import a port
/// instance
fn import_node_ids_hash(nodes: &[fpp_core::Node]) -> i32 {
    list(nodes, |node| fpp_ast::scala_hash::reference_id(*node))
}

/// The hash of the `Symbol.Port` of a port definition
fn port_symbol_hash(def: &fpp_ast::DefPort) -> i32 {
    product_hash("Port", &[annotated_node(def)])
}

/// The hash of a `PortInstance.Special`
fn special_port_instance_hash(port: &SpecialPortInstance) -> i32 {
    product_hash(
        "Special",
        &[
            annotated_node(&*port.node),
            port.node.scala_hash(),
            port_symbol_hash(&port.def),
            big_int_option(port.priority.as_ref()),
            option(port.queue_full.as_ref(), ScalaHash::scala_hash),
            import_node_ids_hash(&port.import_node_ids.to_vec()),
        ],
    )
}

/// The hash of a `Command`
fn command_hash(command: &Command) -> i32 {
    match command {
        Command::NonParam { node, kind } => {
            let kind = match kind {
                NonParamKind::Async {
                    priority,
                    queue_full,
                } => product_hash(
                    "Async",
                    &[big_int_option(priority.as_ref()), queue_full.scala_hash()],
                ),
                NonParamKind::Guarded => case_object_hash("Guarded"),
                NonParamKind::Sync => case_object_hash("Sync"),
            };
            product_hash("NonParam", &[annotated_node(&**node), kind])
        }
        Command::Param { node, kind } => {
            let kind = case_object_hash(match kind {
                ParamKind::Save => "Save",
                ParamKind::Set => "Set",
            });
            product_hash("Param", &[annotated_node(&**node), kind])
        }
    }
}

/// The hash of an `Event`
fn event_hash(event: &Event) -> i32 {
    let throttle = option(event.throttle.as_ref(), |throttle| {
        let every = option(throttle.every.as_ref(), |every| {
            product_hash("TimeInterval", &[long_hash(every.seconds), every.useconds])
        });
        product_hash("Throttle", &[throttle.count, every])
    });
    product_hash(
        "Event",
        &[
            annotated_node(&*event.node),
            format_hash(&event.format),
            throttle,
        ],
    )
}

/// The hash of a `Container`
fn container_hash(container: &Container) -> i32 {
    product_hash(
        "Container",
        &[
            annotated_node(&*container.node),
            big_int_option(container.default_priority.as_ref()),
        ],
    )
}

/// The hash of a `StateMachineInstance`
fn state_machine_instance_hash(instance: &StateMachineInstance) -> i32 {
    product_hash(
        "StateMachineInstance",
        &[
            annotated_node(&*instance.node),
            product_hash("StateMachine", &[annotated_node(&*instance.state_machine)]),
            big_int_option(instance.priority.as_ref()),
            instance.queue_full.scala_hash(),
        ],
    )
}

/// The hash of an `InitSpecifier`
fn init_specifier_hash(specifier: &InitSpecifier) -> i32 {
    product_hash(
        "InitSpecifier",
        &[
            annotated_node(&*specifier.node),
            fpp_scala::hash::big_int_hash(specifier.phase),
        ],
    )
}

/// The hash of a `Format`: the text before the first field, and the list of
/// the fields with the text that follows each
fn format_hash(format: &Format) -> i32 {
    let mut prefix = "";
    let mut fields: Vec<(i32, &str)> = Vec::new();
    for part in &format.0 {
        match part {
            FormatPart::Literal(text) => match fields.last_mut() {
                Some((_, suffix)) => *suffix = text,
                None => prefix = text,
            },
            FormatPart::FormatReplacement(field) => fields.push((field_hash(&field.kind), "")),
        }
    }
    let fields: Vec<i32> = fields
        .iter()
        .map(|(field, suffix)| tuple_hash(&[*field, string_hash(suffix)]))
        .collect();
    product_hash("Format", &[string_hash(prefix), list_hash(&fields)])
}

/// The hash of a `Format.Field`
fn field_hash(field: &FormatReplacementKind) -> i32 {
    match field {
        FormatReplacementKind::Default => case_object_hash("Default"),
        FormatReplacementKind::Integer(kind) => {
            let kind = case_object_hash(match kind {
                IntegerFormatKind::Character => "Character",
                IntegerFormatKind::Decimal => "Decimal",
                IntegerFormatKind::Hexadecimal => "Hexadecimal",
                IntegerFormatKind::Octal => "Octal",
            });
            product_hash("Integer", &[kind])
        }
        FormatReplacementKind::Rational { precision, kind } => {
            let kind = case_object_hash(match kind {
                RationalFormatKind::Exponent => "Exponent",
                RationalFormatKind::Fixed => "Fixed",
                RationalFormatKind::General => "General",
            });
            product_hash("Rational", &[option_hash(*precision), kind])
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::semantics::spec::*;

    /// A filled array hashes as the list of its elements written out
    /// (`docs/MODEL-SIZES.md`)
    #[test]
    fn an_array_of_one_element_hashes_as_its_elements_written_out() {
        with_test_ctx(|| {
            let a = Analysis::new();
            let inner = Value::AnonArray(AnonArrayValue::repeated(create_u32(7), 3));
            for element in [create_u32(0), create_u32(7), create_i32(-1), inner] {
                for size in (0..=70).chain([255, 256, 1000, 65_536, 100_003]) {
                    let filled = AnonArrayValue::repeated(element.clone(), size);
                    let written_out = AnonArrayValue::new(vec![element.clone(); size]);
                    assert!(filled.repeated_element().is_some());
                    assert!(written_out.repeated_element().is_none());
                    let hashes = vec![a.value_hash(&element); size];
                    let expected = fpp_scala::hash::list_hash(&hashes);
                    assert_eq!(a.elements_hash(&filled), expected, "size {size}");
                    assert_eq!(a.elements_hash(&written_out), expected, "size {size}");
                    assert_eq!(filled.len(), written_out.len());
                    assert!(
                        filled
                            .iter()
                            .zip(written_out.iter())
                            .all(|(x, y)| a.value_hash(x) == a.value_hash(y))
                    );
                }
            }
        });
    }

    /// A hash that the analysis asks for by itself is bounded in a
    /// developer tool only, above the bound only, and never a hash asked
    /// for by name
    #[test]
    fn only_an_implied_hash_of_a_developer_tool_is_bounded() {
        with_test_ctx(|| {
            let a = Analysis::new();
            let at = AnonArrayValue::repeated(create_u32(7), IMPLIED_HASH_ELEMENTS);
            let above = AnonArrayValue::repeated(create_u32(7), IMPLIED_HASH_ELEMENTS + 1);
            let (exact_at, exact_above) = (a.elements_hash(&at), a.elements_hash(&above));
            {
                // A compiler tool
                let _implied = implied::Implied::begin();
                assert_eq!(a.elements_hash(&above), exact_above);
            }
            implied::PROCESS.store(true, std::sync::atomic::Ordering::Relaxed);
            let by_name = a.elements_hash(&above);
            let (implied_at, implied_above) = {
                let _implied = implied::Implied::begin();
                (a.elements_hash(&at), a.elements_hash(&above))
            };
            implied::PROCESS.store(false, std::sync::atomic::Ordering::Relaxed);
            assert_eq!(by_name, exact_above);
            assert_eq!(implied_at, exact_at);
            assert_ne!(implied_above, exact_above);
            // The size is part of the bounded hash
            let larger = AnonArrayValue::repeated(create_u32(7), IMPLIED_HASH_ELEMENTS + 2);
            implied::PROCESS.store(true, std::sync::atomic::Ordering::Relaxed);
            let implied_larger = {
                let _implied = implied::Implied::begin();
                a.elements_hash(&larger)
            };
            implied::PROCESS.store(false, std::sync::atomic::Ordering::Relaxed);
            assert_ne!(implied_larger, implied_above);
        });
    }
}
