// End-to-end test of the extension in a real (headless) VS Code.
//
// Downloads VS Code, opens a scratch FPP project with this extension loaded in
// development mode, and runs `suite.js` inside the extension host, once per way
// the extension can find the language server built from this repository:
//
//   setting   `fpp.serverPath` names it
//   bundled   it is in `server/` of the extension, as in a platform VSIX
//   path      it is on PATH
//
// With FPP_VSIX=<file> it runs one more way instead, the one users have:
//
//   vsix      the packaged extension, installed with `code --install-extension`
//             into a scratch extensions directory; this source tree is not
//             loaded, so the server can only be the one inside the package
//
// In `bundled`, `path` and `vsix` nothing is configured, and a decoy with the name of
// the server but without the fpp-rust marker (like the upstream fpp-tools
// server) is first on PATH and in the workspace venv. The decoy records being
// started; the extension must never start it.
//
//   cargo build --release -p fpp_lsp_server
//   yarn build && yarn test:e2e          (under xvfb-run on headless Linux)
//
// FPP_LSP_SERVER overrides the server executable. FPP_VSCODE=minimum runs the
// oldest VS Code that `engines.vscode` of package.json declares, in the first
// way only; without it the current stable one is run.

const fs = require("fs");
const os = require("os");
const path = require("path");
const { spawnSync } = require("child_process");
const {
    downloadAndUnzipVSCode,
    resolveCliArgsFromVSCodeExecutablePath,
    runTests,
} = require("@vscode/test-electron");

const extensionRoot = path.resolve(__dirname, "../..");
const exe = process.platform === "win32" ? "fpp_lsp_server.exe" : "fpp_lsp_server";
const server = path.resolve(
    process.env.FPP_LSP_SERVER || path.join(extensionRoot, "../../target/release", exe)
);
const bundleDir = path.join(extensionRoot, "server");
const minimum = process.env.FPP_VSCODE === "minimum";
const version = minimum
    ? require(path.join(extensionRoot, "package.json")).engines.vscode.replace(/^\^/, "")
    : "stable";
const vsix = process.env.FPP_VSIX && path.resolve(process.env.FPP_VSIX);

const files = {
    ".fpp-lsp": "scanWorkspace: true\n",
    "defs.fpp": [
        "module Demo {",
        "  @ A demo port",
        "  port Tick(count: U32)",
        "}",
        "",
    ].join("\n"),
    // For `fpp.load`: a project given by its locations file
    "locs.fpp": 'locate port Demo.Tick at "defs.fpp"\n',
    "machine.fpp": [
        "module Demo {",
        "  state machine Blink {",
        "    action light",
        "    signal toggle",
        "    initial enter Off",
        "    state Off { on toggle do { light } enter On }",
        "    state On { on toggle enter Off }",
        "  }",
        "}",
        "",
    ].join("\n"),
    // An included file. It is a model of its own too: the editor keeps it open
    // for the cases of the commands, whose projects do not all include it
    "held.fpp": 'module Held {\n  include "part.fppi"\n}\n',
    "part.fppi": "passive component Part { sync input port held: Demo.Tick }\n",
    // A file with one element to draw
    "whole.fpp": "module Only {\n  passive component Alone {\n  }\n}\n",
    // A topology with three wires from one instance to another (a bus when
    // wires are bundled) and one wire back
    "wired.fpp": [
        "module Wired {",
        "  port P",
        "  passive component Hub {",
        "    output port out: [3] P",
        "    sync input port back: P",
        "  }",
        "  passive component Sink {",
        "    sync input port $in: [3] P",
        "    output port back: P",
        "  }",
        "  instance hub: Hub base id 0x7000",
        "  instance sink: Sink base id 0x7100",
        "  topology Top {",
        "    instance hub",
        "    instance sink",
        "    connections Fan {",
        "      hub.out[0] -> sink.$in[0]",
        "      hub.out[1] -> sink.$in[1]",
        "      hub.out[2] -> sink.$in[2]",
        "      sink.back -> hub.back",
        "    }",
        "  }",
        "}",
        "",
    ].join("\n"),
    "uses.fpp": [
        "module Demo {",
        "  passive component Counter {",
        "    sync input port tick: Demo.Tick",
        "    sync input port bad:   Demo.Missing",
        "  }",
        // The diagram is of a component that the server has all of
        "  passive component Whole {",
        "    sync input port tick: Demo.Tick",
        "  }",
        "}",
        "",
    ].join("\n"),
};

// For the completion case: a model with names that are keywords, which the
// reference accepts (`scripts/server-fixtures.py` checks it)
const names = path.join(extensionRoot, "../../fpp_lsp_server/tests/models/completion-insert");
for (const name of fs.readdirSync(names)) {
    files[`names/${name}`] = fs.readFileSync(path.join(names, name), "utf8");
}

/** Write an executable that is not the fpp-rust server and logs each start that is not `--version`. */
function writeDecoy(file, log) {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(
        file,
        `#!/bin/sh\nif [ "$1" = --version ]; then echo "fpp_lsp_server 4.0.2"; exit 0; fi\necho started >> "${log}"\n`,
        { mode: 0o755 }
    );
}

/**
 * Install the packaged extension into a scratch extensions directory of
 * `workspace`. Returns what `runTests` needs to run the suite against it: an
 * empty extension as the one "under development", so that this source tree is
 * not loaded.
 */
async function installVsix(workspace) {
    const extensionsDir = path.join(workspace, "extensions");
    const [cli, ...cliArgs] = resolveCliArgsFromVSCodeExecutablePath(await downloadAndUnzipVSCode(version));
    const installed = spawnSync(
        cli,
        [...cliArgs, "--extensions-dir", extensionsDir, "--install-extension", vsix],
        { encoding: "utf8", stdio: "inherit", shell: process.platform === "win32" }
    );
    if (installed.status !== 0) {
        throw new Error(`installing ${vsix} failed`);
    }
    const bundled = fs
        .readdirSync(extensionsDir)
        .map((name) => path.join(extensionsDir, name, "server", exe))
        .filter((file) => fs.existsSync(file));
    if (bundled.length !== 1) {
        throw new Error(`the installed extension has no language server (${extensionsDir})`);
    }
    const stub = path.join(workspace, "stub-extension");
    fs.mkdirSync(stub);
    fs.writeFileSync(
        path.join(stub, "package.json"),
        JSON.stringify({ name: "fpp-e2e-stub", publisher: "test", version: "0.0.0", engines: { vscode: "*" } })
    );
    return { extensionDevelopmentPath: stub, launchArgs: ["--extensions-dir", extensionsDir] };
}

async function run(mode) {
    console.log(`--- VS Code ${version}, server from: ${mode}`);
    const workspace = fs.mkdtempSync(path.join(os.tmpdir(), "fpp-e2e-"));
    const decoyLog = path.join(workspace, "decoy.log");
    // The dialogs of the commands are those of the editor, which the suite
    // can close, not those of the operating system
    const settings = {
        "python.defaultInterpreterPath": "",
        "files.simpleDialog.enable": true,
        // The candidates of a completion are those of the server
        "editor.wordBasedSuggestions": "off",
    };
    let searchPath = process.env.PATH;
    if (mode === "setting") {
        settings["fpp.serverPath"] = server;
    } else {
        writeDecoy(path.join(workspace, ".venv/bin", exe), decoyLog);
        fs.writeFileSync(path.join(workspace, ".venv/pyvenv.cfg"), "");
        writeDecoy(path.join(workspace, "decoy-bin", exe), decoyLog);
        searchPath = [path.join(workspace, "decoy-bin"), searchPath].join(path.delimiter);
    }
    if (mode === "bundled") {
        fs.mkdirSync(bundleDir, { recursive: true });
        fs.copyFileSync(server, path.join(bundleDir, exe));
    } else if (mode === "path") {
        searchPath = [searchPath, path.dirname(server)].join(path.delimiter);
    }
    const all = { ...files, ".vscode/settings.json": JSON.stringify(settings) };
    for (const [name, text] of Object.entries(all)) {
        const file = path.join(workspace, name);
        fs.mkdirSync(path.dirname(file), { recursive: true });
        fs.writeFileSync(file, text);
    }
    try {
        const extension =
            mode === "vsix"
                ? await installVsix(workspace)
                : { extensionDevelopmentPath: extensionRoot, launchArgs: ["--disable-extensions"] };
        await runTests({
            version,
            extensionDevelopmentPath: extension.extensionDevelopmentPath,
            extensionTestsPath: path.join(__dirname, "suite.js"),
            extensionTestsEnv: { PATH: searchPath, FPP_E2E_MODE: mode },
            launchArgs: [workspace, ...extension.launchArgs, "--disable-workspace-trust"],
        });
        if (fs.existsSync(decoyLog)) {
            throw new Error("the extension started a server that is not the fpp-rust build");
        }
    } finally {
        fs.rmSync(workspace, { recursive: true, force: true });
        // The picture that the suite exports
        fs.rmSync(`${workspace}.svg`, { force: true });
        if (mode === "bundled") {
            fs.rmSync(bundleDir, { recursive: true, force: true });
        }
    }
}

async function main() {
    if (vsix) {
        await run("vsix");
        return;
    }
    if (!fs.existsSync(server)) {
        throw new Error(`language server not found: ${server}`);
    }
    if (fs.existsSync(bundleDir)) {
        throw new Error(`remove ${bundleDir}: it would be used in every mode`);
    }
    // The decoy is a shell script
    const modes = minimum || process.platform === "win32" ? ["setting"] : ["setting", "bundled", "path"];
    for (const mode of modes) {
        await run(mode);
    }
}

main().catch((err) => {
    console.error(err);
    process.exit(1);
});
