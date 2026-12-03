//! Writes an FPP annotation as C++ comments (`AnnotationCppWriter.scala`).

use fpp_codegen::{Line, line};
use fpp_core::Annotated;

/// The lines of an annotation: the pre-annotation, then the post-annotation.
fn annotation_lines(a: &impl Annotated) -> Vec<String> {
    let mut lines = a.pre_annotation();
    lines.extend(a.post_annotation());
    lines
}

/// Write an annotation as a Doxygen comment before a declaration.
pub fn write_pre_comment(a: &impl Annotated) -> Vec<Line> {
    annotation_lines(a)
        .iter()
        .map(|s| line(format!("//! {s}")))
        .collect()
}

/// Write an annotation as a Doxygen comment after a declaration.
pub fn write_post_comment(a: &impl Annotated) -> Vec<Line> {
    annotation_lines(a)
        .iter()
        .map(|s| line(format!("//!< {s}")))
        .collect()
}

/// An annotation as a newline-separated string; `None` if it is empty.
pub fn as_string_opt(a: &impl Annotated) -> Option<String> {
    let lines = annotation_lines(a);
    if lines.is_empty() {
        None
    } else {
        Some(lines.join("\n"))
    }
}

/// An annotation as a newline-separated string.
pub fn as_string(a: &impl Annotated) -> String {
    as_string_opt(a).unwrap_or_default()
}
