import * as vscode from 'vscode';
import * as path from 'path';

import * as Settings from './settings';
import { ui } from './ui';
import { serverIdentity } from './serverVersion';

/**
 * Resolves the `fpp_lsp_server` executable to launch.
 *
 * The extension runs the fpp-rust language server, in this order:
 *
 *   1. The explicit `fpp.serverPath` setting (verbatim).
 *   2. The server bundled with the extension (`server/` in a platform VSIX).
 *   3. `fpp_lsp_server` inside the workspace's Python venv.
 *   4. `fpp_lsp_server` on `PATH` (e.g. from `cargo install`).
 *
 * The upstream fpp-tools server has the same executable name. A candidate of
 * steps 3 and 4 is used only if it identifies itself as the fpp-rust build
 * (see `serverVersion.ts`), so an F Prime venv that holds the upstream server
 * never shadows this implementation.
 */

/** The name of the server executable. */
const EXE_NAME = 'fpp_lsp_server';

/** Sentinel historically documented in `fpp.serverPath` for "use the bundled binary". */
const DEFAULT_SENTINEL = '<default>';

const isWindows = process.platform === 'win32';

/** A discovered virtual environment and the resolved server executable within it. */
interface VenvInfo {
    /** Root directory of the venv (the dir containing `bin`/`Scripts` and `pyvenv.cfg`). */
    venvRoot: string;
    /** Absolute path to where `fpp_lsp_server` would live in this venv. */
    exePath: string;
    /** Absolute path to the venv's Python interpreter. */
    pythonPath: string;
    /** True if `exePath` currently exists on disk. */
    exeExists: boolean;
}

/**
 * Minimal shape of the ms-python.python extension API we consume.
 * See https://github.com/microsoft/vscode-python/blob/main/src/client/api/types.ts
 */
interface PythonExtensionApi {
    environments: {
        getActiveEnvironmentPath(resource?: vscode.Uri): { path: string; id: string };
        resolveEnvironment(
            env: { path: string; id: string } | string
        ): Promise<PythonEnvironment | undefined>;
    };
}

interface PythonEnvironment {
    executable: { uri?: vscode.Uri; sysPrefix?: string };
    environment?: { folderUri?: vscode.Uri };
}

/** The scripts subdirectory of a venv, platform-dependent. */
function scriptsDir(venvRoot: string): string {
    return path.join(venvRoot, isWindows ? 'Scripts' : 'bin');
}

/** Absolute path to the Python interpreter inside a venv root. */
function pythonPathIn(venvRoot: string): string {
    return path.join(scriptsDir(venvRoot), isWindows ? 'python.exe' : 'python');
}

async function pathExists(p: string): Promise<boolean> {
    try {
        await vscode.workspace.fs.stat(vscode.Uri.file(p));
        return true;
    } catch {
        return false;
    }
}

/**
 * Whether a directory is a real virtual environment. A venv is marked by a
 * `pyvenv.cfg` at its root; a global/system interpreter (e.g. `/usr`) has none,
 * and we must not treat it as a venv to install into.
 */
function isVenv(root: string): Promise<boolean> {
    return pathExists(path.join(root, 'pyvenv.cfg'));
}

/**
 * Build a `VenvInfo` from a venv root. The interpreter and `fpp_lsp_server` both
 * live in the venv's scripts directory.
 */
async function venvInfo(venvRoot: string): Promise<VenvInfo> {
    return venvInfoFromInterpreter(pythonPathIn(venvRoot), venvRoot);
}

/**
 * Build a `VenvInfo` from an actual interpreter path. `fpp_lsp_server` is
 * installed alongside the interpreter in the same scripts directory, so we
 * resolve the executable relative to the interpreter rather than reconstructing
 * `<root>/bin` (which can be wrong for non-standard layouts).
 */
async function venvInfoFromInterpreter(
    pythonPath: string,
    venvRoot: string
): Promise<VenvInfo> {
    const scripts = path.dirname(pythonPath);
    const exePath = path.join(scripts, isWindows ? `${EXE_NAME}.exe` : EXE_NAME);
    return {
        venvRoot,
        exePath,
        pythonPath,
        exeExists: await pathExists(exePath),
    };
}

/**
 * Derive the venv root from an interpreter path. Interpreters live in the venv's
 * scripts directory (`<root>/bin/python` or `<root>\Scripts\python.exe`), so the
 * root is two levels up.
 */
function venvRootFromInterpreter(interpreterPath: string): string {
    return path.dirname(path.dirname(interpreterPath));
}

/** Query the ms-python.python extension for the active interpreter, if available. */
async function venvFromPythonExtension(
    resource: vscode.Uri | undefined
): Promise<VenvInfo | undefined> {
    try {
        const ext = vscode.extensions.getExtension<PythonExtensionApi>('ms-python.python');
        if (!ext) {
            return undefined;
        }
        const api = ext.isActive ? ext.exports : await ext.activate();
        const active = api.environments.getActiveEnvironmentPath(resource);
        if (!active?.path) {
            return undefined;
        }
        const resolved = await api.environments.resolveEnvironment(active);
        const interpreter = resolved?.executable.uri?.fsPath ?? active.path;
        // The extension can report a stale selection whose interpreter no longer
        // exists on disk. Don't trust it — fall through to scanning instead, so we
        // never build a pip command around a missing python.
        if (!(await pathExists(interpreter))) {
            return undefined;
        }
        const venvRoot = resolved?.executable.sysPrefix ?? venvRootFromInterpreter(interpreter);
        // Only accept a real venv. A global/system interpreter (e.g. /usr/bin/python
        // → /usr) is not something we should offer to pip-install into; fall through
        // to scanning for a project venv instead.
        if (!(await isVenv(venvRoot))) {
            return undefined;
        }
        return await venvInfoFromInterpreter(interpreter, venvRoot);
    } catch {
        // The Python extension is optional; any failure just falls through to scanning.
        return undefined;
    }
}

/** Scan the primary workspace folder for a conventional venv directory. */
async function venvFromScan(): Promise<VenvInfo | undefined> {
    const folder = vscode.workspace.workspaceFolders?.[0];
    if (!folder) {
        return undefined;
    }
    // `fprime-venv` is the canonical venv name for F Prime projects; check it first.
    for (const name of ['fprime-venv', '.venv', 'venv', 'env']) {
        const root = path.join(folder.uri.fsPath, name);
        if (await isVenv(root)) {
            return await venvInfo(root);
        }
    }
    return undefined;
}

/**
 * Locate the workspace venv, honoring (in order): the explicit `fpp.pythonVenv`
 * setting, the ms-python.python extension, then a directory scan.
 */
async function findVenv(): Promise<VenvInfo | undefined> {
    const override = Settings.pythonVenv();
    if (override) {
        if (!(await isVenv(override))) {
            vscode.window.showWarningMessage(
                `fpp.pythonVenv (${override}) is not a Python virtual environment ` +
                    '(no pyvenv.cfg found).'
            );
            return undefined;
        }
        return await venvInfo(override);
    }

    const resource = vscode.workspace.workspaceFolders?.[0]?.uri;
    return (await venvFromPythonExtension(resource)) ?? (await venvFromScan());
}

/** Where a resolved server executable came from. */
export type ServerSource = 'setting' | 'bundled' | 'venv' | 'path';

/** A resolved server executable and how it was discovered. */
export interface ServerResolution {
    /** The path to launch. */
    path: string;
    source: ServerSource;
}

/** The server shipped inside the extension, if this VSIX carries one. */
async function bundledServer(extensionPath: string): Promise<string | undefined> {
    const exe = path.join(extensionPath, 'server', EXE_NAME + (isWindows ? '.exe' : ''));
    return (await pathExists(exe)) ? exe : undefined;
}

/** True if `exe` runs and identifies itself as the fpp-rust build. */
async function isFppRust(exe: string): Promise<boolean> {
    return (await serverIdentity(exe))?.isFppRust ?? false;
}

/**
 * Resolve the server executable to launch, or `undefined` if none could be
 * found (after telling the user how to get one).
 */
export async function resolveServerPath(
    extensionPath: string
): Promise<ServerResolution | undefined> {
    // 1. Explicit setting wins (ignore the legacy `<default>` sentinel).
    const configured = Settings.serverPath();
    if (configured && configured !== DEFAULT_SENTINEL) {
        return { path: configured, source: 'setting' };
    }

    // 2. The server this extension was packaged with.
    const bundled = await bundledServer(extensionPath);
    if (bundled) {
        return { path: bundled, source: 'bundled' };
    }

    // 3. and 4. Installed servers, skipping any that is not the fpp-rust build.
    const skipped: string[] = [];
    const venv = await findVenv();
    const candidates: [string, ServerSource][] = [];
    if (venv?.exeExists) {
        candidates.push([venv.exePath, 'venv']);
    }
    for (const exe of await onPath()) {
        candidates.push([exe, 'path']);
    }
    for (const [exe, source] of candidates) {
        if (await isFppRust(exe)) {
            return { path: exe, source };
        }
        skipped.push(exe);
    }

    const found = skipped.length
        ? ` Found ${skipped.join(', ')}, which is not the fpp-rust build.`
        : '';
    const pick = await vscode.window.showErrorMessage(
        'Could not find the fpp-rust FPP language server.' + found +
            ' Install a platform build of this extension, run' +
            ' `cargo install --path fpp_lsp_server` in fpp-rust, or set `fpp.serverPath`.',
        'Open Settings'
    );
    if (pick === 'Open Settings') {
        void vscode.commands.executeCommand(
            'workbench.action.openSettings',
            'fpp.serverPath'
        );
    }
    return undefined;
}

/**
 * Let the user change which server executable is used. Offers browsing for an
 * executable (persisted to `fpp.serverPath`) or clearing the override to return
 * to auto-discovery. Returns true if the selection changed.
 */
export async function selectServer(): Promise<boolean> {
    const configured = Settings.serverPath();
    const hasOverride = !!configured && configured !== DEFAULT_SENTINEL;

    interface Item extends vscode.QuickPickItem {
        action: 'browse' | 'auto';
    }
    const items: Item[] = [
        {
            label: '$(folder-opened) Browse for executable…',
            detail: 'Pick an `fpp_lsp_server` binary and save it to `fpp.serverPath`.',
            action: 'browse',
        },
        {
            label: '$(sync) Auto-discover',
            detail: 'Clear `fpp.serverPath`: use the bundled server, or one from the venv or PATH.',
            description: hasOverride ? undefined : '(current)',
            action: 'auto',
        },
    ];

    const picked = await ui.showQuickPick(items, {
        title: 'Select FPP language server',
        canPickMany: false,
    });
    if (!picked) {
        return false;
    }

    const target = vscode.workspace.workspaceFolders?.length
        ? vscode.ConfigurationTarget.Workspace
        : vscode.ConfigurationTarget.Global;
    const config = vscode.workspace.getConfiguration();

    if (picked.action === 'auto') {
        if (!hasOverride) {
            return false;
        }
        await config.update('fpp.serverPath', undefined, target);
        return true;
    }

    // Browse for an executable.
    const choice = await ui.showOpenDialog({
        openLabel: 'Select server',
        canSelectFiles: true,
        canSelectFolders: false,
        canSelectMany: false,
        defaultUri: hasOverride ? vscode.Uri.file(configured) : undefined,
        title: 'Select the fpp_lsp_server executable',
    });
    if (!choice?.length) {
        return false;
    }
    await config.update('fpp.serverPath', choice[0].fsPath, target);
    return true;
}

/** Every `fpp_lsp_server` on the current `PATH`, in `PATH` order. */
async function onPath(): Promise<string[]> {
    const pathVar = process.env.PATH ?? '';
    const sep = isWindows ? ';' : ':';
    const exts = isWindows ? ['.exe', '.cmd', '.bat', ''] : [''];
    const found: string[] = [];
    for (const dir of pathVar.split(sep)) {
        if (!dir) {
            continue;
        }
        for (const ext of exts) {
            const exe = path.join(dir, EXE_NAME + ext);
            if (await pathExists(exe)) {
                found.push(exe);
            }
        }
    }
    return found;
}
