//! Emulation of the Scala runtime where it decides the output of the
//! reference implementation: hash codes ([`hash`]) and the iteration order
//! of immutable hashed collections ([`collections`]).
//!
//! The Scala tools keep parts of their data in immutable sets and maps and
//! write them, or report the first error found in them, in iteration order.
//! That order is a pure function of the hash codes of the elements and of
//! the order of insertion, so it is reproduced here. The hashes of the
//! syntax tree and of the semantic objects are built from these functions
//! where those types live (`fpp_ast::scala_hash`, `fpp_analysis`).

pub mod collections;
pub mod hash;

#[cfg(test)]
mod tests;
