use crate::analysis::Task;
use crate::dispatcher::RequestDispatcher;
use crate::global_state::GlobalState;
use crate::{handlers, lsp_ext};
use lsp_server::Request;

impl GlobalState {
    /// Handles a request.
    pub(crate) fn on_request(&mut self, req: Request) {
        let mut dispatcher = RequestDispatcher {
            req: Some(req),
            global_state: self,
        };

        use lsp_types::request as lsp_request;

        #[rustfmt::skip]
        dispatcher
            .on_mut::<lsp_request::Shutdown>(|s, ()| {
                s.shutdown_requested = true;
                Ok(())
            })
            // Request handlers that must run on the main thread
            // because they mutate GlobalState:
            .on_mut::<lsp_ext::SupervisorSync>(|_, ()| Ok(()))
            .on_mut::<lsp_ext::Fault>(handlers::handle_fault)
            .on_run_task::<lsp_ext::ReloadWorkspace>(|_| Ok(Task::ReloadWorkspace))
            .on::<lsp_ext::Diagram>(handlers::handle_diagram)
            .on::<lsp_ext::DiagramElements>(handlers::handle_diagram_elements)
            .on::<lsp_request::Completion>(handlers::handle_completion)
            .on_mut::<lsp_request::SemanticTokensFullRequest>(handlers::handle_semantic_tokens_full)
            .on_mut::<lsp_request::SemanticTokensFullDeltaRequest>(handlers::handle_semantic_tokens_full_delta)
            .on::<lsp_request::SemanticTokensRangeRequest>(handlers::handle_semantic_tokens_range)
            .on_mut::<lsp_request::DocumentDiagnosticRequest>(handlers::handle_document_diagnostics)
            .on::<lsp_request::DocumentLinkRequest>(handlers::handle_document_link_request)
            .on::<lsp_request::DocumentLinkResolve>(handlers::handle_document_link_resolve)
            .on::<lsp_request::GotoDefinition>(handlers::handle_goto_definition)
            .on::<lsp_request::HoverRequest>(handlers::handle_hover)
            .on::<lsp_request::CodeActionRequest>(handlers::handle_code_action)
            .on::<lsp_request::References>(handlers::handle_references)
            .on::<lsp_request::Formatting>(handlers::handle_formatting)
            .on::<lsp_request::RangeFormatting>(handlers::handle_range_formatting)
            .finish();
    }
}
