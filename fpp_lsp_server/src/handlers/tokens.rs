//! Semantic tokens and pulled diagnostics.

use super::parse_text_document;
use crate::global_state::GlobalState;
use crate::lsp;
use crate::lsp::utils::semantic_token_delta;
use anyhow::Result;
use lsp_types::{SemanticTokensFullDeltaResult, SemanticTokensRangeResult, SemanticTokensResult};

pub fn handle_semantic_tokens_full(
    state: &mut GlobalState,
    request: lsp_types::SemanticTokensParams,
) -> Result<Option<SemanticTokensResult>> {
    let start = std::time::Instant::now();
    let (text, src, parse) = parse_text_document(state, &request.text_document.uri)?;
    let parsed = start.elapsed();
    let semantic_tokens = lsp::semantic_tokens::compute(state, src, &text, &parse).finish(None);
    tracing::info!(
        uri = %request.text_document.uri.as_str(),
        text_len = text.len(),
        token_count = semantic_tokens.data.len(),
        parse = format_args!("{:0.2?}", parsed),
        total = format_args!("{:0.2?}", start.elapsed()),
        "semantic tokens full"
    );

    // Unconditionally cache the tokens
    state
        .semantic_tokens
        .insert(request.text_document.uri, semantic_tokens.clone());

    Ok(Some(semantic_tokens.into()))
}

pub fn handle_semantic_tokens_range(
    state: &GlobalState,
    request: lsp_types::SemanticTokensRangeParams,
) -> Result<Option<SemanticTokensRangeResult>> {
    let (text, src, parse) = parse_text_document(state, &request.text_document.uri)?;

    let tokens = lsp::semantic_tokens::compute(state, src, &text, &parse);
    let range = tokens.text_range(request.range)?;
    Ok(Some(SemanticTokensRangeResult::Tokens(
        tokens.finish(Some(range)),
    )))
}

pub fn handle_semantic_tokens_full_delta(
    state: &mut GlobalState,
    request: lsp_types::SemanticTokensDeltaParams,
) -> Result<Option<SemanticTokensFullDeltaResult>> {
    let start = std::time::Instant::now();
    let (text, src, parse) = parse_text_document(state, &request.text_document.uri)?;

    let semantic_tokens = lsp::semantic_tokens::compute(state, src, &text, &parse).finish(None);

    let cached_tokens = state.semantic_tokens.remove(&request.text_document.uri);

    if let Some(
        cached_tokens @ lsp_types::SemanticTokens {
            result_id: Some(prev_id),
            ..
        },
    ) = &cached_tokens
        && *prev_id == request.previous_result_id
    {
        let delta = semantic_token_delta(cached_tokens, &semantic_tokens);
        tracing::info!(
            uri = %request.text_document.uri.as_str(),
            text_len = text.len(),
            token_count = semantic_tokens.data.len(),
            edits = delta.edits.len(),
            total = format_args!("{:0.2?}", start.elapsed()),
            "semantic tokens delta"
        );
        state
            .semantic_tokens
            .insert(request.text_document.uri, semantic_tokens);
        return Ok(Some(delta.into()));
    }

    // Clone first to keep the lock short
    let semantic_tokens_clone = semantic_tokens.clone();
    state
        .semantic_tokens
        .insert(request.text_document.uri, semantic_tokens_clone);

    Ok(Some(semantic_tokens.into()))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::navigation_sweep_tests::{scratch, workspace};
    use lsp_types::*;
    use std::str::FromStr;

    /// (line, first character, one past the last, type, modifiers) of each
    /// token of an answer
    fn absolute(tokens: &[SemanticToken]) -> Vec<(u32, u32, u32, u32, u32)> {
        let (mut line, mut start) = (0, 0);
        (tokens.iter())
            .map(|token| {
                if token.delta_line > 0 {
                    start = 0;
                }
                line += token.delta_line;
                start += token.delta_start;
                (
                    line,
                    start,
                    start + token.length,
                    token.token_type,
                    token.token_modifiers_bitset,
                )
            })
            .collect()
    }

    /// The tokens of a range are exactly the full tokens of the document
    /// that have a character in it: a token that the range cuts is whole,
    /// one that only touches it at its start or its end is not one, and an
    /// empty range has none (`docs/lsp-navigation.md`). Every range of the
    /// model between two of its positions is asked.
    #[test]
    fn the_tokens_of_a_range_are_the_full_tokens_with_a_character_in_it() {
        let model = "module M {\n  constant abc = 12\n\n  type T\n  array A = [3] T\n}\n";
        let directory = scratch("range-tokens");
        std::fs::write(directory.join("a.fpp"), model).unwrap();
        let mut state = workspace(&directory);
        let uri = crate::uri::from_file_path(directory.join("a.fpp")).unwrap();
        let text_document = TextDocumentIdentifier {
            uri: Uri::from_str(&uri).unwrap(),
        };
        let full = handle_semantic_tokens_full(
            &mut state,
            SemanticTokensParams {
                text_document: text_document.clone(),
                work_done_progress_params: Default::default(),
                partial_result_params: Default::default(),
            },
        );
        let Ok(Some(SemanticTokensResult::Tokens(full))) = full else {
            panic!("{full:?}")
        };
        let full = absolute(&full.data);
        assert!(full.len() >= 7, "{full:?}");
        // Every position of the model, and one past the end of each line
        let positions: Vec<Position> = (model.lines().enumerate())
            .flat_map(|(line, text)| {
                (0..=text.len() as u32 + 1).map(move |character| Position {
                    line: line as u32,
                    character,
                })
            })
            .collect();
        let (mut asked, mut cut, mut touched, mut none, mut all) = (0, 0, 0, 0, 0);
        for (index, start) in positions.iter().enumerate() {
            for end in &positions[index..] {
                let answer = handle_semantic_tokens_range(
                    &state,
                    SemanticTokensRangeParams {
                        text_document: text_document.clone(),
                        range: Range {
                            start: *start,
                            end: *end,
                        },
                        work_done_progress_params: Default::default(),
                        partial_result_params: Default::default(),
                    },
                );
                let Ok(Some(SemanticTokensRangeResult::Tokens(answer))) = answer else {
                    panic!("{start:?}..{end:?}: {answer:?}")
                };
                // A token is on one line: it has a character in the range
                // when it starts before the end of the range and ends after
                // its start; an empty range has no character
                let expected: Vec<_> = (full.iter().copied())
                    .filter(|&(line, from, to, _, _)| {
                        start != end
                            && (line, from) < (end.line, end.character)
                            && (line, to) > (start.line, start.character)
                    })
                    .collect();
                assert_eq!(absolute(&answer.data), expected, "{start:?}..{end:?}");
                asked += 1;
                none += usize::from(expected.is_empty());
                all += usize::from(expected.len() == full.len());
                cut += usize::from(expected.iter().any(|&(line, from, to, _, _)| {
                    (line, from) < (start.line, start.character)
                        || (line, to) > (end.line, end.character)
                }));
                touched += usize::from(full.iter().any(|&(line, from, to, _, _)| {
                    start != end
                        && ((line, to) == (start.line, start.character)
                            || (line, from) == (end.line, end.character))
                }));
            }
        }
        // The cases are there: a range that cuts a token, one that a token
        // only touches, one without a token, the whole document
        assert!(asked > 1000, "{asked}");
        assert!(
            cut > 100 && touched > 100 && none > 50,
            "{cut} {touched} {none}"
        );
        assert!(all >= 1, "{all}");
    }
}
