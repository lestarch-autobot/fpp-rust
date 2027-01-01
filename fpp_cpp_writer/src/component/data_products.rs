//! The data products of a component base class
//! (`ComponentDataProducts.scala`).

use super::utils::*;
use crate::component::internal_error::internal_error;
use crate::cpp_doc::hpp_writer::write_access_tag;
use crate::cpp_doc::writer::write_doxygen_comment;
use crate::cpp_doc::{Class, ClassMember, LinesOutput, Param, SvQualifier, Type as CppType};
use crate::cpp_writer_state::is_primitive;
use crate::type_cpp_writer;
use crate::utils::{
    Radix, add_access_tag_and_comment, lines_class_member, wrap_in_named_enum,
    wrap_in_named_struct, wrap_in_switch, write_enum_constant, write_static_serialized_size_expr,
    write_string_size,
};
use fpp_analysis::semantics::{PortInstance, Record, Type};
use fpp_codegen::{Line, line, lines};
use std::sync::Arc;

/// The record size constants.
pub fn get_constant_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let sizes: Vec<Line> = c
        .records_by_name
        .iter()
        .flat_map(|(_, record)| write_record_size(c, record))
        .collect();
    if sizes.is_empty() {
        return vec![];
    }
    let mut content = vec![Line::blank(), line("//! Record sizes")];
    content.extend(sizes);
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

fn write_record_size(c: &ComponentCppWriterUtils, record: &Record) -> Vec<Line> {
    let constant_name = format!("SIZE_OF_{}_RECORD", record.get_name());
    let type_name = type_cpp_writer::get_name(c.s, &record.record_type);
    let elt_size = write_static_serialized_size_expr(c.s, &record.record_type, &type_name);
    if record.is_array {
        flines!(
            "static constexpr FwSizeType {constant_name}(FwSizeType arraySize) {{
            |  return sizeof(FwDpIdType) + sizeof(FwSizeStoreType) + arraySize * {elt_size};
            |}}"
        )
    } else {
        flines!(
            "static constexpr FwSizeType {constant_name} =
            |  sizeof(FwDpIdType) + {elt_size};"
        )
    }
}

/// The container and record identifiers and the container class.
pub fn get_type_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    add_access_tag_and_comment(
        "protected",
        "Types for data products",
        [
            get_container_ids(c),
            get_container_priorities(c),
            get_record_ids(c),
            get_container(c),
        ]
        .concat(),
        LinesOutput::Both,
        None,
    )
}

/// The handlers for received containers, which the implementation provides.
pub fn get_virtual_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let handlers = match c.product_request_port() {
        None => vec![],
        Some(_) => c
            .containers_by_name
            .iter()
            .map(|(_, container)| get_dp_recv_handler(container.get_name(), vec![]))
            .collect(),
    };
    add_access_tag_and_comment(
        "protected",
        "Handlers to implement for data products",
        handlers,
        LinesOutput::Hpp,
        None,
    )
}

/// The functions for getting, requesting and sending containers.
pub fn get_protected_dp_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if c.has_data_products() {
        if c.has_product_get_port() {
            members.extend(c.containers_by_name.iter().map(|(_, container)| {
                let name = container.get_name();
                lines_class_member(
                    flines!(
                        "
                        |//! Get a buffer and use it to initialize container {name}
                        |//! \\return The status of the buffer request
                        |Fw::Success::T dpGet_{name}(
                        |    FwSizeType dataSize, //!< The data size (input)
                        |    DpContainer& container //!< The container (output)
                        |) {{
                        |  return this->dpGet(
                        |    ContainerId::{name},
                        |    dataSize,
                        |    ContainerPriority::{name},
                        |    container
                        |  );
                        |}}"
                    ),
                    LinesOutput::Hpp,
                )
            }));
        }
        if c.has_product_request_port() {
            members.extend(c.containers_by_name.iter().map(|(_, container)| {
                let name = container.get_name();
                lines_class_member(
                    flines!(
                        "
                        |//! Request a {name} container
                        |void dpRequest_{name}(
                        |    FwSizeType size //!< The buffer size (input)
                        |) {{
                        |  return this->dpRequest(ContainerId::{name}, size);
                        |}}"
                    ),
                    LinesOutput::Hpp,
                )
            }));
        }
        members.push(get_dp_send_function(c));
    }
    add_access_tag_and_comment(
        "protected",
        "Functions for managing data products",
        members,
        LinesOutput::Both,
        None,
    )
}

fn invoker_name(port: Option<PortInstance>) -> String {
    let port = port.unwrap_or_else(|| internal_error("data products require the product ports"));
    output_port_invoker_name(port.get_unqualified_name())
}

fn get_dp_send_function(c: &ComponentCppWriterUtils) -> ClassMember {
    let invoke_product_send = invoker_name(c.product_send_port());
    function_class_member(
        Some("Send a data product".to_string()),
        "dpSend",
        vec![
            param("DpContainer&", "container", "The data product container"),
            Param {
                default: Some("Fw::ZERO_TIME".to_string()),
                ..param("Fw::Time", "timeTag", "The time tag")
            },
        ],
        CppType::new("void"),
        flines!(
            "// Update the time tag
            |if (timeTag == Fw::ZERO_TIME) {{
            |  // Get the time from the time port
            |  timeTag = this->getTime();
            |}}
            |container.setTimeTag(timeTag);
            |// Serialize the header into the packet
            |container.serializeHeader();
            |// Update the size of the buffer according to the data size
            |const FwSizeType packetSize = container.getPacketSize();
            |Fw::Buffer buffer = container.getBuffer();
            |FW_ASSERT(packetSize <= buffer.getSize(), static_cast<FwAssertArgType>(packetSize),
            |    static_cast<FwAssertArgType>(buffer.getSize()));
            |buffer.setSize(static_cast<U32>(packetSize));
            |// Invalidate the buffer in the container, so it can't be reused
            |container.invalidateBuffer();
            |// Send the buffer
            |this->{invoke_product_send}(0, container.getId(), buffer);"
        ),
        SvQualifier::NonSv,
    )
}

/// The functions that get and request buffers and that handle the product
/// receive port.
pub fn get_private_dp_function_members(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let mut members = vec![];
    if c.has_containers() && c.has_product_get_port() {
        members.push(get_dp_get(c));
    }
    if c.has_containers() && c.has_product_request_port() {
        members.push(get_dp_request(c));
    }
    if let Some(port) = c.product_recv_port() {
        members.push(get_product_recv_handler(c, &port));
    }
    add_access_tag_and_comment(
        "private",
        "Private data product handling functions",
        members,
        LinesOutput::Both,
        None,
    )
}

fn get_dp_get(c: &ComponentCppWriterUtils) -> ClassMember {
    let invoke_product_get = invoker_name(c.product_get_port());
    function_class_member(
        Some(
            "Get a buffer and use it to initialize a data product container\n\
             \\return The status of the buffer request"
                .to_string(),
        ),
        "dpGet",
        vec![
            param(
                "ContainerId::T",
                "containerId",
                "The component-local container id (input)",
            ),
            param("FwSizeType", "dataSize", "The data size (input)"),
            param("FwDpPriorityType", "priority", "The priority (input)"),
            param("DpContainer&", "container", "The container (output)"),
        ],
        CppType::new("Fw::Success::T"),
        flines!(
            "const FwDpIdType baseId = this->getIdBase();
            |const FwDpIdType globalId = baseId + containerId;
            |const FwSizeType size = DpContainer::getPacketSizeForDataSize(dataSize);
            |Fw::Buffer buffer;
            |const Fw::Success::T status = this->{invoke_product_get}(0, globalId, size, buffer);
            |if (status == Fw::Success::SUCCESS) {{
            |  // Assign a fresh DpContainer into container
            |  // This action clears out all the container state
            |  container = DpContainer(globalId, buffer, baseId);
            |  container.setPriority(priority);
            |}}
            |return status;"
        ),
        SvQualifier::NonSv,
    )
}

fn get_dp_request(c: &ComponentCppWriterUtils) -> ClassMember {
    let invoke_product_request = invoker_name(c.product_request_port());
    function_class_member(
        Some("Request a data product container".to_string()),
        "dpRequest",
        vec![
            param(
                "ContainerId::T",
                "containerId",
                "The component-local container id",
            ),
            param("FwSizeType", "dataSize", "The data size"),
        ],
        CppType::new("void"),
        flines!(
            "const FwDpIdType globalId = this->getIdBase() + containerId;
            |const FwSizeType size = DpContainer::getPacketSizeForDataSize(dataSize);
            |this->{invoke_product_request}(0, globalId, size);"
        ),
        SvQualifier::NonSv,
    )
}

fn get_product_recv_handler(c: &ComponentCppWriterUtils, port: &PortInstance) -> ClassMember {
    let port_name = port.get_unqualified_name();
    let body = if c.has_data_products() {
        let mut cases: Vec<Line> = c
            .containers_by_id
            .iter()
            .flat_map(|(_, container)| {
                let name = container.get_name();
                flines!(
                    "case ContainerId::{name}:
                    |  // Set the priority
                    |  container.setPriority(ContainerPriority::{name});
                    |  // Call the handler
                    |  this->dpRecv_{name}_handler(container, status.e);
                    |  break;"
                )
            })
            .collect();
        cases.extend(lines(
            "default:
            |  FW_ASSERT(false);
            |  break;",
        ));
        let mut body = lines(
            "DpContainer container;
            |if (status == Fw::Success::SUCCESS) {
            |  container = DpContainer(id, buffer, this->getIdBase());
            |}
            |// Convert global id to local id
            |const FwDpIdType idBase = this->getIdBase();
            |FW_ASSERT(
            |  id >= idBase,
            |  static_cast<FwAssertArgType>(id),
            |  static_cast<FwAssertArgType>(idBase)
            |);
            |const FwDpIdType localId = id - idBase;
            |// Switch on the local id",
        );
        body.extend(wrap_in_switch("localId", cases));
        body
    } else {
        lines(
            "(void) portNum;
            |(void) id;
            |(void) buffer;
            |(void) status;
            |// No data products defined",
        )
    };
    function_class_member(
        Some(format!("Handler implementation for {port_name}")),
        format!("{port_name}_handler"),
        vec![
            param("const FwIndexType", "portNum", "The port number"),
            param("FwDpIdType", "id", "The container id"),
            param("const Fw::Buffer&", "buffer", "The buffer"),
            param("const Fw::Success&", "status", "The buffer status"),
        ],
        CppType::new("void"),
        body,
        SvQualifier::NonSv,
    )
}

fn id_enum(comment: &str, name: &str, underlying: &str, constants: Vec<Line>) -> Vec<ClassMember> {
    if constants.is_empty() {
        return vec![];
    }
    let mut content = write_doxygen_comment(comment);
    content.extend(wrap_in_named_struct(
        name,
        wrap_in_named_enum(&format!("T : {underlying}"), constants),
    ));
    vec![lines_class_member(content, LinesOutput::Hpp)]
}

fn get_container_ids(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let constants = c
        .containers_by_id
        .iter()
        .flat_map(|(id, container)| {
            write_enum_constant(container.get_name(), id, None, Radix::Decimal)
        })
        .collect();
    id_enum("The container ids", "ContainerId", "FwDpIdType", constants)
}

fn get_container_priorities(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let constants = c
        .containers_by_id
        .iter()
        .flat_map(|(_, container)| {
            let priority = container.default_priority.clone().unwrap_or_default();
            write_enum_constant(container.get_name(), &priority, None, Radix::Decimal)
        })
        .collect();
    id_enum(
        "The container default priorities",
        "ContainerPriority",
        "FwDpPriorityType",
        constants,
    )
}

fn get_record_ids(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    let constants = c
        .records_by_id
        .iter()
        .flat_map(|(id, record)| write_enum_constant(record.get_name(), id, None, Radix::Decimal))
        .collect();
    id_enum("The record ids", "RecordId", "FwDpIdType", constants)
}

/// The `DpContainer` inner class.
fn get_container(c: &ComponentCppWriterUtils) -> Vec<ClassMember> {
    if !c.has_data_products() {
        return vec![];
    }
    let mut members = vec![
        lines_class_member(write_access_tag("public"), LinesOutput::Hpp),
        constructor_class_member(
            Some("Constructor with custom initialization".to_string()),
            vec![
                param("FwDpIdType", "id", "The container id"),
                param("const Fw::Buffer&", "buffer", "The packet buffer"),
                param("FwDpIdType", "baseId", "The component base id"),
            ],
            vec![
                "Fw::DpContainer(id, buffer)".to_string(),
                "m_baseId(baseId)".to_string(),
            ],
            vec![],
        ),
        constructor_class_member(
            Some("Constructor with default initialization".to_string()),
            vec![],
            vec!["Fw::DpContainer()".to_string(), "m_baseId(0)".to_string()],
            vec![],
        ),
        lines_class_member(write_access_tag("public"), LinesOutput::Hpp),
    ];
    members.extend(c.records_by_name.iter().map(|(_, record)| {
        if record.is_array {
            array_record_serialize_fn(c, record.get_name(), &record.record_type)
        } else {
            single_record_serialize_fn(c, record.get_name(), &record.record_type)
        }
    }));
    members.push(lines_class_member(
        lines(
            "
            |FwDpIdType getBaseId() const { return this->m_baseId; }
            |
            |void setBaseId(FwDpIdType baseId) { this->m_baseId = baseId; }",
        ),
        LinesOutput::Hpp,
    ));
    members.push(lines_class_member(
        [
            write_access_tag("private"),
            write_doxygen_comment("The component base id"),
            lines("FwDpIdType m_baseId;"),
        ]
        .concat(),
        LinesOutput::Hpp,
    ));
    vec![ClassMember::Class(Class {
        comment: Some("A data product container".to_string()),
        name: "DpContainer".to_string(),
        superclass_decls: Some("public Fw::DpContainer".to_string()),
        members,
        is_final: false,
    })]
}

fn serialize_fn_comment(name: &str) -> Option<String> {
    Some(format!(
        "Serialize a {name} record into the packet buffer\n\\return The serialize status"
    ))
}

fn single_record_serialize_fn(
    c: &ComponentCppWriterUtils,
    name: &str,
    t: &Arc<Type>,
) -> ClassMember {
    let type_name = type_cpp_writer::get_name(c.s, t);
    // A string is passed as a StringBase, a primitive value by value
    let param_type = match **t {
        Type::String(_) => "const Fw::StringBase&".to_string(),
        _ if is_primitive(t) => type_name.clone(),
        _ => format!("const {type_name}&"),
    };
    let underlying = crate::cpp_writer_state::representation_type(t);
    let compute_size_delta = match &*underlying {
        Type::String(size) => format!(
            "const FwSizeType stringSize = {};
            |const FwSizeType sizeDelta =
            |  sizeof(FwDpIdType) +
            |  elt.serializedTruncatedSize(stringSize);",
            write_string_size(c.s, size)
        ),
        Type::Array(_) | Type::Struct(_) | Type::Vector(_) => "const FwSizeType sizeDelta =
            |  sizeof(FwDpIdType) +
            |  elt.serializedSize();"
            .to_string(),
        _ => format!(
            "const FwSizeType sizeDelta =
            |  sizeof(FwDpIdType) +
            |  {};",
            write_static_serialized_size_expr(c.s, t, &type_name)
        ),
    };
    // A string is serialized truncated to its size
    let serial_expr = match &*underlying {
        Type::String(_) => "elt.serializeTo(this->m_dataBuffer, stringSize)",
        _ => "this->m_dataBuffer.serializeFrom(elt)",
    };
    let body = flines!(
        "{compute_size_delta}
        |Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
        |if (this->m_dataBuffer.getSize() + sizeDelta <= this->m_dataBuffer.getCapacity()) {{
        |  const FwDpIdType id = this->m_baseId + RecordId::{name};
        |  status = this->m_dataBuffer.serializeFrom(id);
        |  FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
        |  status = {serial_expr};
        |  FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
        |  this->m_dataSize += sizeDelta;
        |}}
        |else {{
        |  status = Fw::FW_SERIALIZE_NO_ROOM_LEFT;
        |}}
        |return status;"
    );
    function_class_member(
        serialize_fn_comment(name),
        format!("serializeRecord_{name}"),
        vec![param(&param_type, "elt", "The element")],
        CppType::new("Fw::SerializeStatus"),
        body,
        SvQualifier::NonSv,
    )
}

fn array_record_serialize_fn(
    c: &ComponentCppWriterUtils,
    name: &str,
    t: &Arc<Type>,
) -> ClassMember {
    let type_name = type_cpp_writer::get_name(c.s, t);
    let underlying = crate::cpp_writer_state::representation_type(t);
    let param_type = match &*underlying {
        Type::String(_) => "const Fw::StringBase**".to_string(),
        _ => format!("const {type_name}*"),
    };
    let compute_size_delta = match &*underlying {
        Type::String(size) => format!(
            "const FwSizeType stringSize = {};
            |FwSizeType sizeDelta =
            |  sizeof(FwDpIdType) +
            |  sizeof(FwSizeStoreType);
            |for (FwSizeType i = 0; i < size; i++) {{
            |  const Fw::StringBase *const sbPtr = array[i];
            |  FW_ASSERT(sbPtr != nullptr);
            |  sizeDelta += sbPtr->serializedTruncatedSize(stringSize);
            |}}",
            write_string_size(c.s, size)
        ),
        Type::Array(_) | Type::Struct(_) | Type::Vector(_) => "FwSizeType sizeDelta =
            |  sizeof(FwDpIdType) + sizeof(FwSizeStoreType);
            |for (FwSizeType i = 0; i < size; i++) {
            |  sizeDelta += array[i].serializedSize();
            |}"
        .to_string(),
        _ => {
            let elt_size = if is_primitive(t) {
                format!("sizeof({type_name})")
            } else {
                format!("{type_name}::SERIALIZED_SIZE")
            };
            format!(
                "const FwSizeType sizeDelta =
                |  sizeof(FwDpIdType) +
                |  sizeof(FwSizeStoreType) +
                |  size * {elt_size};"
            )
        }
    };
    let serialize_elts = match &*underlying {
        // An array of U8 is serialized as a block
        Type::PrimitiveInt(fpp_ast::IntegerKind::U8) => {
            "  status = this->m_dataBuffer.serializeFrom(array, size, Fw::Serialization::OMIT_LENGTH);
            |  FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));"
        }
        Type::String(_) => {
            "  for (FwSizeType i = 0; i < size; i++) {
            |    const Fw::StringBase *const sbPtr = array[i];
            |    FW_ASSERT(sbPtr != nullptr);
            |    status = sbPtr->serializeTo(this->m_dataBuffer, stringSize);
            |    FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |  }"
        }
        _ => {
            "  for (FwSizeType i = 0; i < size; i++) {
            |    status = this->m_dataBuffer.serializeFrom(array[i]);
            |    FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
            |  }"
        }
    };
    let body = flines!(
        "FW_ASSERT(array != nullptr);
        |// Compute the size delta
        |{compute_size_delta}
        |// Serialize the elements if they will fit
        |Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
        |if ((this->m_dataBuffer.getSize() + sizeDelta) <= this->m_dataBuffer.getCapacity()) {{
        |  const FwDpIdType id = this->m_baseId + RecordId::{name};
        |  status = this->m_dataBuffer.serializeFrom(id);
        |  FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
        |  status = this->m_dataBuffer.serializeSize(size);
        |  FW_ASSERT(status == Fw::FW_SERIALIZE_OK, static_cast<FwAssertArgType>(status));
        |{serialize_elts}
        |  this->m_dataSize += sizeDelta;
        |}}
        |else {{
        |  status = Fw::FW_SERIALIZE_NO_ROOM_LEFT;
        |}}
        |return status;"
    );
    let array_comment = match **t {
        Type::String(_) => "An array of pointers to StringBase objects".to_string(),
        _ => format!("An array of {type_name} elements"),
    };
    function_class_member(
        serialize_fn_comment(name),
        format!("serializeRecord_{name}"),
        vec![
            param(&param_type, "array", &array_comment),
            param("FwSizeType", "size", "The array size"),
        ],
        CppType::new("Fw::SerializeStatus"),
        body,
        SvQualifier::NonSv,
    )
}
