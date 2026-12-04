// End-to-end test of the extension in a real (headless) VS Code.
//
// Downloads VS Code, opens a scratch FPP project with this extension loaded in
// development mode and `fpp.serverPath` pointing at the language server built
// from this repository, then runs `suite.js` inside the extension host.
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

const files = {
    ".fpp-lsp": "scanWorkspace: true\n",
    ".vscode/settings.json": JSON.stringify({
        "fpp.serverPath": server,
        "fpp.checkForUpdates": false,
    }),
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

async function main() {
    if (!fs.existsSync(server)) {
        throw new Error(`language server not found: ${server}`);
    }
    const workspace = fs.mkdtempSync(path.join(os.tmpdir(), "fpp-e2e-"));
    for (const [name, text] of Object.entries(files)) {
        const file = path.join(workspace, name);
        fs.mkdirSync(path.dirname(file), { recursive: true });
        fs.writeFileSync(file, text);
    }
    try {
        await runTests({
            extensionDevelopmentPath: extensionRoot,
            extensionTestsPath: path.join(__dirname, "suite.js"),
            launchArgs: [workspace, "--disable-extensions", "--disable-workspace-trust"],
        });
    } finally {
        fs.rmSync(workspace, { recursive: true, force: true });
    }
}

main().catch((err) => {
    console.error(err);
    process.exit(1);
});
