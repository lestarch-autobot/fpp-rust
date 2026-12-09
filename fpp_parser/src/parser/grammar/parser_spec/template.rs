//! The tests of the productions of `grammar/template.rs`

use super::*;

#[test]
fn spec_template_expand_ok() {
    parse_all_ok(
        |p| p.spec_template_expand(),
        &[
            "expand T",
            "expand T { constant a = 0 }",
            "expand M.T()",
            "expand M.T() { constant a = 0 }",
            "expand M.T(constant 1)",
            "expand M.T(constant 1) { constant a = 0 }",
            "expand M.T(constant 1, constant 2)",
            "expand M.T(constant 1, constant 2) { constant a = 0 }",
            "expand M.T(constant 1, constant 2, instance mod.$instance)",
            "expand M.T(constant 1, constant 2, instance mod.$instance) { constant a = 0 }",
            "expand M.T(constant 1, constant 2, instance .mod.$instance, type Type.Name)",
            "expand M.T(constant 1, constant 2, instance .mod.$instance, type Type.Name) { constant a = 0 }",
            "expand M.T(constant 1, instance .inst1, type U32)",
            "expand M.T(constant 1, instance .inst1, type U32) { constant a = 0 }",
            "expand M.T(constant 1, constant 2, constant {member=1}, constant [1, 2])",
            "expand M.T(constant 1, constant 2, constant {member=1}, constant [1, 2]) { constant a = 0 }",
        ],
    );
}

#[test]
fn template_ok() {
    parse_all_ok(
        trans_unit,
        &[
            "module template T {}",
            "module template T() {}",
            "module template T(constant c: U32, instance i: I, type Ty) {}",
            "
        module template T(
          constant c: U32,
          type Ty,
          instance i: Interface
        ) {
        }
        ",
            "
        module template T(
          constant c: U32,
          type Ty,
          instance i: Interface
        ) {
          array a = [3] Ty
        }
        ",
            "
        module template T(
          constant c: U32
          instance i: Interface
          type Ty
        ) {
        }
        ",
            "
        module template T(
          constant c: U32,
          instance i: Interface,
          type Ty
        ) {
          instance inst: Comp base id 0x100
          topology Top {
            instance i
            instance inst
          }
        }
        expand T(constant 1, instance inst1, type U32)
        ",
            // Newline-separated argument list with no commas
            "
        expand T(
          constant 1
          instance inst1
          type U32
        )
        ",
            // An expansion with an empty argument list. A template argument list is
            // an element sequence, and an element sequence may be empty, so this is
            // legal and means the same thing as 'expand T'.
            "expand T()",
            // Annotations on template parameters
            "
        module template T(
          @ Constant parameter
          constant c: U32 @< Constant parameter
          @ Instance parameter
          instance i: Interface @< Instance parameter
          @ Type parameter
          type Ty @< Type parameter
        ) {
        }
        ",
            // A trailing comma on the last element of a parameter list or an
            // argument list. An element sequence permits terminating punctuation on
            // its last element: see docs/spec/Element-Sequences.adoc.
            "
        module template T(
          constant c: U32,
          instance i: Interface,
          type Ty,
        ) {
        }
        expand T(
          constant 1,
          instance inst1,
          type U32,
        )
        ",
            // Escaped reserved words as the names of a template, its parameters,
            // and the definitions in its body
            "
        module template $template(
          constant $constant: U32
          instance $instance: Interface
          type $type
        ) {
          constant $expand = $constant
        }
        expand $template(constant 1, instance inst1, type U32)
        ",
            // A qualified template name
            "expand A.B.T(constant 1)",
        ],
    );
}

#[test]
fn template_error() {
    parse_all_error(
        trans_unit,
        &[
            // A template argument must begin with 'constant', 'instance', or
            // 'type'. Omitting the prefix appeared in the specification's own
            // worked example.
            "expand T(1)",
            "expand T(U32)",
            "expand T(constant 1, 2)",
            // A constant template argument must have an expression
            "expand T(constant)",
            // An expansion must name a template
            "expand",
            // A template parameter must begin with 'constant', 'instance', or
            // 'type'
            "module template T(c: U32) {}",
            // A constant template parameter must have a type
            "module template T(constant c) {}",
            // An instance template parameter must have an interface
            "module template T(instance i) {}",
            // A type template parameter may not have a type
            "module template T(type Ty: U32) {}",
            // A template definition must have an identifier
            "module template {}",
            // A template definition must have a body
            "module template T",
            // A template location specifier must have a name and a file
            "locate template at \"c.fpp\"",
            "locate template T",
        ],
    );
}
