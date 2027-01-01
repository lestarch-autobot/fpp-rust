// Runs inside the VS Code extension host (see run.js): the extension starts
// the language server, and the editor's own providers must return its answers.

const assert = require("assert");
const fs = require("fs");
const path = require("path");
const vscode = require("vscode");
const frames = require("./frames");

// A hang guard, not an expectation: the factor is the one of every limit of
// the tests (docs/test-timing.md, `FPP_TEST_TIME_FACTOR`)
const TIMEOUT_MS = 60000 * Math.max(1, Number(process.env.FPP_TEST_TIME_FACTOR) || 1);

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
    await document.save();

    await included(root);
    await commands(root, uses);
};

/**
 * An included file (`.fppi`) is served as a `.fpp` file is: the server
 * reports on the text in the editor, which is not on the disk, and answers.
 */
async function included(root) {
    const part = vscode.Uri.file(path.join(root, "part.fppi"));
    const document = await vscode.workspace.openTextDocument(part);
    assert.strictEqual(document.languageId, "fpp", "an included file is FPP");
    await vscode.window.showTextDocument(document, { preview: false });
    const reported = () => vscode.languages.getDiagnostics(part).map((d) => [d.range.start.line, d.message]);
    const port = document.getText().indexOf("Tick");
    const replace = async (from, to) => {
        const edit = new vscode.WorkspaceEdit();
        edit.replace(part, new vscode.Range(0, port, 0, port + from.length), to);
        assert.ok(await vscode.workspace.applyEdit(edit));
    };
    await replace("Tick", "Gone");
    await eventually("the diagnostic of the included file", () => reported().length > 0);
    assert.deepStrictEqual(reported(), [[0, "symbol Gone is not defined"]]);
    await replace("Gone", "Tick");
    await eventually("no diagnostic of the included file", () => reported().length === 0);
    const hovers = await vscode.commands.executeCommand(
        "vscode.executeHoverProvider", part, new vscode.Position(0, port + 1)
    );
    assert.match(hovers.flatMap((h) => h.contents).map((c) => c.value || c).join("\n"), /A demo port/);
    await vscode.commands.executeCommand("workbench.action.files.revert");
    await vscode.commands.executeCommand("workbench.action.closeActiveEditor");
}

/**
 * An accepted completion writes the name (seventeenth review, finding 3):
 * what an editor puts for a candidate depends on what a word is to it,
 * unless the server says what is replaced (`textEdit`). Each case types
 * part of a use in a model that the reference accepts, accepts the one
 * candidate in the suggest widget of the editor, and the text is the model.
 */
async function completion(root) {
    // Whatever project the commands before it leave: the whole workspace
    fs.writeFileSync(path.join(root, ".fpp-lsp"), "scanWorkspace: true\n");
    await vscode.commands.executeCommand("fpp.reload");
    const file = vscode.Uri.file(path.join(root, "names", "b.fpp"));
    const document = await vscode.workspace.openTextDocument(file);
    const editor = await vscode.window.showTextDocument(document);
    const whole = document.getText();
    // The server has read the project when it knows the names of `a.fpp`
    await eventually("the names of the project", async () => {
        const found = await vscode.commands.executeCommand(
            "vscode.executeCompletionItemProvider", file, new vscode.Position(0, 21)
        );
        return found.items.some((item) => (item.label.label || item.label) === "constant");
    });
    const all = () => new vscode.Range(new vscode.Position(0, 0), document.positionAt(document.getText().length));
    // The use, what of it is typed (one candidate begins so)
    const cases = [
        ["constant x = $module.$constant", "constant x = $module.$cons"],
        ["constant x = $module.$constant", "constant x = $module.cons"],
        ["constant x = $module", "constant x = $m"],
        ["constant z = $module.plain", "constant z = $module.pl"],
    ];
    for (const [use, typed] of cases) {
        const at = whole.indexOf(use);
        assert.ok(at >= 0, use);
        const text = whole.slice(0, at) + typed + whole.slice(at + use.length);
        const cursor = document.positionAt(at + typed.length);
        await eventually(`the completion of \`${typed}\``, async () => {
            await vscode.commands.executeCommand("hideSuggestWidget");
            await editor.edit((edit) => edit.replace(all(), text));
            editor.selection = new vscode.Selection(cursor, cursor);
            await vscode.commands.executeCommand("editor.action.triggerSuggest");
            // The widget is filled when the server has answered
            for (let waited = 0; waited < 3000 && document.getText() === text; waited += 250) {
                await new Promise((resolve) => setTimeout(resolve, 250));
                await vscode.commands.executeCommand("acceptSelectedSuggestion");
            }
            assert.ok(
                document.getText() === text || document.getText() === whole,
                `\`${typed}\` completed: ${JSON.stringify(document.getText())}`
            );
            return document.getText() === whole;
        });
    }
    await vscode.commands.executeCommand("workbench.action.files.revert");
    await vscode.commands.executeCommand("workbench.action.closeActiveEditor");
}

/**
 * Every command of the extension, run against the server (twelfth review,
 * order C). The cases are compared with the commands that the extension
 * declares and registers, so a command without a case fails.
 */
async function commands(root, uses) {
    const manifest = vscode.extensions.all.find(
        (e) => e.packageJSON.name === "fpp" && e.packageJSON.contributes?.languages
    );
    assert.ok(manifest, "the extension is installed");
    const api = manifest.exports;
    const configFile = path.join(root, ".fpp-lsp");
    const config = () => (fs.existsSync(configFile) ? fs.readFileSync(configFile, "utf8") : "");
    const missing = [[3, "symbol Missing is not defined"]];
    const shown = () =>
        vscode.languages.getDiagnostics(uses).map((d) => [d.range.start.line, d.message]);
    const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
    const run = (name, ...args) => vscode.commands.executeCommand(name, ...args);
    const pause = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

    // What the extension sends to the server and what the server answers
    let sent = [];
    // Answers given before the server is asked: `early(params)` of `fpp/diagram`
    let early = () => undefined;
    const record = () => {
        const client = api.client();
        if (client.recorded) {
            return client;
        }
        client.recorded = true;
        const request = client.sendRequest.bind(client);
        client.sendRequest = async (type, ...rest) => {
            const entry = { method: type.method || type, params: rest[0] };
            sent.push(entry);
            try {
                entry.result = (entry.method === "fpp/diagram" && early(entry.params))
                    || await request(type, ...rest);
            } catch (error) {
                entry.error = error;
                throw error;
            }
            entry.answered = true;
            return entry.result;
        };
        const notify = client.sendNotification.bind(client);
        client.sendNotification = (type, ...rest) => {
            sent.push({ method: type.method || type, params: rest[0], answered: true });
            return notify(type, ...rest);
        };
        return client;
    };
    const answered = (method, matches = () => true) =>
        // What was asked and refused is in the message: a refusal is not
        // an answer that is late
        eventually(`an answer to ${method}`, () =>
            sent.find((e) => e.method === method && e.answered && matches(e.params))
        ).catch((error) => {
            const seen = sent.map((e) => `${e.method}${e.error ? ` (${e.error})` : e.answered ? "" : " (unanswered)"}`);
            throw new Error(`${error.message}; sent: ${seen.join(", ") || "nothing"}`);
        });
    const webviews = () =>
        vscode.window.tabGroups.all
            .flatMap((group) => group.tabs)
            .filter((tab) => tab.input instanceof vscode.TabInputWebview);
    // What the extension asks the user (a list, a file to open, a file to
    // save to) it asks through `api.ui`, and is answered here: nothing is
    // shown by the editor, so no case waits for a list to be on the screen
    // or closes a dialog that may open later (review of area 6, finding A3:
    // the dialog of an export opened over the list of the next command).
    // `asked` holds the questions; without `pick` each is closed unanswered.
    const asked = [];
    for (const question of ["showQuickPick", "showOpenDialog", "showSaveDialog"]) {
        assert.strictEqual(typeof api.ui[question], "function", question);
        api.ui[question] = async () => {
            asked.push(question);
            return undefined;
        };
    }
    /** Choose the item labelled `label` of the list that `command` shows. */
    const pick = async (command, label) => {
        const closed = api.ui.showQuickPick;
        let offered;
        api.ui.showQuickPick = async (items) => {
            asked.push("showQuickPick");
            offered = (await items).map((item) => item.label);
            return (await items).find((item) => label.test(item.label));
        };
        // A command that asks the editor itself and not `api.ui` shows a
        // list that nothing answers: the guard ends the wait
        let guard;
        try {
            await Promise.race([
                run(command),
                new Promise((_, reject) => {
                    guard = setTimeout(
                        () => reject(new Error(`${command} did not end: it asked nothing of api.ui`)),
                        TIMEOUT_MS
                    );
                }),
            ]);
        } finally {
            clearTimeout(guard);
            api.ui.showQuickPick = closed;
        }
        assert.ok(offered, `${command} shows no list`);
        assert.strictEqual(offered.filter((item) => label.test(item)).length, 1, `${offered}`);
    };
    record();

    // The view of components and topologies: what the extension sends to it
    // and what it answers, from its first message on
    const { panels, stateMachine } = api.diagrams;
    const toView = [];
    const fromView = [];
    const createEndpoint = panels.createEndpoint.bind(panels);
    panels.createEndpoint = (identifier) => {
        const endpoint = createEndpoint(identifier);
        const send = endpoint.sendAction.bind(endpoint);
        endpoint.sendAction = (action) => {
            toView.push(action);
            return send(action);
        };
        for (const kind of ["computedBounds", "viewportResult", "exportSvg"]) {
            endpoint.addActionHandler(kind, (action) => { fromView.push(action); });
        }
        return endpoint;
    };
    const ofKind = (actions, kind) => actions.filter((action) => action.kind === kind);
    /**
     * The view of the diagram, active, with its last drawing done: a model is
     * sent to be measured, comes back, is laid out, sent to be drawn and
     * fitted, and the view does what is sent later after that: it says where
     * it looks. The view measures the last of two models that come together,
     * so not each is answered.
     */
    const settled = async () => {
        const [endpoint] = panels.endpoints;
        await eventually("the drawing of the diagram", () => {
            const last = ofKind(toView, "requestBounds").pop();
            const measured = ofKind(fromView, "computedBounds");
            return last && measured.some((action) => action.responseId === last.requestId)
                && ofKind(toView, "updateModel").length === measured.length;
        });
        endpoint.webviewContainer.reveal(undefined, false);
        await eventually("the active view", () => endpoint.webviewContainer.active);
        await looksAt(endpoint);
        return endpoint;
    };
    /**
     * The last change from one diagram to another ends whatever the time of a
     * frame is. The fade of sprotty removes an element of the old diagram
     * when the eased time is 1, and again in the next frame when the time was
     * not yet 1: that threw, and the view did nothing more (seen in 1 of
     * about 20 runs of this file).
     */
    const endsAtAnyFrame = async () => {
        const updates = ofKind(toView, "updateModel").map((action) => JSON.parse(JSON.stringify(action)));
        const shown = (update) => update.newRoot.children.map((child) => child.id).join();
        const to = updates.pop();
        const from = updates.reverse().find((update) => shown(update) !== shown(to));
        assert.ok(from, "two diagrams were drawn");
        const times = [0, 249.9999999999, 266.6];
        // The frames are those at which the animation does fail
        await assert.rejects(frames.update(from.newRoot, { ...to, animate: true }, times), /No such child/);
        assert.ok(await frames.update(from.newRoot, to, times), "the change of the diagram ends");
    };
    /** Where the view looks: what is in its middle, and how large. */
    const looksAt = async (endpoint) => {
        const requestId = `test_${fromView.length}`;
        await endpoint.sendAction({ kind: "getViewport", requestId });
        const { viewport: { scroll, zoom }, canvasBounds } = await eventually("the viewport", () =>
            fromView.find((action) => action.responseId === requestId));
        return {
            x: scroll.x + canvasBounds.width / zoom / 2, y: scroll.y + canvasBounds.height / zoom / 2, zoom,
        };
    };
    const near = (a, b) => ["x", "y", "zoom"].every((key) => Math.abs(a[key] - b[key]) < 0.01);
    /**
     * Look elsewhere, give the command, and the view looks at `expected`,
     * given where it looked when the diagram was drawn.
     */
    const looksAfter = async (command, expected) => {
        const endpoint = await settled();
        const first = await looksAt(endpoint);
        assert.ok(Math.abs(first.zoom - 1) > 0.01, "the fitted diagram is not of its own size");
        await endpoint.sendAction({
            kind: "viewport", elementId: panels.sGraph.id, animate: false,
            newViewport: { scroll: { x: 500, y: 700 }, zoom: 0.3 },
        });
        const away = await looksAt(endpoint);
        assert.ok(!near(away, first) && !near(away, expected(first)), "the view looks elsewhere");
        await inPanel(command);
        await eventually(`the view after ${command}`, async () => near(await looksAt(endpoint), expected(first)));
    };

    // The view of state machines: how its picture is drawn, which it answers
    // to `fit` and to `setViewport`
    const transforms = [];
    const transformAfter = async (act) => {
        transforms.length = 0;
        await act();
        await eventually("the view of the state machine", () => transforms.length > 0);
        return transforms[0];
    };

    const cases = {
        // Asks the server to read the project again: the server answers
        "fpp.reload": async () => {
            await run("fpp.reload");
            await answered("fpp/reloadWorkspace");
            assert.deepStrictEqual(shown(), missing);
        },
        // A new server process, that reports the same
        "fpp.restartLsp": async () => {
            const before = api.client();
            await run("fpp.restartLsp");
            const after = record();
            assert.notStrictEqual(after, before);
            assert.strictEqual(after.isRunning(), true);
            await eventually("diagnostics of the new server", () => same(shown(), missing));
            const [definition] = await run(
                "vscode.executeDefinitionProvider", uses, new vscode.Position(2, 32)
            );
            assert.strictEqual(
                path.basename((definition.targetUri || definition.uri).fsPath), "defs.fpp"
            );
        },
        // No project: the configuration loses it and nothing is reported
        "fpp.close": async () => {
            assert.match(config(), /scanWorkspace: true/);
            await run("fpp.close");
            assert.doesNotMatch(config(), /scanWorkspace|locs/);
            await answered("fpp/reloadWorkspace");
            await eventually("no diagnostics", () => same(shown(), []));
        },
        // The project of a locations file: written, and analyzed again
        "fpp.load": async () => {
            sent = [];
            await run("fpp.load", vscode.Uri.file(path.join(root, "locs.fpp")));
            assert.match(config(), /locs: locs\.fpp/);
            await answered("fpp/reloadWorkspace");
            await eventually("diagnostics of the project", () => same(shown(), missing));
        },
        // Without a file it asks for one, like `fpp.open`: closing the dialog
        // changes nothing
        "fpp.open": async () => {
            const before = config();
            for (const command of [["fpp.open"], ["fpp.load"]]) {
                asked.length = 0;
                await run(...command);
                assert.deepStrictEqual(asked, ["showOpenDialog"], command[0]);
            }
            assert.strictEqual(config(), before);
            assert.deepStrictEqual(shown(), missing);
        },
        // The second choice is the whole workspace
        "fpp.select": async () => {
            await run("fpp.close");
            await eventually("no diagnostics", () => same(shown(), []));
            sent = [];
            await pick("fpp.select", /^Scan entire workspace/);
            await eventually("the configuration", () => /scanWorkspace: true/.test(config()));
            await answered("fpp/reloadWorkspace");
            await eventually("diagnostics of the workspace", () => same(shown(), missing));
        },
        // The server writes the tree to its log: all that the editor sees is
        // that the notification is sent and the server goes on answering
        "fpp.dumpActiveTextEditorSyntaxTree": async () => {
            await vscode.window.showTextDocument(await vscode.workspace.openTextDocument(uses));
            sent = [];
            await run("fpp.dumpActiveTextEditorSyntaxTree");
            const dump = await answered("fpp/dumpSyntaxTree");
            assert.strictEqual(dump.params.uri, uses.toString());
            const hovers = await run(
                "vscode.executeHoverProvider", uses, new vscode.Position(2, 32)
            );
            assert.ok(hovers.length > 0);
        },
        // The code lens of a component: its diagram, from the server
        "fpp.displayDiagram": async () => {
            sent = [];
            assert.strictEqual(webviews().length, 0);
            await run("fpp.displayDiagram", "component", "Demo.Whole", uses);
            const drawn = await answered("fpp/diagram", (p) => p.kind === "component");
            assert.deepStrictEqual(drawn.params, {
                kind: "component", name: "Demo.Whole", hideUnusedPorts: true,
                // Buses are drawn and imported topologies are not collapsed
                // unless a command says otherwise
                topologyView: "flattened", bundleEdges: true,
            });
            assert.ok(JSON.stringify(drawn.result).includes("tick"), "the port is drawn");
            assert.strictEqual(webviews().length, 1);
            await settled();
        },
        // In the same panel, the model of the component that holds the cursor
        // (5.F6: a panel with nothing in it, which counting panels passed)
        "fpp.diagram.open": async () => {
            const opened = async (line, name, ...target) => {
                const editor = await vscode.window.showTextDocument(uses, { viewColumn: vscode.ViewColumn.One });
                editor.selection = new vscode.Selection(line, 4, line, 4);
                sent = [];
                await run("fpp.diagram.open", ...target);
                const drawn = await answered("fpp/diagram", (p) => p.name === name);
                assert.strictEqual(drawn.params.kind, "component");
                assert.ok(JSON.stringify(drawn.result).includes("tick"), "the port is drawn");
                assert.strictEqual(webviews().length, 1);
                await settled();
            };
            await opened(6, "Demo.Whole");
            await opened(6, "Demo.Whole", uses);
            // The only element of a file that is not in the editor
            sent = [];
            await run("fpp.diagram.open", vscode.Uri.file(path.join(root, "whole.fpp")));
            await answered("fpp/diagram", (p) => p.name === "Only.Alone");
            await settled();
            // No element: a message, and nothing is drawn
            await inPanel("fpp.diagram.open", vscode.Uri.file(path.join(root, "defs.fpp")));
            await opened(6, "Demo.Whole");
            await endsAtAnyFrame();
        },
        // The model is asked again, with the ports that nothing connects, and back
        "fpp.diagram.toggle-unused-ports": async () => {
            sent = [];
            await run("fpp.diagram.toggle-unused-ports");
            const drawn = await answered("fpp/diagram", (p) => p.hideUnusedPorts === false);
            assert.strictEqual(drawn.params.name, "Demo.Whole");
            await settled();
            sent = [];
            await run("fpp.diagram.toggle-unused-ports");
            await answered("fpp/diagram", (p) => p.hideUnusedPorts === true);
            await settled();
        },
        // Buses are drawn unless the command turns them off. What the panel
        // draws is what is looked at, not what is asked of the server: the
        // model that the view measured last (a request with the right
        // `bundleEdges` and a panel that drew the same wires passed)
        "fpp.diagram.toggle-bus-wires": async () => {
            const wired = vscode.Uri.file(path.join(root, "wired.fpp"));
            /** The edges of the model that the view drew last. */
            const drawnEdges = async () => {
                await settled();
                const measured = ofKind(fromView, "computedBounds").pop();
                const asked = ofKind(toView, "requestBounds").find((a) => a.requestId === measured.responseId);
                assert.strictEqual(asked.newRoot.id, ofKind(toView, "updateModel").pop().newRoot.id);
                const edges = ofKind(toView, "updateModel").pop().newRoot.children
                    .filter((child) => child.type === "edge");
                const wires = (edge) => edge.count === undefined ? 1 : edge.count;
                return {
                    ends: edges.map((edge) => `${edge.sourceId}>${edge.targetId}/${wires(edge)}`).sort(),
                    labels: edges.flatMap((edge) => (edge.children || []).map((label) => label.text)),
                };
            };
            sent = [];
            await run("fpp.displayDiagram", "topology", "Wired.Top", wired);
            await answered("fpp/diagram", (p) => p.name === "Wired.Top" && p.bundleEdges === true);
            // Three wires are one bus between the instances, counted; the
            // wire back is alone on its ports
            assert.deepStrictEqual(await drawnEdges(), {
                ends: ["Wired.hub>Wired.sink/3", "Wired.sink#back#0>Wired.hub#back#0/1"], labels: ["/3"],
            });
            sent = [];
            await run("fpp.diagram.toggle-bus-wires");
            const drawn = await answered("fpp/diagram", (p) => p.bundleEdges === false);
            assert.strictEqual(drawn.params.name, "Wired.Top");
            assert.deepStrictEqual(await drawnEdges(), {
                ends: [
                    "Wired.hub#out#0>Wired.sink#in#0/1", "Wired.hub#out#1>Wired.sink#in#1/1", "Wired.hub#out#2>Wired.sink#in#2/1",
                    "Wired.sink#back#0>Wired.hub#back#0/1",
                ],
                labels: [],
            });
            sent = [];
            await run("fpp.diagram.toggle-bus-wires");
            await answered("fpp/diagram", (p) => p.bundleEdges === true);
            assert.deepStrictEqual((await drawnEdges()).ends, ["Wired.hub>Wired.sink/3", "Wired.sink#back#0>Wired.hub#back#0/1"]);
            // The component of the cases that follow
            sent = [];
            await run("fpp.displayDiagram", "component", "Demo.Whole", uses);
            await answered("fpp/diagram", (p) => p.name === "Demo.Whole");
            await settled();
        },
        // The imported topologies as one node each, and back to the instances
        "fpp.diagram.toggle-collapsed-subtopologies": async () => {
            sent = [];
            await run("fpp.diagram.toggle-collapsed-subtopologies");
            const drawn = await answered("fpp/diagram", (p) => p.topologyView === "collapsed");
            assert.strictEqual(drawn.params.name, "Demo.Whole");
            assert.strictEqual(drawn.params.bundleEdges, true, "buses are drawn by default");
            await settled();
            sent = [];
            await run("fpp.diagram.toggle-collapsed-subtopologies");
            await answered("fpp/diagram", (p) => p.topologyView === "flattened");
            await settled();
        },
        // These three act inside the panel and ask the server nothing. The
        // view says where it looks: the whole diagram, as when it was drawn
        "fpp.diagram.fit": async () => looksAfter("fpp.diagram.fit", (first) => first),
        // The middle of the diagram in its own size
        "fpp.diagram.center": async () => looksAfter("fpp.diagram.center", (first) => ({ ...first, zoom: 1 })),
        "fpp.diagram.export": async () => {
            await settled();
            await inPanel("fpp.diagram.export");
            const { svg } = await eventually("the picture of the component", () => ofKind(fromView, "exportSvg")[0]);
            assert.ok(svg.endsWith("</svg>"), svg);
            for (const word of ["Whole", "tick"]) {
                assert.ok(shownIn(svg).includes(word), `${word} in ${svg}`);
            }
        },
        // The state machine view: Mermaid text from the server. The view and
        // the server answer in either order, by the machine: here the text is
        // there first, always, because it is asked before the view is opened.
        // The view then draws it only if it was kept until the view is ready
        "fpp.stateMachine.view-source": async () => {
            const asks = {
                kind: "stateMachine", name: "Demo.Blink", hideUnusedPorts: false, transitionActionMode: "uml",
            };
            const text = await record().sendRequest("fpp/diagram", asks);
            assert.match(String(text), /stateDiagram/);
            sent = [];
            let given = false;
            early = (params) => {
                given = same(params, asks);
                return given ? text : undefined;
            };
            try {
                await run("fpp.displayDiagram", "stateMachine", "Demo.Blink", uses);
            } finally {
                early = () => undefined;
            }
            const drawn = await answered("fpp/diagram", (p) => p.kind === "stateMachine");
            assert.deepStrictEqual(drawn.params, asks);
            assert.ok(given, "the text is there before the view");
            await eventually("the panel of the state machine", () => webviews().length === 2);
            await picture("the picture of the state machine");
            await run("fpp.stateMachine.view-source");
            const source = await eventually("the source", () => {
                const editor = vscode.window.activeTextEditor;
                return editor && editor.document.isUntitled && editor.document;
            });
            assert.strictEqual(source.getText(), String(drawn.result));
            // The source is closed as the tab it is, not as the editor that
            // has the focus: what this side knows of the focus arrives late
            // on a loaded machine, and a close of "the active editor" then
            // took the panel (eighteenth review, finding 4; seen again under
            // load, 1 panel left of 2). The editor asks nothing about the text
            // that is not saved when it runs the tests of an extension
            const isSource = (tab) =>
                tab.input instanceof vscode.TabInputText && tab.input.uri.toString() === source.uri.toString();
            const sourceTabs = () => vscode.window.tabGroups.all.flatMap((group) => group.tabs).filter(isSource);
            const open = () => sourceTabs().length > 0;
            assert.ok(await vscode.window.tabGroups.close(sourceTabs()), "the tab of the source closes");
            await eventually("the tab of the source to be gone", () => !open());
            assert.ok(!open(), "the tab of the source is closed");
            assert.strictEqual(webviews().length, 2);
        },
        // The diagram is asked again in the other mode, and back
        "fpp.stateMachine.toggle-action-mode": async () => {
            const before = await picture("the picture of the state machine");
            sent = [];
            await run("fpp.stateMachine.toggle-action-mode");
            const flat = await answered("fpp/diagram", (p) => p.transitionActionMode === "flattened");
            assert.strictEqual(flat.params.name, "Demo.Blink");
            // Each drawing has its own id, so the old picture is not this one
            const other = await picture("the picture in the other mode", (svg) => svg !== before);
            sent = [];
            await run("fpp.stateMachine.toggle-action-mode");
            await answered("fpp/diagram", (p) => p.transitionActionMode === "uml");
            await picture("the picture in the first mode", (svg) => svg !== other);
        },
        // Moved and enlarged, the picture is back to the whole of the view
        "fpp.stateMachine.fit": async () => {
            const { webview } = stateMachine.panel;
            const answers = webview.onDidReceiveMessage((message) => {
                if (message.type === "viewport") {
                    transforms.push(message.transform);
                }
            });
            try {
                const view = { scale: 2, x: 30, y: 40 };
                assert.strictEqual(
                    await transformAfter(() => webview.postMessage({ type: "setViewport", view })),
                    "matrix(2, 0, 0, 2, 30, 40)"
                );
                assert.strictEqual(
                    await transformAfter(() => inPanel("fpp.stateMachine.fit")), "matrix(1, 0, 0, 1, 0, 0)"
                );
            } finally {
                answers.dispose();
            }
        },
        // The view answers with its picture and the editor asks where to
        // save it: closing that dialog writes nothing
        "fpp.stateMachine.export": async () => {
            // A view that has not drawn yet answers that it has no picture,
            // and nothing is asked (seen on a loaded machine, where the view
            // was still drawing the other mode): the export is given again
            // until the view has one
            asked.length = 0;
            await eventually("the question where to save", async () => {
                await inPanel("fpp.stateMachine.export");
                return asked.includes("showSaveDialog");
            });
            assert.deepStrictEqual(
                fs.readdirSync(root).filter((name) => name.endsWith(".svg")), [], "nothing is written"
            );
        },
        // Last: in the mode that names the server by a setting, "Auto-discover"
        // (the second choice) clears the setting; elsewhere there is nothing
        // to clear and the client stays
        "fpp.selectServer": async () => {
            const before = api.client();
            const setting = () =>
                vscode.workspace.getConfiguration().inspect("fpp.serverPath").workspaceValue;
            await pick("fpp.selectServer", /Auto-discover$/);
            assert.strictEqual(setting(), undefined);
            if (process.env.FPP_E2E_MODE !== "setting") {
                assert.strictEqual(api.client(), before);
            }
        },
    };
    /**
     * What the state machine view shows: the SVG that it exports, written to
     * a file by the extension, with every state and label of `Demo.Blink`.
     */
    async function picture(what, matches = () => true) {
        const file = path.join(root, "..", `${path.basename(root)}.svg`);
        fs.rmSync(file, { force: true });
        const closed = api.ui.showSaveDialog;
        api.ui.showSaveDialog = async () => vscode.Uri.file(file);
        try {
            return await eventually(what, async () => {
                await run("fpp.stateMachine.export");
                const svg = fs.existsSync(file) ? fs.readFileSync(file, "utf8") : "";
                return svg.endsWith("</svg>") && matches(svg)
                    && ["Off", "On", "toggle", "light"].every((word) => shownIn(svg).includes(word)) && svg;
            });
        } finally {
            api.ui.showSaveDialog = closed;
        }
    }
    /** The words that are written in a picture. */
    function shownIn(svg) {
        return svg.replace(/<style[^]*?<\/style>/g, "").replace(/<[^>]*>/g, " ").split(/\s+/);
    }
    async function inPanel(command, ...args) {
        const panels = webviews().length;
        sent = [];
        await run(command, ...args);
        // A sequence point, not a wait: the server answers in the order
        // asked, so what the command asked is in `sent` by this answer
        await record().sendRequest("fpp/diagramElements", { uri: uses.toString() });
        assert.strictEqual(webviews().length, panels);
        // The editor asks `fpp/diagramElements` on its own (code lenses) at
        // any time: a command that asks the server draws or reloads
        const asked = sent.map((e) => e.method)
            .filter((m) => m.startsWith("fpp/") && m !== "fpp/diagramElements");
        assert.deepStrictEqual(asked, []);
    }

    // 5.F4: the setting was declared and read by nothing. Every declared one is
    // read (test/smoke.js); this one takes effect in a running window.
    const lenses = async () =>
        (await run("vscode.executeCodeLensProvider", uses)).map((lens) => lens.command.title);
    const lensSetting = (value) => vscode.workspace.getConfiguration()
        .update("fpp.enableCodeLens", value, vscode.ConfigurationTarget.Workspace);
    assert.ok((await lenses()).includes("Open in Diagram: Whole"));
    await lensSetting(false);
    assert.deepStrictEqual(await lenses(), []);
    await lensSetting(undefined);
    assert.ok((await lenses()).includes("Open in Diagram: Whole"));

    const declared = manifest.packageJSON.contributes.commands.map((c) => c.command);
    const registered = (await vscode.commands.getCommands(true)).filter((c) => c.startsWith("fpp."));
    assert.deepStrictEqual(
        [...new Set([...declared, ...registered])].sort(),
        Object.keys(cases).sort(),
        "a case for every command"
    );
    assert.deepStrictEqual(
        declared.filter((c) => !registered.includes(c)), [], "every declared command is registered"
    );
    for (const [name, check] of Object.entries(cases)) {
        if (name === "fpp.selectServer") {
            // Before the command that may leave no server (and after those
            // that look at what is reported: the model stays open)
            console.log("completion");
            await completion(root);
        }
        console.log(`command ${name}`);
        try {
            await check();
        } catch (error) {
            error.message = `${name}: ${error.message}`;
            throw error;
        }
    }
}
