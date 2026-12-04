import { execFile } from 'child_process';

/**
 * Identity of a language server executable.
 *
 * `fpp_lsp_server --version` of the fpp-rust build prints
 * `fpp_lsp_server <version> (fpp-rust)`. The upstream fpp-tools server (the
 * PyPI package `fprime-fpp-lsp`) has the same executable name but not the
 * marker, so the extension can tell the two apart.
 */
export interface ServerIdentity {
    /** The version token, e.g. `0.3.1`. */
    version?: string;
    /** True if the executable is the fpp-rust build. */
    isFppRust: boolean;
}

/** Parse the output of `fpp_lsp_server --version`. */
export function parseServerIdentity(stdout: string): ServerIdentity {
    const match = stdout.match(/(\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?)/);
    return { version: match?.[1], isFppRust: /\(fpp-rust\)/.test(stdout) };
}

/** Run `<exe> --version`; undefined if the executable cannot be run. */
export function serverIdentity(serverPath: string): Promise<ServerIdentity | undefined> {
    return new Promise((resolve) => {
        execFile(serverPath, ['--version'], { timeout: 5000 }, (err, stdout) => {
            resolve(err ? undefined : parseServerIdentity(stdout));
        });
    });
}
