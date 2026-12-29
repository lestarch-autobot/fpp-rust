//! Document lifecycle: open, change, close, watched files and exit.

use crate::analysis::FileEvent;
use crate::global_state::{GlobalState, Task};
use anyhow::Result;
use lsp_types::{
    DidChangeTextDocumentParams, DidChangeWatchedFilesParams, DidCloseTextDocumentParams,
    DidOpenTextDocumentParams,
};

pub fn handle_did_open_text_document(
    state: &mut GlobalState,
    not: DidOpenTextDocumentParams,
) -> Result<()> {
    let uri = not.text_document.uri.clone();
    state.vfs.did_open(not);
    // A document that the client knew by another name (the scan found it
    // below a linked folder, or it was open by another name): what was
    // published under that name is taken back and published under this one
    let renamed = state.names.take_renamed();
    for before in &renamed {
        state.send(crate::uri::nothing_published_under(before).into());
    }
    if !renamed.is_empty() {
        state.publish_diagnostics();
    }
    // A client that dropped the diagnostics of the document when it
    // closed it is told them again, whether or not the text changed
    state.publish_diagnostics_of(&uri);
    state.task(Task::Update(uri));
    Ok(())
}

pub fn handle_did_change_text_document(
    state: &mut GlobalState,
    not: DidChangeTextDocumentParams,
) -> Result<()> {
    let uri = not.text_document.uri.clone();
    state
        .vfs
        .did_change(not, state.capabilities.negotiated_encoding());
    state.task(Task::Update(uri));
    Ok(())
}

pub fn handle_did_close_text_document(
    state: &mut GlobalState,
    not: DidCloseTextDocumentParams,
) -> Result<()> {
    let uri = not.text_document.uri.clone();

    state.semantic_tokens.remove(&not.text_document.uri);

    state.vfs.did_close(not);
    // The name of the client for the document is forgotten. Where the
    // file has another without it (it is below a folder that the client
    // named otherwise), what was published under the name is taken back
    state.names.closed(uri.as_str());
    let renamed = state.names.take_renamed();
    for before in &renamed {
        state.send(crate::uri::nothing_published_under(before).into());
    }
    if !renamed.is_empty() {
        state.publish_diagnostics();
    }
    state.task(Task::Update(uri));

    Ok(())
}

/// `exit` needs no action: the transport closes the connection when it reads
/// it, which ends the main loop.
pub fn handle_exit(_: &mut GlobalState, _: ()) -> Result<()> {
    Ok(())
}

pub fn handle_did_change_watched_file(
    state: &mut GlobalState,
    params: DidChangeWatchedFilesParams,
) -> Result<()> {
    // Files that appear or disappear change the set of translation units (and
    // of include targets), so the workspace is indexed again: once, however
    // many files a checkout or a rename touched.
    let mut reload = false;
    for file in params.changes {
        // A change to the `.fpp-lsp` project config (created, edited, or removed)
        // re-runs discovery and re-indexes the workspace.
        if file
            .uri
            .path()
            .as_str()
            .ends_with(crate::config::CONFIG_FILE_NAME)
        {
            tracing::info!(uri = %file.uri.as_str(), ".fpp-lsp changed; reloading workspace");
            reload = true;
            continue;
        }

        // An event for a directory (one put in the place of another, a
        // checkout) is an event for every file below it: the texts read
        // from there are forgotten and the workspace is read again. The
        // directory may be gone, with files that were read below it.
        let below = state.vfs.forget_fs_below(file.uri.as_str());
        if below || crate::uri::disk_path(&file.uri).is_dir() {
            reload = true;
            continue;
        }

        match state.file_event(&file.uri) {
            FileEvent::Nothing => {}
            FileEvent::Update => state.task(Task::Update(file.uri)),
            FileEvent::Reload => reload = true,
        }
    }
    if reload {
        state.task(Task::ReloadWorkspace);
    }

    Ok(())
}
