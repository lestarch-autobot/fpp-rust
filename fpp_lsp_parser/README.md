# FPP lossless syntax tree

This crate makes the lossless syntax tree (_not_ the abstract syntax tree) of
an FPP text: every token, comment, blank and line continuation is in the
tree, so the source text can be recreated from it. The formatter and the
language server (semantic highlighting, edits, completion context) work on
this tree.

There is no grammar here. The one FPP parser, `fpp_parser`, records where
each syntax node opens and closes while it parses
(`fpp_parser::parse_syntax`, with error recovery); `src/shared.rs` turns
those events and the tokens of `fpp_lexer` into a tree. The compiler tools
call the same parser without recording.

The tree is a red/green tree of [Rowan](https://github.com/rust-analyzer/rowan);
the helper and builder code at the top level of the crate follows that of
Rust Analyzer.
