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
// In `bundled` and `path` nothing is configured, and a decoy with the name of
// the server but without the fpp-rust marker (like the upstream fpp-tools
// server) is first on PATH and in the workspace venv. The decoy records being
// started; the extension must never start it.
//
//   cargo build --release -p fpp_lsp_server
//   yarn build && yarn test:e2e          (under xvfb-run on headless Linux)
//
// FPP_LSP_SERVER overrides the server executable.

const fs = require("fs");
const os = require("os");
const path = require("path");
const { runTests } = require("@vscode/test-electron");

const extensionRoot = path.resolve(__dirname, "../..");
const exe = process.platform === "win32" ? "fpp_lsp_server.exe" : "fpp_lsp_server";
const server = path.resolve(
    process.env.FPP_LSP_SERVER || path.join(extensionRoot, "../../target/release", exe)
);
const bundleDir = path.join(extensionRoot, "server");

const files = {
    ".fpp-lsp": "scanWorkspace: true\n",
    "defs.fpp": [
        "module Demo {",
        "  @ A demo port",
        "  port Tick(count: U32)",
        "}",
        "",
    ].join("\n"),
    "uses.fpp": [
        "module Demo {",
        "  passive component Counter {",
        "    sync input port tick: Demo.Tick",
        "    sync input port bad:   Demo.Missing",
        "  }",
        "}",
        "",
    ].join("\n"),
};

/** Write an executable that is not the fpp-rust server and logs each start that is not `--version`. */
function writeDecoy(file, log) {
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(
        file,
        `#!/bin/sh\nif [ "$1" = --version ]; then echo "fpp_lsp_server 4.0.2"; exit 0; fi\necho started >> "${log}"\n`,
        { mode: 0o755 }
    );
}

async function run(mode) {
    console.log(`--- server from: ${mode}`);
    const workspace = fs.mkdtempSync(path.join(os.tmpdir(), "fpp-e2e-"));
    const decoyLog = path.join(workspace, "decoy.log");
    const settings = { "python.defaultInterpreterPath": "" };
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
        await runTests({
            extensionDevelopmentPath: extensionRoot,
            extensionTestsPath: path.join(__dirname, "suite.js"),
            extensionTestsEnv: { PATH: searchPath },
            launchArgs: [workspace, "--disable-extensions", "--disable-workspace-trust"],
        });
        if (fs.existsSync(decoyLog)) {
            throw new Error("the extension started a server that is not the fpp-rust build");
        }
    } finally {
        fs.rmSync(workspace, { recursive: true, force: true });
        if (mode === "bundled") {
            fs.rmSync(bundleDir, { recursive: true, force: true });
        }
    }
}

async function main() {
    if (!fs.existsSync(server)) {
        throw new Error(`language server not found: ${server}`);
    }
    if (fs.existsSync(bundleDir)) {
        throw new Error(`remove ${bundleDir}: it would be used in every mode`);
    }
    // The decoy is a shell script
    const modes = process.platform === "win32" ? ["setting"] : ["setting", "bundled", "path"];
    for (const mode of modes) {
        await run(mode);
    }
}

main().catch((err) => {
    console.error(err);
    process.exit(1);
});
