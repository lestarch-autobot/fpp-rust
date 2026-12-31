import * as vscode from "vscode";
import { ui } from "../ui";

/**
 * Write the picture that a diagram view answered to an export command to a
 * file that the user chooses: by default `<name>.svg` next to `source`, the
 * file of the definition, or in the first folder of the workspace.
 */
export async function saveSvg(svg: string, name: string, source?: vscode.Uri): Promise<void> {
    const fileName = `${name.replace(/[^\w.-]/g, "_")}.svg`;
    const folder = source
        ? vscode.Uri.joinPath(source, "..")
        : vscode.workspace.workspaceFolders?.[0]?.uri;
    const target = await ui.showSaveDialog({
        saveLabel: "Export Diagram",
        filters: { "SVG image": ["svg"] },
        defaultUri: folder ? vscode.Uri.joinPath(folder, fileName) : vscode.Uri.file(fileName),
    });
    if (!target) {
        return;
    }
    try {
        await vscode.workspace.fs.writeFile(target, Buffer.from(svg, "utf8"));
        vscode.window.setStatusBarMessage(`Exported diagram to ${target.fsPath}`, 4000);
    } catch (e) {
        vscode.window.showErrorMessage(`Failed to export diagram: ${e}`);
    }
}
