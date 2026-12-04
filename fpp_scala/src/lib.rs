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
//!
//! The port follows the Scala library that the reference tools ship (3.9.0:
//! `library.properties` in `fpp.jar`; `scala/util/hashing/MurmurHash3.scala`,
//! `scala/collection/immutable/{Set,Map,HashSet,HashMap}.scala`). The tests
//! compare it with tables printed by that library, regenerated with:
//!
//! ```sh
//! scripts/fetch-reference.sh
//! javac -cp target/reference/bin/fpp.jar -d target/oracle scripts/scala-oracle/*.java
//! python3 scripts/scala-oracle/hash-cases.py > fpp_scala/tests/hashes.cases
//! java -cp target/reference/bin/fpp.jar:target/oracle Hashes \
//!     < fpp_scala/tests/hashes.cases > fpp_scala/tests/hashes.expected
//! python3 scripts/scala-oracle/collection-cases.py > fpp_scala/tests/collection_order.cases
//! java -cp target/reference/bin/fpp.jar:target/oracle CollectionOrder \
//!     < fpp_scala/tests/collection_order.cases > fpp_scala/tests/collection_order.expected
//! ```

pub mod collections;
pub mod hash;

#[cfg(test)]
mod tests;
