//! The productions of the grammar, in the order of `syntax/Parser.scala`.
//!
//! Each production is a method named after its Scala production; a local
//! definition of a Scala production is a nested function. The Scala
//! production is quoted where its structure is not obvious from the code.
//! `p ~! q` commits to `q`, so every `.commit(self)` here stands for a `!`
//! in the Scala production.
//!
//! The productions are grouped as the sections of that file are, one module
//! for each area of the grammar; within a module they keep its order.

use super::Parser;

mod common;
mod component;
mod definition;
mod expr;
mod state_machine;
mod template;
mod topology;

type P<'a> = Parser<'a>;

#[cfg(test)]
mod parser_spec;
