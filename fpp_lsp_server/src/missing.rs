//! The name that is not written yet never reaches the client.
//!
//! While a name is being typed its definition is read with a synthetic
//! name, [`fpp_parser::MISSING_NAME`], so that the definition around the
//! cursor is still analyzed (`fpp_parser::parse_with_missing_name`). That
//! name is not a name of the model. This is the one place that takes it out
//! of what the server says: every answer passes through [`answer`] (the
//! dispatcher has no other way to make a response), and every diagnostic
//! through [`names_it`] before it is kept.

use serde_json::Value;

/// The requests whose answer is the text of the document itself, which may
/// hold the characters of the synthetic name in a comment or a string: the
/// formatter moves the user's text and never prints a name of the analysis.
const TEXT_OF_THE_DOCUMENT: [&str; 1] = ["textDocument/formatting"];

/// What a diagram that is one text (a state machine, in Mermaid) answers
/// when an element of it has no name yet
pub(crate) const UNNAMED_ELEMENT: &str =
    "an element of this diagram has no name yet: the diagram is drawn once the name is written";

/// Whether `text` holds the synthetic name
pub(crate) fn names_it(text: &str) -> bool {
    text.contains(fpp_parser::MISSING_NAME)
}

/// The answer to a request of `method`, without what holds the synthetic
/// name: an element of a list is left out (a diagram element, a port, an
/// edge to it, a link, a location), and an answer that is one thing (a
/// hover) is no answer, `null`. `Err` for an answer that is one text.
pub(crate) fn answer(method: &str, mut result: Value) -> Result<Value, &'static str> {
    if TEXT_OF_THE_DOCUMENT.contains(&method) {
        return Ok(result);
    }
    match remove(&mut result) {
        false => Ok(result),
        true if result.is_string() => Err(UNNAMED_ELEMENT),
        true => Ok(Value::Null),
    }
}

/// Removes the elements of the lists of `value` that hold the synthetic
/// name. True if `value` holds it outside of a list.
fn remove(value: &mut Value) -> bool {
    // Not recursive: an answer is as deep as the model (document symbols
    // are not answered, but a diagram nests)
    let mut names = false;
    let mut work: Vec<(&mut Value, bool)> = vec![(value, true)];
    while let Some((value, top)) = work.pop() {
        match value {
            Value::String(text) => names |= top && names_it(text),
            Value::Array(elements) => {
                elements.retain(|element| !holds(element));
                work.extend(elements.iter_mut().map(|element| (element, false)));
            }
            Value::Object(fields) => {
                names |= top && fields.keys().any(|key| names_it(key));
                work.extend(fields.values_mut().map(|field| (field, top)));
            }
            Value::Null | Value::Bool(_) | Value::Number(_) => {}
        }
    }
    names
}

/// Whether `value` holds the synthetic name outside of the lists in it
fn holds(value: &Value) -> bool {
    let mut work = vec![value];
    while let Some(value) = work.pop() {
        match value {
            Value::String(text) if names_it(text) => return true,
            Value::Object(fields) => {
                if fields.keys().any(|key| names_it(key)) {
                    return true;
                }
                work.extend(fields.values());
            }
            _ => {}
        }
    }
    false
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    const NAME: &str = fpp_parser::MISSING_NAME;

    #[test]
    fn an_element_that_names_it_is_left_out() {
        let diagram = json!({"id": "M.C", "children": [
            {"id": "M.C#p", "children": [{"id": "M.C#p#label", "text": "p"}]},
            {"id": format!("M.C#{NAME}"), "children": [{"text": NAME}]},
            {"id": "M.C#q", "children": [{"id": "x", "text": format!("{NAME}.T")}, {"text": "q"}]},
        ]});
        let kept = json!({"id": "M.C", "children": [
            {"id": "M.C#p", "children": [{"id": "M.C#p#label", "text": "p"}]},
            {"id": "M.C#q", "children": [{"text": "q"}]},
        ]});
        assert_eq!(answer("fpp/diagram", diagram), Ok(kept));
    }

    #[test]
    fn an_answer_that_is_one_thing_is_no_answer() {
        let hover = json!({"contents": {"kind": "markdown", "value": format!("(Enum) {NAME}.A")}});
        assert_eq!(answer("textDocument/hover", hover), Ok(Value::Null));
        let mermaid = json!(format!("stateDiagram-v2\n  state {NAME}\n"));
        assert_eq!(answer("fpp/diagram", mermaid), Err(UNNAMED_ELEMENT));
        assert_eq!(answer("textDocument/hover", json!(null)), Ok(json!(null)));
    }

    #[test]
    fn the_text_of_the_document_is_kept() {
        let edits = json!([{"newText": format!("@ {NAME}\n")}]);
        assert_eq!(answer("textDocument/formatting", edits.clone()), Ok(edits));
    }
}
