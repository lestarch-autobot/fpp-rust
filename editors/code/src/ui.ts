import * as vscode from 'vscode';

/**
 * The questions that the extension asks the user: a list to choose from, a
 * file to open, a file to save to. Every command asks through this object,
 * which the extension also gives to the end-to-end test (`ui` of what
 * `activate` returns): the test answers a question here, where the editor
 * would show it, so it never waits for a list of the editor to be on the
 * screen (`docs/test-timing.md`).
 */
export const ui = {
    showQuickPick: <T extends vscode.QuickPickItem>(
        items: readonly T[] | Thenable<readonly T[]>,
        options?: vscode.QuickPickOptions,
    ): Thenable<T | undefined> => vscode.window.showQuickPick(items, options),
    showOpenDialog: (options?: vscode.OpenDialogOptions): Thenable<vscode.Uri[] | undefined> =>
        vscode.window.showOpenDialog(options),
    showSaveDialog: (options?: vscode.SaveDialogOptions): Thenable<vscode.Uri | undefined> =>
        vscode.window.showSaveDialog(options),
};
