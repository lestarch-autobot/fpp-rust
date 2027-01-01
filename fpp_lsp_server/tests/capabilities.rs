//! What the server advertises is what it answers (ninth review of unit F).
//!
//! Every request of the protocol is in one of the two tables below: the
//! server advertises the capability and answers the request, or it advertises
//! nothing for it and answers `MethodNotFound`. The second table is the one of
//! docs/lsp-robustness.md, "Requests the server does not support".

mod support;

use serde_json::{Value, json};
use support::{Client, Workspace};

const MODEL: &str = "module M {\n  constant a = 1\n}\n";

/// Request and the capability that announces it
const SUPPORTED: [(&str, &str); 12] = [
    // The init specifiers fold (port of the fpp-tools visualizer work)
    ("textDocument/foldingRange", "foldingRangeProvider"),
    ("textDocument/hover", "hoverProvider"),
    ("textDocument/definition", "definitionProvider"),
    ("textDocument/references", "referencesProvider"),
    ("textDocument/completion", "completionProvider"),
    ("textDocument/codeAction", "codeActionProvider"),
    ("textDocument/formatting", "documentFormattingProvider"),
    ("textDocument/documentLink", "documentLinkProvider"),
    ("documentLink/resolve", "documentLinkProvider"),
    ("textDocument/semanticTokens/full", "semanticTokensProvider"),
    (
        "textDocument/semanticTokens/full/delta",
        "semanticTokensProvider",
    ),
    (
        "textDocument/semanticTokens/range",
        "semanticTokensProvider",
    ),
];

/// Request that the server does not support and the capability that would
/// announce it
const UNSUPPORTED: [(&str, &str); 31] = [
    // Twelfth review, U4: the server pushes diagnostics and advertises no
    // pull, so a pull is refused like every other request it does not offer
    ("textDocument/diagnostic", "diagnosticProvider"),
    // Eleventh review, finding 9: the formatter lays out a whole document
    (
        "textDocument/rangeFormatting",
        "documentRangeFormattingProvider",
    ),
    ("textDocument/documentSymbol", "documentSymbolProvider"),
    ("textDocument/selectionRange", "selectionRangeProvider"),
    ("workspace/symbol", "workspaceSymbolProvider"),
    ("workspaceSymbol/resolve", "workspaceSymbolProvider"),
    ("textDocument/rename", "renameProvider"),
    ("textDocument/prepareRename", "renameProvider"),
    (
        "textDocument/documentHighlight",
        "documentHighlightProvider",
    ),
    ("textDocument/signatureHelp", "signatureHelpProvider"),
    ("textDocument/declaration", "declarationProvider"),
    ("textDocument/typeDefinition", "typeDefinitionProvider"),
    ("textDocument/implementation", "implementationProvider"),
    ("textDocument/codeLens", "codeLensProvider"),
    ("codeLens/resolve", "codeLensProvider"),
    ("codeAction/resolve", "codeActionProvider/resolveProvider"),
    (
        "completionItem/resolve",
        "completionProvider/resolveProvider",
    ),
    ("textDocument/documentColor", "colorProvider"),
    ("textDocument/colorPresentation", "colorProvider"),
    (
        "textDocument/onTypeFormatting",
        "documentOnTypeFormattingProvider",
    ),
    ("textDocument/prepareCallHierarchy", "callHierarchyProvider"),
    ("textDocument/prepareTypeHierarchy", "typeHierarchyProvider"),
    (
        "textDocument/linkedEditingRange",
        "linkedEditingRangeProvider",
    ),
    ("textDocument/moniker", "monikerProvider"),
    ("textDocument/inlayHint", "inlayHintProvider"),
    ("textDocument/inlineValue", "inlineValueProvider"),
    ("workspace/diagnostic", "diagnosticProvider"),
    ("workspace/executeCommand", "executeCommandProvider"),
    ("workspace/willRenameFiles", "workspace/fileOperations"),
    ("workspace/willCreateFiles", "workspace/fileOperations"),
    ("workspace/willDeleteFiles", "workspace/fileOperations"),
];

/// The capabilities of a server, and the server
fn initialized(workspace: &Workspace) -> (Value, Client) {
    let mut client = Client::spawn();
    let root = workspace.root_uri();
    let answer = client.request(
        "initialize",
        json!({
            "processId": null,
            "rootUri": root,
            "workspaceFolders": [{"uri": root, "name": "test"}],
            "capabilities": {},
        }),
    );
    client.notify("initialized", json!({}));
    client.sync();
    (answer["result"]["capabilities"].clone(), client)
}

/// The capability at `path`: null where the server does not announce it
fn capability<'a>(capabilities: &'a Value, path: &str) -> &'a Value {
    path.split('/')
        .fold(capabilities, |value, name| &value[name])
}

fn announced(capabilities: &Value, path: &str) -> bool {
    !matches!(
        capability(capabilities, path),
        Value::Null | Value::Bool(false)
    )
}

#[test]
fn the_server_answers_what_it_advertises_and_nothing_else() {
    let workspace = Workspace::new("capabilities", &[("a.fpp", MODEL)]);
    let (capabilities, mut client) = initialized(&workspace);
    let uri = workspace.uri("a.fpp");
    client.open(&uri, MODEL);
    let params = json!({
        "textDocument": {"uri": uri},
        "position": {"line": 1, "character": 11},
        "range": {"start": {"line": 0, "character": 0}, "end": {"line": 1, "character": 0}},
        "context": {"diagnostics": [], "includeDeclaration": true},
        "options": {"tabSize": 2, "insertSpaces": true},
        "previousResultId": "0",
        "target": uri,
        "query": "a",
        "command": "none",
        "files": [],
        "newName": "b",
        "ch": "a",
        "positions": [{"line": 1, "character": 11}],
    });

    for (method, path) in SUPPORTED {
        assert!(
            path.is_empty() || announced(&capabilities, path),
            "{method} is answered but {path} is not advertised"
        );
        let answer = client.answer(method, params.clone());
        assert_ne!(answer["error"]["code"], -32601, "{method}: {answer}");
    }
    for (method, path) in UNSUPPORTED {
        assert!(
            !announced(&capabilities, path),
            "{method} is not supported but {path} is advertised: {}",
            capability(&capabilities, path)
        );
        let answer = client.answer(method, params.clone());
        assert_eq!(answer["error"]["code"], -32601, "{method}: {answer}");
    }

    // Nothing is advertised that is in neither table
    let known: Vec<&str> = SUPPORTED
        .iter()
        .map(|(_, path)| *path)
        .chain(["positionEncoding", "textDocumentSync", "workspace"])
        .collect();
    for name in capabilities.as_object().unwrap().keys() {
        assert!(known.contains(&name.as_str()), "{name} is advertised");
    }
    // The folders of `initialize` are read; their changes are not asked for
    assert_eq!(
        capabilities["workspace"],
        json!({"workspaceFolders": {"supported": true}})
    );
    client.stop();
}
