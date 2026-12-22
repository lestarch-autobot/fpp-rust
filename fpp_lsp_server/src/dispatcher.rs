//! See [RequestDispatcher].
use serde::{Serialize, de::DeserializeOwned};
use std::{fmt::Debug, panic};

use crate::global_state::{GlobalState, Task};

/// A visitor for routing a raw JSON request to an appropriate handler function.
///
/// Most requests are read-only and async and are handled on the threadpool
/// (`on` method).
///
/// Some read-only requests should be handled `on`. These are typically typing-related
/// requests.
///
/// Some requests modify the state, and are run on the main thread to get
/// `&mut` (`on_mut`).
///
/// Read-only requests are wrapped into `catch_unwind` ([`contained`]) -- they
/// don't modify the state, so it's OK to recover from their failures.
pub(crate) struct RequestDispatcher<'a> {
    pub(crate) req: Option<lsp_server::Request>,
    pub(crate) global_state: &'a mut GlobalState,
}

impl RequestDispatcher<'_> {
    /// Dispatches the request onto the current thread, given full access to
    /// mutable global state. Unlike all other methods here, this one isn't
    /// guarded by `catch_unwind`, so, please, don't make bugs :-)
    pub(crate) fn on_mut<R>(
        &mut self,
        f: fn(&mut GlobalState, R::Params) -> anyhow::Result<R::Result>,
    ) -> &mut Self
    where
        R: lsp_types::request::Request,
        R::Params: DeserializeOwned + panic::UnwindSafe + Debug,
        R::Result: Serialize,
    {
        let (req, params) = match self.parse::<R>() {
            Some(it) => it,
            None => return self,
        };
        let _guard =
            tracing::debug_span!("request", method = ?req.method, "request_id" = ?req.id).entered();
        tracing::debug!(?params);
        let global_state = &mut *self.global_state;
        let result = contained(|| f(global_state, params));
        if let Some(response) = result_to_response::<R>(req.id, result) {
            self.global_state.respond(response);
        }

        self
    }

    pub(crate) fn on_run_task<R>(&mut self, t: fn(R::Params) -> anyhow::Result<Task>) -> &mut Self
    where
        R: lsp_types::request::Request,
        R::Params: DeserializeOwned + panic::UnwindSafe + Debug + Clone,
        R::Result: Serialize,
    {
        let (req, params) = match self.parse::<R>() {
            Some(it) => it,
            None => return self,
        };
        let _guard =
            tracing::debug_span!("request", method = ?req.method, "request_id" = ?req.id).entered();
        tracing::debug!(?params);

        match contained(|| t(params)) {
            Ok(task) => self.global_state.task_reply_to(task, req.id.clone()),
            Err(err) => {
                if let Some(response) = result_to_response::<R>(req.id, Err(err)) {
                    self.global_state.respond(response);
                }
            }
        };

        self
    }

    /// Dispatches the request onto the current thread.
    pub(crate) fn on<R>(
        &mut self,
        f: fn(&GlobalState, R::Params) -> anyhow::Result<R::Result>,
    ) -> &mut Self
    where
        R: lsp_types::request::Request,
        R::Params: DeserializeOwned + panic::UnwindSafe + Debug,
        R::Result: Serialize,
    {
        let (req, params) = match self.parse::<R>() {
            Some(it) => it,
            None => return self,
        };
        let _guard =
            tracing::debug_span!("request", method = ?req.method, "request_id" = ?req.id).entered();
        tracing::debug!(?params);
        // Run the read-only handler with the compiler context set on this
        // thread, so analysis reflection APIs (spans, annotations, port
        // lookups) are usable. `run_ref` takes a shared borrow, matching the
        // `&GlobalState` the handler receives.
        let global_state = &*self.global_state;
        let result =
            contained(|| fpp_core::run_ref(&global_state.context, || f(global_state, params)));

        if let Some(response) = result_to_response::<R>(req.id, result) {
            self.global_state.respond(response);
        }

        self
    }

    pub(crate) fn finish(&mut self) {
        if let Some(req) = self.req.take() {
            tracing::error!("unknown request: {:?}", req);
            let response = lsp_server::Response::new_err(
                req.id,
                lsp_server::ErrorCode::MethodNotFound as i32,
                "unknown request".to_owned(),
            );
            self.global_state.respond(response);
        }
    }

    fn parse<R>(&mut self) -> Option<(lsp_server::Request, R::Params)>
    where
        R: lsp_types::request::Request,
        R::Params: DeserializeOwned + Debug,
    {
        let req = self.req.take_if(|it| it.method == R::METHOD)?;
        let res = crate::util::from_json(R::METHOD, &req.params);
        match res {
            Ok(params) => Some((req, params)),
            Err(err) => {
                let response = lsp_server::Response::new_err(
                    req.id,
                    lsp_server::ErrorCode::InvalidParams as i32,
                    err.to_string(),
                );
                self.global_state.respond(response);
                None
            }
        }
    }
}

/// The result of a read-only handler, or an error if the handler panicked: one
/// request that hits a defect is answered with an error, and the server and
/// the documents it holds stay.
/// Runs a handler of a request, of a notification or of a task. A panic in
/// it is a defect of the server, and it ends there: the client gets an
/// internal error for a request, and the main loop goes on.
pub(crate) fn contained<T>(handler: impl FnOnce() -> anyhow::Result<T>) -> anyhow::Result<T> {
    panic::catch_unwind(panic::AssertUnwindSafe(handler)).unwrap_or_else(|panic| {
        // Input that recurses deeper than the bound is refused, not a defect
        match fpp_core::stack::too_deep(&*panic) {
            Some(refusal) => Err(anyhow::Error::new(refusal)),
            None => Err(anyhow::anyhow!(
                "internal error: the request handler panicked"
            )),
        }
    })
}

fn result_to_response<R>(
    id: lsp_server::RequestId,
    result: anyhow::Result<R::Result>,
) -> Option<lsp_server::Response>
where
    R: lsp_types::request::Request,
    R::Params: DeserializeOwned,
    R::Result: Serialize,
{
    match result {
        // Requests are answered one at a time on the main loop, so a
        // `$/cancelRequest` is read only after its request has been answered;
        // answering in full is what LSP asks for in that case.
        Ok(resp) => Some(match answer::<R>(&resp) {
            // Not `Response::new_ok`: it serializes its argument, which
            // would hold the answer twice (a diagram of 65,535 ports)
            Ok(result) => lsp_server::Response {
                id,
                result: Some(result),
                error: None,
            },
            Err(unnamed) => lsp_server::Response::new_err(
                id,
                lsp_server::ErrorCode::RequestFailed as i32,
                unnamed.to_string(),
            ),
        }),
        Err(e) => {
            let (code, message) = refusal(&e);
            Some(lsp_server::Response::new_err(id, code as i32, message))
        }
    }
}

/// What the client is answered for the error `error` of a handler: the only
/// way from an error to a response, so no error names what is not written
/// yet either (a request for the diagram of an element that the client was
/// told before its name was taken out).
pub(crate) fn refusal(error: &anyhow::Error) -> (lsp_server::ErrorCode, String) {
    let message = error.to_string();
    if crate::missing::names_it(&message) {
        return (
            lsp_server::ErrorCode::RequestFailed,
            crate::missing::UNNAMED_ELEMENT.to_string(),
        );
    }
    let code = match error.downcast_ref::<InvalidParams>() {
        Some(_) => lsp_server::ErrorCode::InvalidParams,
        None => lsp_server::ErrorCode::InternalError,
    };
    (code, message)
}

/// What the client is answered for the result `result` of a handler of the
/// request `R`: the only way from a result to a response, so no answer
/// names what is not written yet ([`crate::missing`]).
pub(crate) fn answer<R>(result: &R::Result) -> Result<serde_json::Value, &'static str>
where
    R: lsp_types::request::Request,
    R::Result: Serialize,
{
    // As `lsp_server::Response::new_ok`: a result is always serializable
    let value = serde_json::to_value(result).unwrap_or(serde_json::Value::Null);
    crate::missing::answer(R::METHOD, value)
}

/// The error of a handler whose request names something that does not exist:
/// the fault is the client's, so it is answered as invalid parameters.
#[derive(Debug)]
pub(crate) struct InvalidParams(pub String);

impl std::fmt::Display for InvalidParams {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}

impl std::error::Error for InvalidParams {}

pub(crate) struct NotificationDispatcher<'a> {
    pub(crate) not: Option<lsp_server::Notification>,
    pub(crate) global_state: &'a mut GlobalState,
}

impl NotificationDispatcher<'_> {
    pub(crate) fn on<N>(
        &mut self,
        f: fn(&mut GlobalState, N::Params) -> anyhow::Result<()>,
    ) -> &mut Self
    where
        N: lsp_types::notification::Notification,
        N::Params: DeserializeOwned + Send + Debug,
    {
        // Try to grab the notification
        let not = match self.not.take() {
            Some(it) => it,
            None => return self,
        };

        let _guard = tracing::info_span!("notification", method = ?not.method).entered();

        let params = match not.extract::<N::Params>(N::METHOD) {
            Ok(it) => it,
            Err(lsp_server::ExtractError::JsonError { method, error }) => {
                // The client is at fault; one bad notification must not take
                // the server down.
                tracing::error!(%method, %error, "dropped a notification with invalid parameters");
                return self;
            }
            Err(lsp_server::ExtractError::MethodMismatch(not)) => {
                // Give the notification back to the dispatcher
                self.not = Some(not);
                return self;
            }
        };

        tracing::debug!(?params);

        let global_state = &mut *self.global_state;
        if let Err(err) = contained(|| f(global_state, params)) {
            tracing::error!(handler = %N::METHOD, err = %err, "notification handler failed");
        }
        self
    }

    pub(crate) fn finish(&mut self) {
        if let Some(not) = &self.not
            && !not.method.starts_with("$/")
        {
            tracing::error!("unhandled notification: {:?}", not);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::contained;

    #[test]
    fn a_panic_of_a_handler_is_an_error() {
        let answer = contained(|| Ok(1)).expect("no panic");
        assert_eq!(answer, 1);
        let error = contained::<()>(|| panic!("defect")).expect_err("panic");
        assert_eq!(
            error.to_string(),
            "internal error: the request handler panicked"
        );
    }
}
