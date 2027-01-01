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
    // Outside a connection graph: the text, and the scope that it has
    // (review of area 3, T2: the plants of `tests/plants/grammar`)
    const TOKENS = [
        ["constant a = true", "true", "support.type.builtin.ts"],
        ["constant a = false", "false", "support.type.builtin.ts"],
        ["constant a = 1 # the rest", "# the rest", COMMENT],
        ["# a line", "# a line", COMMENT],
        ['constant a = "x\\"y"', '\\"', "constant.character.escape.fpp"],
        ['constant a = """x\\ny"""', "\\n", "constant.character.escape.fpp"],
        ...["U8", "I8", "U16", "I16", "U32", "I32", "U64", "I64", "F32", "F64"].map(
            (type) => [`type T = ${type}`, type, "support.type.primitive.fpp"],
        ),
    ];
    // Every keyword of the language, written out: a list cut short is seen
    const KEYWORDS = [
        "action", "always", "array", "assert", "at", "base", "block", "bool", "change",
        "choice", "command", "component", "connections", "constant", "container", "cpu",
        "default", "do", "drop", "else", "enter", "entry", "enum", "event", "exit", "expand",
        "format", "get", "group", "guard", "health", "hook", "id", "if", "import", "in", "include",
        "initial", "input", "instance", "interface", "internal", "locate", "machine", "match",
        "module", "omit", "on", "opcode", "orange", "output", "packet", "packets", "param",
        "phase", "port", "priority", "private", "product", "queue", "record", "recv", "red",
        "ref", "reg", "request", "resp", "save", "send", "serial", "set", "severity", "signal",
        "size", "sizeof", "stack", "state", "string", "struct", "telemetry", "template", "text",
        "throttle", "time", "topology", "type", "unmatched", "update", "with", "yellow",
    ];
    for (const keyword of KEYWORDS) {
        TOKENS.push([`${keyword} x`, keyword, "storage.type.class.fpp"]);
    }
    // A name, except in a definition
    TOKENS.push(["vector V = <3> U8", "vector", "storage.type.class.fpp"]);
    TOKENS.push(["constant vector = 1", "constant", "storage.type.class.fpp"]);
    for (const [line, text, scope] of TOKENS) {
        const found = grammar
            .tokenizeLine(line, textmate.INITIAL)
            .tokens.filter((token) => token.scopes.includes(scope))
            .map((token) => line.slice(token.startIndex, token.endIndex))
            .join("");
        assert.strictEqual(found, text, `${scope} in: ${line}`);
    }
    console.log(`grammar: ${lines.length} lines of annotated connections, ${TOKENS.length} tokens`);
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});
