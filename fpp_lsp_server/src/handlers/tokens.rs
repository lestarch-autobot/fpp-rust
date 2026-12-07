//! Semantic tokens and pulled diagnostics.

use super::parse_text_document;
use crate::global_state::GlobalState;
use crate::lsp;
use crate::lsp::utils::semantic_token_delta;
use anyhow::Result;
use lsp_types::{
    DocumentDiagnosticReportResult, SemanticTokensFullDeltaResult, SemanticTokensRangeResult,
    SemanticTokensResult,
};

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

pub fn handle_document_diagnostics(
    state: &mut GlobalState,
    request: lsp_types::DocumentDiagnosticParams,
) -> Result<DocumentDiagnosticReportResult> {
    Ok(DocumentDiagnosticReportResult::Report(
        lsp_types::DocumentDiagnosticReport::Full(lsp_types::RelatedFullDocumentDiagnosticReport {
            full_document_diagnostic_report: lsp_types::FullDocumentDiagnosticReport {
                items: state.diagnostics.get(request.text_document.uri.as_str()),
                ..Default::default()
            },
            ..Default::default()
        }),
    ))
}
