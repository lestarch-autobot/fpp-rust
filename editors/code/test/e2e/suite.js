// Runs inside the VS Code extension host (see run.js): the extension starts
// the language server, and the editor's own providers must return its answers.

const assert = require("assert");
const path = require("path");
const vscode = require("vscode");

const TIMEOUT_MS = 60000;

/** Poll `probe` until it returns a truthy value. */
async function eventually(what, probe) {
    const deadline = Date.now() + TIMEOUT_MS;
    for (;;) {
        const value = await probe();
        if (value) {
            return value;
        }
        if (Date.now() > deadline) {
            throw new Error(`timed out waiting for ${what}`);
        }
        await new Promise((resolve) => setTimeout(resolve, 200));
    }
}

exports.run = async function run() {
    const root = vscode.workspace.workspaceFolders[0].uri.fsPath;
    const uses = vscode.Uri.file(path.join(root, "uses.fpp"));
    const document = await vscode.workspace.openTextDocument(uses);
    assert.strictEqual(document.languageId, "fpp", "the extension registers the language");
    await vscode.window.showTextDocument(document);

    // Diagnostics: exactly the undefined symbol on line 4
    const diagnostics = await eventually("diagnostics", () => {
        const found = vscode.languages.getDiagnostics(uses);
        return found.length > 0 && found;
    });
    assert.deepStrictEqual(
        diagnostics.map((d) => [d.range.start.line, d.message]),
        [[3, "symbol Missing is not defined"]]
    );

    // Go to definition and hover on `Tick` in `Demo.Tick`
    const use = new vscode.Position(2, 32);
    const [definition] = await vscode.commands.executeCommand(
        "vscode.executeDefinitionProvider", uses, use
    );
    const target = definition.targetUri || definition.uri;
    const range = definition.targetSelectionRange || definition.range;
    assert.strictEqual(path.basename(target.fsPath), "defs.fpp");
    assert.strictEqual(range.start.line, 2);

    const hovers = await vscode.commands.executeCommand("vscode.executeHoverProvider", uses, use);
    const hover = hovers.flatMap((h) => h.contents).map((c) => c.value || c).join("\n");
    assert.match(hover, /Tick/);
    assert.match(hover, /A demo port/);

    // Formatting removes the extra spaces after `bad:`
    const edits = await vscode.commands.executeCommand(
        "vscode.executeFormatDocumentProvider", uses, { tabSize: 2, insertSpaces: true }
    );
    const workspaceEdit = new vscode.WorkspaceEdit();
    workspaceEdit.set(uses, edits);
    await vscode.workspace.applyEdit(workspaceEdit);
    assert.match(document.getText(), /port bad: Demo\.Missing/);
};
