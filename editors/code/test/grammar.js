// The TextMate grammar (the VS Code extension and the IntelliJ plugin both
// ship syntaxes/fpp.tmLanguage.json) on the annotations of the connections
// of a direct connection graph (nasa/fpp 3dc4831): `@` before a connection
// and `@<` after it are documentation, a `#` comment is a comment, and
// nothing of the connection itself is.

const fs = require("fs");
const path = require("path");
const assert = require("assert");
const oniguruma = require("vscode-oniguruma");
const textmate = require("vscode-textmate");

const SOURCE = `topology T {
  connections C {
      @ Pre
    a.p -> b.q @< Post
  @ Pre 1
        @ Pre 2
    unmatched a.p[1]->b.q[1] @< Post 1
        @< Post 2
    b.p -> a.q, @ Pre after a comma
    b.p -> a.q # A comment @ not an annotation
    @ Pre of the last "connection" -> x.y
    b.p -> b.q
    @< Post of the last connection
  }
  connections D { a.p -> b.q @< Post on one line
  }
}
`;

const DOC = "comment.block.documentation.fpp";
const COMMENT = "comment.line.fpp";

// Per line: the text that is documentation, and the text that is a comment
const EXPECTED = [
    ["", ""],
    ["", ""],
    ["@ Pre", ""],
    ["@< Post", ""],
    ["@ Pre 1", ""],
    ["@ Pre 2", ""],
    ["@< Post 1", ""],
    ["@< Post 2", ""],
    ["@ Pre after a comma", ""],
    ["", "# A comment @ not an annotation"],
    ['@ Pre of the last "connection" -> x.y', ""],
    ["", ""],
    ["@< Post of the last connection", ""],
    ["", ""],
    ["@< Post on one line", ""],
    ["", ""],
    ["", ""],
];

async function main() {
    const wasm = fs.readFileSync(
        path.join(path.dirname(require.resolve("vscode-oniguruma")), "onig.wasm"),
    );
    await oniguruma.loadWASM(wasm.buffer.slice(wasm.byteOffset, wasm.byteOffset + wasm.byteLength));
    const file = path.join(__dirname, "..", "syntaxes", "fpp.tmLanguage.json");
    const registry = new textmate.Registry({
        onigLib: Promise.resolve({
            createOnigScanner: (patterns) => new oniguruma.OnigScanner(patterns),
            createOnigString: (text) => new oniguruma.OnigString(text),
        }),
        loadGrammar: async () => textmate.parseRawGrammar(fs.readFileSync(file, "utf8"), file),
    });
    const grammar = await registry.loadGrammar("source.fpp");
    assert(grammar, "the grammar is loaded");

    const lines = SOURCE.split("\n").slice(0, -1);
    assert.strictEqual(lines.length, EXPECTED.length);
    let stack = textmate.INITIAL;
    lines.forEach((line, index) => {
        const result = grammar.tokenizeLine(line, stack);
        stack = result.ruleStack;
        const text = (scope) =>
            result.tokens
                .filter((token) => token.scopes.includes(scope))
                .map((token) => line.slice(token.startIndex, token.endIndex))
                .join("");
        assert.deepStrictEqual(
            [text(DOC), text(COMMENT)],
            EXPECTED[index],
            `line ${index + 1}: ${line}`,
        );
        if (line.includes("unmatched")) {
            const keyword = result.tokens.find(
                (token) => line.slice(token.startIndex, token.endIndex) === "unmatched",
            );
            assert(keyword && keyword.scopes.length > 1, "unmatched is a keyword");
        }
    });
    console.log(`grammar: ${lines.length} lines of annotated connections`);
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
