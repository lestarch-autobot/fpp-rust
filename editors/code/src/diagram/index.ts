/**
 * Diagram feature entry point.
 *
 * Wires the sprotty webview panel manager, the "Open in Diagram" CodeLens
 * (driven by the `fpp/diagramElements` LSP request), the toolbar commands, and
 * live re-render on save. All diagram data comes from the FPP language server
 * (`fpp/diagram`); this module owns none of the lowering.
 */
import * as vscode from "vscode";
import { LanguageClient } from "vscode-languageclient/node";
import { Action, CenterAction, FitToScreenAction, RequestExportSvgAction } from "sprotty-protocol";
import { FppWebviewPanelManager, ClientProvider } from "./manager";
import { MermaidStateMachinePanel } from "./mermaid-panel";
import { DiagramType } from "./layout-config";
import * as lsp_ext from "../lsp_ext";
import * as Settings from "../settings";

/** Map a wire diagram-kind string to the internal `DiagramType` enum. */
function toDiagramType(kind: lsp_ext.DiagramKind): DiagramType {
    switch (kind) {
        case "component": return DiagramType.component;
        case "topology": return DiagramType.topology;
        case "connectionGroup": return DiagramType.connectionGroup;
        case "stateMachine": return DiagramType.stateMachine;
    }
}

/**
 * The element that `fpp.diagram.open` shows for a document: the innermost one
 * whose definition holds the cursor, else the only one of the document, else
 * the one that the user picks. `undefined`, with a message if there is nothing
 * to show, when there is none.
 */
async function elementToOpen(
    client: LanguageClient,
    uri: vscode.Uri
): Promise<lsp_ext.DiagramElement | undefined> {
    const elements = await client.sendRequest(lsp_ext.diagramElements, { uri: uri.toString() });
    if (elements.length === 0) {
        vscode.window.showInformationMessage(
            "This file defines no component, topology or state machine to draw."
        );
        return undefined;
    }
    const editor = vscode.window.activeTextEditor;
    if (editor?.document.uri.toString() === uri.toString()) {
        const around = elements
            .map(element => ({
                element,
                range: client.protocol2CodeConverter.asRange(element.definitionRange),
            }))
            .filter(({ range }) => range.contains(editor.selection.active));
        const innermost = around.find(({ range }) =>
            around.every(other => other.range.contains(range)));
        if (innermost) {
            return innermost.element;
        }
    }
    if (elements.length === 1) {
        return elements[0];
    }
    const picked = await vscode.window.showQuickPick(
        elements.map(element => ({ label: element.name, description: element.kind, element })),
        { placeHolder: "Select the element to draw" }
    );
    return picked?.element;
}

/** A CodeLens provider that offers "Open in Diagram" over diagrammable defs. */
class FppDiagramCodeLensProvider implements vscode.CodeLensProvider {
    private readonly changed = new vscode.EventEmitter<void>();
    public readonly onDidChangeCodeLenses = this.changed.event;

    constructor(private readonly clientProvider: ClientProvider) { }

    /** Notify VSCode that lenses may have changed (e.g. after re-analysis). */
    refresh() {
        this.changed.fire();
    }

    async provideCodeLenses(
        document: vscode.TextDocument,
        token: vscode.CancellationToken
    ): Promise<vscode.CodeLens[]> {
        const client = this.clientProvider();
        if (!client || !Settings.enableCodeLens()) {
            return [];
        }
        let elements: lsp_ext.DiagramElement[];
        try {
            elements = await client.sendRequest(
                lsp_ext.diagramElements,
                { uri: document.uri.toString() },
                token
            );
        } catch {
            return [];
        }

        return elements.map(element => {
            const range = client.protocol2CodeConverter.asRange(element.range);
            return new vscode.CodeLens(range, {
                title: `Open in Diagram: ${element.displayName}`,
                tooltip: `Visualize ${element.name}`,
                command: "fpp.displayDiagram",
                // Pass the defining document's URI so the panel opens against the
                // right file even if it is a `.fppi` include or not the active editor.
                arguments: [toDiagramType(element.kind), element.name, document.uri],
            });
        });
    }
}

/** Register all diagram-related commands, providers, and listeners. */
export function registerDiagramSupport(
    context: vscode.ExtensionContext,
    clientProvider: ClientProvider
) {
    const webviewPanelManager = new FppWebviewPanelManager(
        {
            extensionUri: context.extensionUri,
            defaultDiagramType: "fppDiagrams",
            // FPP elements can be defined in `.fppi` includes too.
            supportedFileExtensions: [".fpp", ".fppi"],
            singleton: true,
        },
        clientProvider
    );

    // Not `registerDefaultCommands` of sprotty-vscode: its `open` shows a panel
    // with nothing in it, because a diagram is of an element, not of a file.
    const inPanel = (action: () => Action) => () =>
        webviewPanelManager.findActiveWebview()?.sendAction(action());

    const codeLensProvider = new FppDiagramCodeLensProvider(clientProvider);
    // State machines render with Mermaid in their own panel; topology/component
    // continue to use sprotty.
    const mermaidPanel = new MermaidStateMachinePanel(context, clientProvider);

    context.subscriptions.push(
        vscode.commands.registerCommand(
            "fpp.displayDiagram",
            (diagramType: DiagramType, name: string, uri?: vscode.Uri) => {
                if (diagramType === DiagramType.stateMachine) {
                    return mermaidPanel.show(name, uri);
                }
                return webviewPanelManager.displayDiagram(diagramType, name, uri);
            }
        ),
        vscode.commands.registerCommand("fpp.diagram.open", async (target?: vscode.Uri) => {
            const uri = target ?? vscode.window.activeTextEditor?.document.uri;
            const client = clientProvider();
            if (!uri || !client) {
                vscode.window.showErrorMessage(uri
                    ? "FPP language server is not running; cannot render diagram."
                    : "Cannot open diagram: no source document.");
                return;
            }
            const element = await elementToOpen(client, uri);
            if (element) {
                await vscode.commands.executeCommand(
                    "fpp.displayDiagram", toDiagramType(element.kind), element.name, uri
                );
            }
        }),
        vscode.commands.registerCommand("fpp.diagram.fit",
            inPanel(() => FitToScreenAction.create([], { animate: true }))),
        vscode.commands.registerCommand("fpp.diagram.center",
            inPanel(() => CenterAction.create([], { animate: true }))),
        vscode.commands.registerCommand("fpp.diagram.export",
            inPanel(() => RequestExportSvgAction.create())),
        Settings.onEnableCodeLensChanged(() => codeLensProvider.refresh()),
        vscode.commands.registerCommand("fpp.diagram.toggle-unused-ports", () => {
            webviewPanelManager.diagramConfig.hideUnusedPorts =
                !webviewPanelManager.diagramConfig.hideUnusedPorts;
            void webviewPanelManager.updateDiagram();
        }),
        vscode.commands.registerCommand("fpp.diagram.toggle-collapsed-subtopologies", () => {
            webviewPanelManager.diagramConfig.collapseSubtopologies =
                !webviewPanelManager.diagramConfig.collapseSubtopologies;
            void webviewPanelManager.updateDiagram();
        }),
        vscode.commands.registerCommand("fpp.diagram.toggle-bus-wires", () => {
            webviewPanelManager.diagramConfig.bundleEdges =
                !webviewPanelManager.diagramConfig.bundleEdges;
            void webviewPanelManager.updateDiagram();
        }),
        vscode.commands.registerCommand("fpp.stateMachine.fit", () => mermaidPanel.fit()),
        vscode.commands.registerCommand("fpp.stateMachine.export", () => mermaidPanel.export()),
        vscode.commands.registerCommand("fpp.stateMachine.view-source", () => mermaidPanel.viewSource()),
        vscode.commands.registerCommand("fpp.stateMachine.toggle-action-mode", () => mermaidPanel.toggleActionMode()),
        vscode.languages.registerCodeLensProvider({ language: "fpp" }, codeLensProvider),
        // Re-render the open diagram(s) (and refresh lenses) when an FPP file is saved.
        vscode.workspace.onDidSaveTextDocument(doc => {
            if (doc.languageId === "fpp") {
                codeLensProvider.refresh();
                void webviewPanelManager.updateDiagram();
                if (mermaidPanel.isOpen()) {
                    void mermaidPanel.refresh();
                }
            }
        }),
    );

    return { panels: webviewPanelManager, stateMachine: mermaidPanel };
}
