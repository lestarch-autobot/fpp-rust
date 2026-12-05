//! Translates F Prime XML models to FPP source.
//!
//! Ports `codegen/XmlFppWriter/` of the Scala implementation.

mod array_xml_fpp_writer;
pub mod collator;
mod component_xml_fpp_writer;
mod enum_xml_fpp_writer;
mod formal_params_xml_fpp_writer;
mod java;
mod port_xml_fpp_writer;
mod struct_xml_fpp_writer;
mod tlm_packet_set_xml_fpp_writer;
mod topology_xml_fpp_writer;
pub mod xml;
pub mod xml_fpp_writer;
