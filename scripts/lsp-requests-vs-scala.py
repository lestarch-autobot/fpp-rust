#!/usr/bin/env python3
"""The answers of the language server against the reference (Scala), model
by model: an oracle that shares no code with the server (docs/lsp-oracles.md).

usage: lsp-requests-vs-scala.py [--jobs N] [--fprime DIR] [--only TEXT] [--no-corpus]
                                [--planted KIND|each]

The models: every `.fpp` file of the tests of the tools of the reference and
of tests/supplemental (up to 20,000 bytes), each alone in a workspace with
the files of its directory that are no models; with `--fprime`, the model of
the Ref deployment of that checkout of F Prime with its test models (the
`test` directories and FppTestProject; not `cmake/test`) as one workspace. A model
that the reference rejects, or whose lines an editor counts otherwise (form
feeds, lone carriage returns), is counted and not compared.

What the reference resolves comes from scripts/scala-oracle/UseDefs.java
(`Analysis.useDefMap`, the maps of its state machines, components and
topologies). The tokens of each file are those of the lexer of this script.
On every model that the reference accepts:

- definition, references, hover: on the first and last character of every
  identifier. A use or the name of a definition: the definition is the name
  of the symbol of the reference, the references are the uses that the
  reference has of the definitions written at that name, there is a hover,
  and each reference asked in turn answers that same definition. A port or
  channel after an instance: its definition in the component. A use of a
  template parameter (the reference resolves it to the argument of each
  expansion): the parameter of that name in the template around it. Every
  hover covers the identifier under the cursor. Keywords, literals,
  comments and punctuation: no answer.
- semantic tokens: the token at every use and name is of the type of the
  kind of its symbol; the tokens of a range are exactly the full tokens
  that have a character in it (a token that only touches the range at its
  start or end is not one), asked for the whole file, every line, the part
  of each line between and inside its tokens, and twelve spans drawn from a
  seed per file; after an edit, the delta applied to the previous tokens is
  the full tokens of the new text.
- completion: at the start of every identifier that the reference resolves
  to something written elsewhere (a use, each part of a qualified name, a
  use of a template parameter, a port or channel after an instance) and
  after each of its characters but the last, the candidates include the
  name written (the client filters by what is written). The ports of
  `match` and the candidates themselves (each has a definition when it is
  written in place of the use) are compared by the sweep of the server
  (`navigation_sweep_tests.rs`), which shares the resolution of the server.
- references of a port or channel after an instance: the use is among
  them, and each of them asked in turn answers that port or channel.
- document links: one link for each `include`, on its string, to that file.
- formatting: the syntax tree of the reference (`fpp-syntax -a`) of the
  formatted file is the tree of the file. (Where the runtime of the reference
  ends on the formatted copy, there is no tree: a failure. The four models
  of `REFERENCE_ENDS`, on which it does, are not asked, and are counted
  and printed.)
- code actions: a packet set of a model that the reference accepts has no
  action. The same model with the `omit` list of the set removed, or its
  first packet emptied, when the reference then reports a channel "neither
  used nor marked as omitted": there is one action in the set, and with its
  edit applied the reference no longer reports that error. The range of the
  request: there is that action exactly when the range shares a position
  with the packet set (its ends included), asked at and around both ends of
  the set, for the file before, after and around it, and for twelve spans
  drawn from a seed per variant.

With `--planted`, the workspace of every model gets one more file, which
the reference never sees: a model of its own module with one error
(fpp_lsp_server/tests/models/planted: a name of `kinds.tsv`, or `each` for
the errors in turn, model by model). Every answer above must be the same:
an error in one file takes nothing from the other files. (The sweep of the
server, `unrelated_error_tests.rs`, compares the answers with and without
the error; this one compares them with the reference, so an answer that is
missing both times does not pass.)

Fails unless every kind of symbol, every construct and every request was
compared at least once, on the corpus.
"""
import argparse
import bisect
import collections
import concurrent.futures
import json
import os
import pathlib
import queue
import random
import re
import shutil
import subprocess
import sys
import threading
import zlib

import scala_oracle
from scratch import remove_tree

ROOT = pathlib.Path(__file__).resolve().parent.parent
SERVER = ROOT / "target/release/fpp_lsp_server"
SCRATCH = ROOT / "target/lsp-requests-vs-scala"
BYTES = 20_000
# The `test` directories below them are models too, and FppTestProject:
# they include one file at several places (a state machine in a module and
# in a component), which no other model of F Prime does. Left out:
# `cmake/test`, whose projects define the configuration again
# (`FwSizeType`): the reference rejects them in one model with `default`
MODEL_DIRS = ["CFDP", "Drv", "Fpp", "Fw", "Os", "Svc", "Utils", "cmake", "default",
              "TestDeploymentsProject/Ref", "FppTestProject"]

KEYWORDS = set("""F32 F64 I16 I32 I64 I8 U16 U32 U64 U8 action active activity always array
assert async at base block bool change choice command component connections constant
container cpu default deployment diagnostic dictionary do drop else enter entry enum event
every exit expand external false fatal format get group guard guarded health high hook id if
implements import include initial input instance interface internal locate low machine match
module omit on opcode orange output packet packets param passive phase port priority product
queue queued record recv red ref reg request resp save send serial set severity signal size
sizeof stack state string struct sync system telemetry template text throttle time topology
true type unmatched update warning with yellow""".split())
TOKEN = re.compile(r'''
 (?P<ws>[ \t\r\n]+|\\\r?\n)
|(?P<comment>\#[^\n]*)
|(?P<annot>@<?[^\n]*)
|(?P<mstr>"""(?:.|\n)*?""")
|(?P<str>"(?:\\.|[^"\\\n])*")
|(?P<ident>\$?[A-Za-z_][A-Za-z0-9_]*)
|(?P<num>0[xX][0-9a-fA-F]+|\d+\.\d*(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?|\d+(?:[eE][+-]?\d+)?)
|(?P<punct>->|[^\s])
''', re.X)
# The type of the semantic token of each kind of symbol of the reference
TOKEN_TYPE = {
    "AbsType": "abstractType", "AliasType": "aliasType", "Array": "arrayType",
    "Component": "component", "ComponentInstance": "componentInstance",
    "Constant": "constant", "Enum": "enumType", "EnumConstant": "enumConstant",
    "Interface": "interface", "Module": "module", "Port": "port",
    "StateMachine": "stateMachine", "Struct": "structType", "Template": "template",
    "Topology": "topology", "Action": "action", "Guard": "guard", "Signal": "signal",
    "State": "state", "Choice": "choice",
}
MEMBERS = ("Action", "Guard", "Signal", "State", "Choice")
# What must have been compared at least once
REQUIRED = [f"kind {kind}" for kind in TOKEN_TYPE] + [
    "kind template parameter", "use", "name of a definition", "part of a qualified name",
    "member of a state machine", "port or channel of an instance", "use in a template",
    "token that is no identifier", "hover", "reference asked back", "semantic token",
    "semantic tokens of a range", "semantic token in a range", "semantic tokens delta",
    "completion", "completion of a use", "completion of a port or channel of an instance",
    "completion of a use of a template parameter",
    "completion of a use of a definition that is no symbol", "document link", "action of a range",
    "no action of a range",
    "formatted file", "packet set without an action", "action applied",
    "later definition of a module", "definition that is no symbol",
    "use of a definition that is no symbol", "references of a definition that is no symbol",
]


class Token:
    __slots__ = ("kind", "text", "start", "end", "line", "col", "eline", "ecol")


def utf16(text):
    return len(text.encode("utf-16-le")) // 2


def tokenize(text):
    """The tokens of a text that are no blanks, with the positions of an editor"""
    starts = [0] + [m.end() for m in re.finditer("\n", text)]

    def position(offset):
        line = bisect.bisect_right(starts, offset) - 1
        return line, utf16(text[starts[line]:offset])

    tokens, at = [], 0
    while at < len(text):
        m = TOKEN.match(text, at)
        if not m:
            at += 1
            continue
        at = m.end()
        if m.lastgroup == "ws":
            continue
        token = Token()
        token.kind, token.text, token.start, token.end = m.lastgroup, m.group(), m.start(), m.end()
        if token.kind == "ident" and token.text in KEYWORDS:
            token.kind = "kw"
        token.line, token.col = position(token.start)
        token.eline, token.ecol = position(token.end)
        tokens.append(token)
    return tokens


def name_of(token):
    return token.text[1:] if token.text.startswith("$") else token.text


class Client:
    def __init__(self):
        self.process = subprocess.Popen([str(SERVER)], stdin=subprocess.PIPE,
                                        stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        self.next_id = 0
        self.responses = {}
        self.changed = threading.Condition()
        self.notifications = queue.Queue()
        self.dead = False
        threading.Thread(target=self._read, daemon=True).start()

    def _send(self, message):
        body = json.dumps({"jsonrpc": "2.0", **message}).encode()
        self.process.stdin.write(b"Content-Length: %d\r\n\r\n" % len(body) + body)
        self.process.stdin.flush()

    def _read(self):
        out = self.process.stdout
        try:
            while True:
                length = None
                while True:
                    line = out.readline()
                    if not line:
                        raise EOFError
                    if not line.strip():
                        break
                    name, _, value = line.decode().partition(":")
                    if name.lower() == "content-length":
                        length = int(value)
                message = json.loads(out.read(length))
                if "method" not in message:
                    with self.changed:
                        self.responses[message.get("id")] = message
                        self.changed.notify_all()
                elif "id" in message:
                    self._send({"id": message["id"], "result": None})
                else:
                    self.notifications.put(message)
        except Exception:
            with self.changed:
                self.dead = True
                self.changed.notify_all()

    def notify(self, method, params):
        self._send({"method": method, "params": params})

    def send(self, method, params):
        self.next_id += 1
        self._send({"id": self.next_id, "method": method, "params": params})
        return self.next_id

    def wait(self, ident, timeout=300):
        with self.changed:
            self.changed.wait_for(lambda: ident in self.responses or self.dead, timeout)
            if ident not in self.responses:
                raise RuntimeError(f"no answer (server ended: {self.dead})")
            answer = self.responses.pop(ident)
        if "error" in answer:
            raise RuntimeError(f"error: {answer['error']}")
        return answer["result"]

    def request(self, method, params):
        return self.wait(self.send(method, params))

    def start(self, root):
        self.request("initialize", {
            "processId": None, "rootUri": root.as_uri(),
            "workspaceFolders": [{"uri": root.as_uri(), "name": "model"}],
            "capabilities": {"window": {"workDoneProgress": True}}})
        self.notify("initialized", {})
        while True:
            message = self.notifications.get(timeout=300)
            if message["method"] == "$/progress" and message["params"]["value"]["kind"] == "end":
                return

    def open(self, uri, text, version=1):
        self.notify("textDocument/didOpen", {"textDocument": {
            "uri": uri, "languageId": "fpp", "version": version, "text": text}})

    def change(self, uri, text, version):
        self.notify("textDocument/didChange", {
            "textDocument": {"uri": uri, "version": version}, "contentChanges": [{"text": text}]})

    def stop(self):
        try:
            self.request("shutdown", None)
            self.notify("exit", None)
            return self.process.wait(timeout=60)
        except Exception:
            self.process.kill()
            return -1


def oracle(requests, jobs, options=()):
    """The answer (status, rows, last line) of the reference to each request
    (a list of words), in order, from `jobs` Java runtimes at a time"""
    classpath = f"{scala_oracle.REFERENCE_BIN / 'fpp.jar'}:{scala_oracle.CLASSES}"
    command = [scala_oracle.java_tool("java"), "-XX:-UsePerfData", "-Xmx2g", *options, "-cp", classpath, "UseDefs"]
    env = {k: v for k, v in os.environ.items() if k != "JDK_JAVA_OPTIONS"}

    def run(indices):
        """The answers of one runtime: all of them, or those before the
        request on which it ended (out of memory, or after 10 minutes)"""
        text = "".join("\t".join(requests[i]) + "\n" for i in indices)
        process = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                   stderr=subprocess.DEVNULL, env=env)
        try:
            out, _ = process.communicate(text.encode(), timeout=600)
        except subprocess.TimeoutExpired:
            process.kill()
            out, _ = process.communicate()
        answers, rows = [], None
        for line in out.decode(errors="replace").split("\n"):
            if rows is None:
                if line == "BEGIN":
                    rows = []
            elif line.startswith("END\t"):
                answers.append((line.split("\t")[1], rows, line))
                rows = None
            else:
                rows.append(line)
        return answers

    def share(indices):
        answers = []
        while len(answers) < len(indices):
            answers += run(indices[len(answers):])
            if len(answers) < len(indices):
                answers.append(("ENDED", [], "END\tENDED"))
        return list(zip(indices, answers))

    # A runtime keeps the locations of every model it has read: it answers
    # a share of at most 100 requests and ends
    answers = [None] * len(requests)
    shares = [list(range(start, min(start + 100, len(requests))))
              for start in range(0, len(requests), 100)]
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        for part in pool.map(share, shares):
            for index, answer in part:
                answers[index] = answer
    return answers


def editor_lines(text):
    """Whether the lines of the reference are the lines of an editor"""
    return not re.search(r"\f|\r(?!\n)|[\x0b\x85\u2028\u2029]", text)


# The tests on whose formatted copy the runtime of the reference ends:
# modules nested hundreds of levels deep, which it parses at its limit.
# On any other model that is a failure
REFERENCE_ENDS = (
    "fpp-syntax/rev4_nest_mod_257",
    "fpp-to-cpp/rev4_nest_mod_paren_600",
    "fpp-to-fpp/rev4_nest_mod_1000",
    "fpp-to-fpp/rev4_nest_mod_paren_600",
)

class Model:
    """A workspace, the files that the reference analyzes as one model, and
    the name under which failures are reported"""

    def __init__(self, name, workspace, files):
        self.name, self.workspace, self.files = name, workspace, files
        self.counts = collections.Counter()
        self.failures = []
        self.formatted = []   # (file, formatted copy)
        self.actions = []     # (variant file, edited copy)
        self.variants = {}    # variant file -> (file, offset in the packet set)

    def fail(self, what, path, token, detail=""):
        self.counts["FAIL " + what] += 1
        place = f"{os.path.relpath(path, self.workspace)}:{token.line + 1}:{token.col + 1}"
        self.failures.append(f"{self.name}: {place} `{token.text[:40]}`: {what} {detail}"[:600])


class Files:
    """The texts and tokens of the files of a workspace"""

    def __init__(self):
        self.text, self.tokens, self.index, self.starts = {}, {}, {}, {}

    def load(self, path):
        if path not in self.tokens:
            try:
                text = pathlib.Path(path).read_bytes().decode("utf-8")
            except (OSError, UnicodeDecodeError):
                text = ""
            self.text[path] = text
            self.tokens[path] = tokenize(text)
            self.index[path] = {t.start: i for i, t in enumerate(self.tokens[path])}
            self.starts[path] = [0] + [m.end() for m in re.finditer("\n", text)]
        return self.tokens[path]

    def at(self, path, line, column):
        """The index of the token at a location of the reference"""
        self.load(path)
        starts, text = self.starts[path], self.text[path]
        line, column = int(line), int(column)
        if not 1 <= line <= len(starts):
            return None
        offset, units = starts[line - 1], column - 1
        while units > 0 and offset < len(text):
            units -= utf16(text[offset])
            offset += 1
        return self.index[path].get(offset)

    def name_token(self, path, line, column, name):
        """The token of the name of the definition at a location"""
        tokens, i = self.load(path), self.at(path, line, column)
        if i is None:
            return None
        # A definition starts with keywords, then its name. (An enum and
        # its constants that a state machine implies have the location
        # of the state machine or of a state, and no written name.)
        for j in range(i, len(tokens)):
            if tokens[j].kind != "kw":
                named = tokens[j].kind == "ident" and name_of(tokens[j]) == name
                return j if named else None
        return None


def expectations(model, files, rows):
    """From the rows of the reference: the definitions (name tokens) that
    each identifier token uses or names, and what else each token is"""
    counts = model.counts
    chain_of = {}
    for path in list(files.tokens):
        tokens = files.tokens[path]
        code = [k for k, t in enumerate(tokens) if t.kind not in ("comment", "annot")]
        j = 0
        while j < len(code):
            if tokens[code[j]].kind == "ident":
                chain = [code[j]]
                while (j + 2 < len(code) and tokens[code[j + 1]].text == "."
                       and tokens[code[j + 2]].kind == "ident"):
                    chain.append(code[j + 2])
                    j += 2
                for k in chain:
                    chain_of[(path, k)] = chain
            j += 1
    rows = [row.split("\t") for row in rows]
    symbols, uses, parameters, expanded = {}, collections.defaultdict(set), set(), set()
    for row in rows:
        if row[0] in ("USE", "SMUSE"):
            _, f, l, c, flags, kind, q, df, dl, dc, _ = row
            i = files.at(f, l, c) if f != "?" else None
            if i is not None and files.tokens[f][i].text == "." and (f, i + 1) in chain_of:
                i += 1
            if i is None or (f, i) not in chain_of:
                counts["[oracle] use that is not written"] += 1
                continue
            head = chain_of[(f, i)][0]
            if "X" in flags:
                expanded.add((f, head))
            if kind.startswith("Template") and kind.endswith("Arg"):
                parameters.add((f, head, q.split(".")[-1]))
                continue
            key = (kind, q, df, int(dl), int(dc))
            symbols[key] = True
            uses[(f, head)].add(key)
        elif row[0] == "SYM":
            _, kind, q, df, dl, dc, _ = row
            symbols[(kind, q, df, int(dl), int(dc))] = True
    # The token of the name of each symbol
    name_at, named = {}, collections.defaultdict(set)
    for key in symbols:
        kind, q, f, l, c = key
        j = files.name_token(f, l, c, q.split("::")[-1].split(".")[-1]) if f != "?" else None
        if j is None:
            counts[f"[oracle] symbol without a written name: {kind}"] += 1
            continue
        name_at[key] = (f, j)
        named[(f, j)].add(key)
    # The part of its qualified name at which each use is written
    used = collections.defaultdict(set)
    for (f, head), keys in uses.items():
        chain = chain_of[(f, head)]
        names = [name_of(files.tokens[f][i]) for i in chain]
        placed, open_ = [], []
        for key in keys:
            q = key[1]
            if "::" in q:
                parts = [n + 1 for n, name in enumerate(names) if name == q.split("::")[1]]
            else:
                qualified = q.split(".")
                parts = [n for n in range(1, len(names) + 1) if names[:n] == qualified[-n:]]
            if not parts:
                counts["[oracle] use whose name is not written"] += 1
            elif len(parts) == 1:
                used[(f, chain[parts[0] - 1])].add(key)
                if "::" not in q:
                    placed.append((len(q.split(".")), parts[0]))
            else:
                open_.append((key, parts))
        for key, parts in open_:
            length = len(key[1].split("."))
            fits = [n + length - l for l, n in placed if n + length - l in parts]
            if fits:
                used[(f, chain[fits[0] - 1])].add(key)
            else:
                counts["[oracle] use at several parts of a name"] += 1
    # The uses of each name token: of every symbol written there (the body
    # of a template is the name of one symbol in each expansion)
    uses_of = collections.defaultdict(set)
    for (f, i), keys in used.items():
        for key in keys:
            if key in name_at:
                uses_of[name_at[key]].add((f, i))
    # The ports and channels of the components
    component_of, ports, channels = {}, collections.defaultdict(dict), collections.defaultdict(dict)
    component_at = {(k[2], k[3], k[4]): k[1] for k in symbols if k[0] == "Component"}
    for row in rows:
        if row[0] == "INST":
            component_of[row[1]] = component_at.get((row[2], int(row[3]), int(row[4])))
        elif row[0] in ("PORT", "TPORT"):
            ports[row[1]][row[2]] = tuple(row[3:6])
        elif row[0] == "TLM":
            channels[row[1]][row[2]] = tuple(row[3:6])

    def member(f, i):
        chain = chain_of[(f, i)]
        if len(chain) < 2 or chain[-1] != i:
            return None
        found, name = set(), name_of(files.tokens[f][i])
        for key in used.get((f, chain[-2]), ()):
            tables = []
            if key[0] == "ComponentInstance" and component_of.get(key[1]):
                tables = [ports[component_of[key[1]]], channels[component_of[key[1]]]]
            elif key[0] == "Topology":
                tables = [ports.get(key[1], {})]
            for table in tables:
                if name in table:
                    j = files.name_token(*table[name], name)
                    if j is not None:
                        found.add((table[name][0], j))
        return found or None

    return chain_of, used, named, name_at, uses_of, member, parameters, expanded


def in_parameters(tokens, i):
    """Whether token `i` is the name of a parameter of a template"""
    if i < 1 or tokens[i - 1].kind != "kw" or tokens[i - 1].text == "template":
        return False
    depth, j = 0, i - 1
    while j >= 0 and not (tokens[j].text == "(" and depth == 0):
        depth += {")": 1, "(": -1}.get(tokens[j].text, 0)
        j -= 1
    return (j >= 3 and tokens[j - 2].text == "template"
            and tokens[i - 2].text in ("(", ","))


def locations(result):
    if result is None:
        return set()
    if isinstance(result, dict):
        result = [result]
    found = set()
    for one in result:
        uri = one.get("uri") or one.get("targetUri")
        r = one.get("range") or one.get("targetSelectionRange")
        found.add((uri, r["start"]["line"], r["start"]["character"],
                   r["end"]["line"], r["end"]["character"]))
    return found


def decode(data, legend):
    """Semantic tokens as {(line, column): (length, type)}"""
    tokens, line, column = {}, 0, 0
    for i in range(0, len(data), 5):
        dl, dc, length, kind, _ = data[i:i + 5]
        line, column = line + dl, (column + dc if dl == 0 else dc)
        tokens[(line, column)] = (length, legend[kind])
    return tokens


def packet_sets(tokens):
    """(index of `{`, index of its `}`) of each telemetry packet set"""
    sets = []
    for i, token in enumerate(tokens):
        if (token.text == "packets" and i > 0 and tokens[i - 1].text == "telemetry"
                and i + 2 < len(tokens) and tokens[i + 2].text == "{"):
            depth, j = 0, i + 2
            while j < len(tokens):
                depth += {"{": 1, "}": -1}.get(tokens[j].text, 0) if tokens[j].kind == "punct" else 0
                if depth == 0:
                    sets.append((i + 2, j))
                    break
                j += 1
    return sets


def block_after(tokens, at, end):
    """(index of `{`, index of `}`) of the first block after token `at`"""
    j = at
    while j < end and tokens[j].text != "{":
        j += 1
    depth, k = 0, j
    while k <= end:
        depth += {"{": 1, "}": -1}.get(tokens[k].text, 0) if tokens[k].kind == "punct" else 0
        if depth == 0:
            return j, k
        k += 1
    return None


def variants(text, tokens):
    """The texts in which the channels of a packet set are no longer all
    covered: without its `omit` list, or with its first packet emptied"""
    found = []
    for open_, close in packet_sets(tokens):
        for word in ("omit", "packet"):
            at = next((i for i in range(open_ + 1, close) if tokens[i].text == word
                       and tokens[i].kind == "kw"), None)
            block = at is not None and block_after(tokens, at, close)
            if not block:
                continue
            if word == "omit":
                changed = text[:tokens[at].start] + text[tokens[block[1]].end:]
            else:
                changed = text[:tokens[block[0]].end] + text[tokens[block[1]].start:]
            found.append((changed, tokens[open_].end))
    return found


def apply_edits(text, edits):
    """A text with the edits of the server applied"""
    lines = [0] + [m.end() for m in re.finditer("\n", text)]

    def offset(position):
        if position["line"] >= len(lines):
            return len(text)
        at, units = lines[position["line"]], position["character"]
        while units > 0 and at < len(text) and text[at] != "\n":
            units -= utf16(text[at])
            at += 1
        return at

    for edit in sorted(edits, key=lambda e: (e["range"]["start"]["line"],
                                             e["range"]["start"]["character"]), reverse=True):
        text = (text[:offset(edit["range"]["start"])] + edit["newText"]
                + text[offset(edit["range"]["end"]):])
    return text


def sweep(model, rows):
    """Ask the server about every token of a model"""
    files = Files()
    # The files of the model: the ones given to the reference and what they
    # include. (Of another file the reference says nothing, and the server
    # reads an open one as a model of its own.)
    swept, queue = [], list(model.files)
    while queue:
        path = queue.pop()
        if path in swept or not os.path.isfile(path):
            continue
        swept.append(path)
        files.load(path)
        tokens = files.tokens[path]
        for i, t in enumerate(tokens[:-1]):
            if t.text == "include" and t.kind == "kw" and tokens[i + 1].kind == "str":
                queue.append(os.path.normpath(os.path.join(
                    os.path.dirname(path), tokens[i + 1].text.strip('"'))))
    swept.sort()
    chain_of, used, named, name_at, uses_of, member, parameters, expanded = \
        expectations(model, files, rows)
    parameter_at = {(f, i): name for f, i, name in parameters}
    counts = model.counts
    client = Client()
    client.start(model.workspace)
    legend = None
    asked_back = {}
    listed, resolved_to = {}, {}

    def place(path, i):
        t = files.tokens[path][i]
        return (pathlib.Path(path).as_uri(), t.line, t.col, t.eline, t.ecol)

    def show(found):
        return sorted((os.path.basename(u), a + 1, b + 1) for u, a, b, _, _ in found)

    for path in swept:
        tokens, text = files.tokens[path], files.text[path]
        uri = pathlib.Path(path).as_uri()
        client.open(uri, text)
        document = {"textDocument": {"uri": uri}}

        def at(line, character):
            return {**document, "position": {"line": line, "character": character}}

        pending = []
        answers = collections.defaultdict(dict)

        def drain():
            # The server measures a request from its arrival: the requests
            # of a whole file sent at once are no session of an editor
            for i, what, ident in pending:
                try:
                    answers[i][what] = client.wait(ident)
                except RuntimeError as error:
                    answers[i][what] = error
            pending.clear()

        for i, t in enumerate(tokens):
            if len(pending) >= 64:
                drain()
            if t.kind == "ident":
                first, last = at(t.line, t.col), at(t.eline, t.ecol - 1)
                pending += [
                    (i, "d0", client.send("textDocument/definition", first)),
                    (i, "d1", client.send("textDocument/definition", last)),
                    (i, "h0", client.send("textDocument/hover", first)),
                    (i, "h1", client.send("textDocument/hover", last)),
                    (i, "r0", client.send("textDocument/references",
                                          {**first, "context": {"includeDeclaration": False}})),
                    (i, "r1", client.send("textDocument/references",
                                          {**last, "context": {"includeDeclaration": True}})),
                ]
                # Completion: at the start and after each character but the
                # last (asked at every identifier, compared where the
                # reference resolves it to something written elsewhere)
                pending += [(i, f"c{n}", client.send("textDocument/completion", at(t.line, t.col + n)))
                            for n in range(t.ecol - t.col if t.eline == t.line else 1)]
                continue
            # The inside of a token: its ends may touch an identifier
            before = i > 0 and tokens[i - 1].end == t.start and tokens[i - 1].kind == "ident"
            after = i + 1 < len(tokens) and tokens[i + 1].start == t.end and tokens[i + 1].kind == "ident"
            if t.end - t.start >= 3 and t.kind != "punct":
                where = at(t.line, t.col + 1)
            elif t.kind == "kw" or (t.kind == "punct" and not before and not after):
                where = at(t.line, t.col)
            else:
                continue
            pending += [
                (i, "nd", client.send("textDocument/definition", where)),
                (i, "nh", client.send("textDocument/hover", where)),
                (i, "nr", client.send("textDocument/references",
                                      {**where, "context": {"includeDeclaration": True}})),
            ]
        drain()
        for i, a in sorted(answers.items()):
            t = tokens[i]
            errors = [str(v) for v in a.values() if isinstance(v, RuntimeError)]
            if errors:
                model.fail("request failed", path, t, errors[0])
                continue
            if t.kind != "ident":
                counts["token that is no identifier"] += 1
                if a["nd"] or a["nh"] or a["nr"]:
                    model.fail("answer on a token that is no identifier", path, t)
                continue
            counts["identifier"] += 1
            here = place(path, i)
            d0, d1 = locations(a["d0"]), locations(a["d1"])
            r0, r1 = locations(a["r0"]), locations(a["r1"])
            hover = a["h0"]
            if d0 != d1:
                model.fail("definition differs between first and last character", path, t)
            if bool(hover) != bool(a["h1"]) or (hover and hover["contents"] != a["h1"]["contents"]):
                model.fail("hover differs between first and last character", path, t)
            for one in (hover, a["h1"]):
                if one:
                    counts["hover"] += 1
                    r = one.get("range")
                    if not r or (uri, r["start"]["line"], r["start"]["character"],
                                 r["end"]["line"], r["end"]["character"]) != here:
                        model.fail("the hover is not on the identifier", path, t, str(r))

            def completed(of):
                """Every completion on the identifier offers its name"""
                counts[f"completion of a {of}"] += 1
                for what in sorted(key for key in a if key[0] == "c"):
                    result = a[what]
                    items = result if isinstance(result, list) else (result or {}).get("items", [])
                    counts["completion"] += 1
                    if name_of(t) not in {item["label"] for item in items}:
                        model.fail(f"completion of a {of} without the name written ({what})", path, t,
                                   f"{len(items)} candidates")
                        break

            keys = used.get((path, i)) or named.get((path, i))
            is_use = (path, i) in used
            if keys:
                counts["use" if is_use else "name of a definition"] += 1
                if is_use and len(chain_of[(path, i)]) > 1:
                    counts["part of a qualified name"] += 1
                if any(k[0] in MEMBERS for k in keys):
                    counts["member of a state machine"] += 1
                if chain_of[(path, i)][0] in {h for f, h in expanded if f == path}:
                    counts["use in a template"] += 1
                for key in keys:
                    counts[f"kind {key[0]}"] += 1
                names = {name_at[key] for key in keys if key in name_at}
                if not names:
                    counts["[oracle] use of a symbol without a written name"] += 1
                    continue
                want = {place(*name) for name in names}
                all_uses = {place(*use) for name in names for use in uses_of.get(name, ())}
                if d0 != want:
                    model.fail("definition", path, t, f"{show(d0)}, expected {show(want)}")
                if r0 != all_uses:
                    model.fail("references", path, t,
                               f"missing {show(all_uses - r0)}, extra {show(r0 - all_uses)}")
                if r1 != all_uses | want:
                    model.fail("references with the declaration", path, t,
                               f"missing {show((all_uses | want) - r1)}, extra {show(r1 - all_uses - want)}")
                if not hover:
                    model.fail("no hover on a symbol", path, t)
                for use in r0:
                    asked_back.setdefault(use, set()).update(want)
                if is_use:
                    completed("use")
            elif (path, i) in parameter_at:
                counts["kind template parameter"] += 1
                counts["use in a template"] += 1
                ok = len(d0) == 1 and not r0 - r1
                if ok:
                    u, line, col, eline, ecol = next(iter(d0))
                    target = pathlib.Path(path).as_uri() == u and files.index[path].get(
                        files.starts[path][line] + col) if line < len(files.starts[path]) else None
                    ok = (target is not None and name_of(tokens[target]) == name_of(t)
                          and target < i and here in r0)
                    ok = ok and in_parameters(tokens, target)
                if not ok or not hover:
                    model.fail("use of a template parameter", path, t, f"{show(d0)} {show(r0)}")
                completed("use of a template parameter")
            else:
                expected = member(path, i)
                if expected:
                    counts["port or channel of an instance"] += 1
                    want = {place(*m) for m in expected}
                    if not (d0 and d0 <= want):
                        model.fail("definition of a port or channel of an instance", path, t,
                                   f"{show(d0)}, expected {show(want)}")
                    if not hover:
                        model.fail("no hover on a port or channel of an instance", path, t)
                    # Its references: the uses of what it names, this one
                    # among them, each of which is asked for its definition
                    if here not in r0:
                        model.fail("a port or channel of an instance is not among its references",
                                   path, t, show(r0))
                    for definition in d0:
                        resolved_to.setdefault(definition, set()).add(here)
                    for use in r0:
                        asked_back.setdefault(use, set()).update(want)
                    completed("port or channel of an instance")
                elif d0 == {here} and in_parameters(tokens, i):
                    # The name of a template parameter: the reference has
                    # no symbol for it. Its uses are the uses of that name
                    # that the reference resolves to an argument
                    counts["name of a template parameter"] += 1
                    want = {place(f, j) for (f, j), name in parameter_at.items()
                            if name == name_of(t)}
                    if not r0 <= want or r1 != r0 | {here} or not hover:
                        model.fail("name of a template parameter", path, t, f"{show(r0)}")
                elif (i > 0 and tokens[i - 1].text == "module" and tokens[i - 1].kind == "kw"
                      and hover and d0):
                    # A later definition of a module: the reference has one
                    # symbol for the module, at its first definition, which
                    # is where the server goes. The uses are those of a
                    # module of that name. (The helper of the reference
                    # lists no module that has no member and no use.)
                    counts["later definition of a module"] += 1
                    modules = [name_at[key] for key in name_at
                               if key[0] == "Module" and key[1].split(".")[-1] == name_of(t)]
                    wanted = [{place(*use) for use in uses_of.get(name, ())} for name in modules]
                    firsts = {place(*name) for name in modules}
                    if (r0 not in (wanted or [set()]) or not d0 - {here} <= firsts
                            or not r0 <= r1):
                        model.fail("later definition of a module", path, t,
                                   f"{show(d0)} {show(r0)} {show(r1)} {wanted} {firsts}")
                else:
                    # The reference has no map for it. A definition that
                    # is no symbol (port instance, channel, command...)
                    # answers itself and lists the identifiers that name
                    # it; an identifier that names one (an operand of
                    # `match`) is among the references of its definition.
                    # Both directions are checked once every file is asked
                    counts["identifier that the reference resolves to nothing"] += 1
                    if (r0 or hover) and not d0:
                        model.fail("references or hover without a definition", path, t)
                    if not r0 <= r1 or (d0 and not d0 <= r1):
                        model.fail("references with the declaration", path, t, show(r1))
                    if d0 == {here}:
                        counts["definition that is no symbol"] += 1
                        listed[here] = r0
                    elif d0:
                        counts["use of a definition that is no symbol"] += 1
                        if here not in r0:
                            model.fail("a use is not among its references", path, t, show(r0))
                        for definition in d0:
                            resolved_to.setdefault(definition, set()).add(here)
                        completed("use of a definition that is no symbol")
                    for use in r0:
                        asked_back.setdefault(use, set()).update(d0)
        # Semantic tokens
        full = client.request("textDocument/semanticTokens/full", document)
        if legend is None:
            legend = model.legend
        if full is None:
            model.fail("no semantic tokens", path, tokens[0]) if tokens else None
        else:
            decoded = decode(full["data"], legend)
            for (f, i), keys in list(used.items()) + list(named.items()):
                kinds = {TOKEN_TYPE[key[0]] for key in keys if key[0] in TOKEN_TYPE}
                if f != path or len(kinds) != 1:
                    continue
                t = tokens[i]
                counts["semantic token"] += 1
                got = decoded.get((t.line, t.col))
                if got != (t.ecol - t.col, next(iter(kinds))):
                    model.fail("semantic token", path, t, f"{got}, expected {next(iter(kinds))}")
            if tokens:
                # Ranges: the whole file, every line, each line from its
                # first token to the middle of its last, and spans drawn
                # from the seed of the file (between lines, inside tokens,
                # empty). The answer is exactly the full tokens that have a
                # character in the range: none that only touches it.
                last = tokens[-1]
                generator = random.Random(zlib.crc32(os.path.basename(path).encode()))
                width = {}
                for (line, column), (length, _) in decoded.items():
                    width[line] = max(width.get(line, 0), column + length)
                spans = [((0, 0), (last.eline + 1, 0))]
                for line in range(last.eline + 1):
                    spans.append(((line, 0), (line + 1, 0)))
                for line in sorted(width):
                    columns = sorted(column for (l, column) in decoded if l == line)
                    spans.append(((line, columns[0]), (line, columns[-1])))
                    spans.append(((line, columns[-1]), (line, columns[-1])))
                    spans.append(((line, columns[0] + 1), (line, width[line] - 1)))
                for _ in range(12):
                    a, b = sorted((generator.randint(0, last.eline), generator.randint(0, last.eline)))
                    start = (a, generator.randint(0, width.get(a, 0) + 1))
                    end = (b, generator.randint(0, width.get(b, 0) + 1))
                    spans.append((min(start, end), max(start, end)))
                for start, end in spans:
                    start, end = min(start, end), max(start, end)
                    ranged = client.request("textDocument/semanticTokens/range", {
                        **document, "range": {
                            "start": {"line": start[0], "character": start[1]},
                            "end": {"line": end[0], "character": end[1]}}})
                    counts["semantic tokens of a range"] += 1
                    inside = [(line, column, length, kind)
                              for (line, column), (length, kind) in sorted(decoded.items())
                              if start < end and (line, column) < end
                              and (line, column + length) > start]
                    got = sorted((line, column, length, kind) for (line, column), (length, kind)
                                 in decode((ranged or {}).get("data", []), legend).items())
                    counts["semantic token in a range"] += len(inside)
                    if got != inside:
                        model.fail(f"the tokens of the range {start}..{end} are not the full "
                                   "tokens that have a character in it", path, tokens[0],
                                   f"{got[:3]}, expected {inside[:3]} ({len(got)}, {len(inside)})")
                        break
                if ranged is not None and ranged.get("data") is not None and spans:
                    whole = client.request("textDocument/semanticTokens/range", {
                        **document, "range": {"start": {"line": 0, "character": 0},
                                              "end": {"line": last.eline + 1, "character": 0}}})
                    if (whole or {}).get("data") != full["data"]:
                        model.fail("the tokens of the whole range are not the full tokens", path, tokens[0])
        # Document links
        links = client.request("textDocument/documentLink", document) or []
        want = {}
        for i, t in enumerate(tokens[:-1]):
            if t.text == "include" and t.kind == "kw" and tokens[i + 1].kind == "str":
                s = tokens[i + 1]
                target = os.path.normpath(os.path.join(os.path.dirname(path), s.text[1:-1]))
                want[(s.line, s.col)] = (s, pathlib.Path(target).as_uri())
        got = {}
        for link in links:
            if "target" not in link:
                link = client.request("documentLink/resolve", link)
            start = link["range"]["start"]
            got[(start["line"], start["character"])] = (link["range"]["end"], link.get("target"))
        for key, (s, target) in want.items():
            counts["document link"] += 1
            found = got.get(key) or got.get((key[0], key[1] + 1))
            if not found or found[1] != target or found[0]["line"] != s.eline:
                model.fail("document link", path, s, f"{found}, expected {target}")
        if set(got) - set(want) - {(l, c + 1) for l, c in want}:
            model.fail("a document link where no file is included", path, tokens[0], str(sorted(got)))
        # Formatting
        if path.endswith(".fpp") and tokens:
            edits = client.request("textDocument/formatting", {
                **document, "options": {"tabSize": 2, "insertSpaces": True}})
            if edits is None:
                model.fail("no formatting of a file that the reference parses", path, tokens[0])
            else:
                copy = model.workspace / ".formatted" / f"{len(model.formatted)}.fpp"
                copy.parent.mkdir(exist_ok=True)
                copy.write_bytes(apply_edits(text, edits).encode())
                model.formatted.append((path, str(copy)))
        # Code actions: none in a packet set of a model that is accepted
        for open_, close in packet_sets(tokens):
            t = tokens[open_]
            where = {"start": {"line": t.eline, "character": t.ecol}}
            where["end"] = where["start"]
            whole = {"start": {"line": 0, "character": 0},
                     "end": {"line": tokens[-1].eline + 1, "character": 0}}
            for asked in (where, whole, {"start": whole["start"], "end": where["end"]},
                          {"start": where["start"], "end": whole["end"]}):
                actions = client.request("textDocument/codeAction", {
                    **document, "range": asked, "context": {"diagnostics": []}})
                counts["packet set without an action"] += 1
                if actions:
                    model.fail("an action in a packet set that covers every channel", path, t)
        # Delta: after an edit, the delta applied to the full tokens
        if full is not None and full.get("resultId") and tokens:
            changed = "\n" + text
            client.change(uri, changed, 2)
            delta = client.request("textDocument/semanticTokens/full/delta",
                                   {**document, "previousResultId": full["resultId"]})
            fresh = client.request("textDocument/semanticTokens/full", document)
            counts["semantic tokens delta"] += 1
            if delta is not None and "edits" in delta:
                data = list(full["data"])
                for edit in sorted(delta["edits"], key=lambda e: e["start"], reverse=True):
                    data[edit["start"]:edit["start"] + edit["deleteCount"]] = edit.get("data", [])
            else:
                data = (delta or {}).get("data")
            if fresh is None or data != fresh["data"]:
                model.fail("the delta applied is not the full tokens", path, tokens[0])
            moved = decode(fresh["data"], legend) if fresh else {}
            if fresh and {(l + 1, c): v for (l, c), v in decode(full["data"], legend).items()} != moved:
                model.fail("the tokens after a line was added are not the tokens moved", path, tokens[0])
            client.change(uri, text, 3)
        client.notify("textDocument/didClose", document)
    # Symmetry: the references of a definition that is no symbol are exactly
    # the identifiers whose definition it is
    for definition, uses in sorted(listed.items()):
        counts["references of a definition that is no symbol"] += len(uses)
        want = resolved_to.get(definition, set())
        if uses != want:
            uri, line, col = definition[:3]
            model.failures.append(
                f"{model.name}: {os.path.basename(uri)}:{line + 1}:{col + 1}: references "
                f"missing {show(want - uses)}, extra {show(uses - want)}")
            counts["FAIL references of a definition that is no symbol"] += 1
    # Symmetry: each use that references listed answers that definition
    for (uri, line, col, _, _), want in sorted(asked_back.items()):
        got = locations(client.request("textDocument/definition", {
            "textDocument": {"uri": uri}, "position": {"line": line, "character": col}}))
        counts["reference asked back"] += 1
        if not want & got:
            model.failures.append(f"{model.name}: {os.path.basename(uri)}:{line + 1}:{col + 1}: "
                                  f"a reference whose definition is {show(got)}, not {show(want)}")
            counts["FAIL reference asked back"] += 1
    # The variants without the omitted channels: asked once the reference
    # has said which of them leave a channel uncovered (`actions`)
    for variant, (path, offset) in model.variants.items():
        text = pathlib.Path(variant).read_text()
        uri = pathlib.Path(path).as_uri()
        client.open(uri, text, 10)
        def position(offset):
            before = text[:offset]
            return {"line": before.count("\n"), "character": utf16(before[before.rfind("\n") + 1:])}

        def actions_in(start, end):
            return client.request("textDocument/codeAction", {
                "textDocument": {"uri": uri}, "range": {"start": position(start), "end": position(end)},
                "context": {"diagnostics": []}}) or []

        # The ranges: an action wherever the range shares a position with
        # the packet set (from `telemetry` to its `}`, ends included), none
        # where it shares one with no packet set
        lexed = tokenize(text)
        def end_of(close):
            # The set goes on through its `omit { ... }`
            if close + 1 < len(lexed) and lexed[close + 1].text == "omit":
                return lexed[block_after(lexed, close + 1, len(lexed) - 1)[1]].end
            return lexed[close].end

        sets = [(lexed[open_ - 3].start, end_of(close), lexed[open_].end)
                for open_, close in packet_sets(lexed)]
        first, last = next((a, b) for a, b, opened in sets if opened == offset)
        generator = random.Random(zlib.crc32(text.encode()))
        spans = [(first, first), (last, last), (first - 1, first - 1), (last + 1, last + 1),
                 (0, first), (0, first - 1), (last, len(text)), (last + 1, len(text)),
                 (0, len(text)), (first + 1, last - 1)]
        spans += [tuple(sorted((generator.randint(0, len(text)), generator.randint(0, len(text)))))
                  for _ in range(12)]
        for start, end in spans:
            if not 0 <= start <= end <= len(text):
                continue
            touched = [(a, b) for a, b, _ in sets if a <= end and start <= b]
            if touched and touched[0] != (first, last):
                counts["[oracle] range of an action on another packet set"] += 1
                continue
            found = actions_in(start, end)
            counts["action of a range" if touched else "no action of a range"] += 1
            if len(found) != len(touched[:1]):
                model.failures.append(
                    f"{model.name}: {os.path.basename(variant)}: {len(found)} actions for the range "
                    f"{start}..{end}; the packet set is at {first}..{last}")
                counts["FAIL action of a range"] += 1
        actions = actions_in(offset, offset)
        edits = [e for action in actions
                 for e in ((action.get("edit") or {}).get("changes") or {}).get(uri, [])]
        if len(actions) != 1 or not edits:
            model.failures.append(f"{model.name}: {os.path.basename(variant)}: {len(actions)} actions "
                                  "in a packet set that leaves a channel uncovered")
            counts["FAIL action"] += 1
        else:
            edited = variant + ".edited.fpp"
            pathlib.Path(edited).write_text(apply_edits(text, edits))
            model.actions.append((variant, edited))
        client.notify("textDocument/didClose", {"textDocument": {"uri": uri}})
    if client.stop() != 0:
        model.failures.append(f"{model.name}: the server did not exit cleanly")
        counts["FAIL exit"] += 1


def legend_of_server():
    client = Client()
    result = client.request("initialize", {"processId": None, "rootUri": None, "capabilities": {}})
    client.stop()
    return result["capabilities"]["semanticTokensProvider"]["legend"]["tokenTypes"]


def corpus(only):
    """The models of the reference and of the supplemental tests, each
    copied alone into a workspace"""
    sources = sorted((ROOT / "reference/fpp/compiler/tools").rglob("*.fpp"))
    sources += sorted((ROOT / "tests/supplemental").rglob("*.fpp"))
    models = []
    skipped = collections.Counter()
    for number, source in enumerate(sources):
        name = str(source.relative_to(ROOT))
        if only and only not in name:
            continue
        if ("/expected/" in name or source.is_symlink() or not source.is_file()
                or source.stat().st_size > BYTES):
            skipped["not a model, or over the size"] += 1
            continue
        try:
            text = source.read_bytes().decode("utf-8")
        except UnicodeDecodeError:
            skipped["not UTF-8"] += 1
            continue
        included = [p for p in source.parent.iterdir()
                    if p.is_file() and not p.is_symlink() and p.suffix != ".fpp"
                    and p.stat().st_size <= 10 * BYTES]
        texts = [text]
        for path in included:
            try:
                texts.append(path.read_bytes().decode("utf-8"))
            except UnicodeDecodeError:
                pass
        if not all(editor_lines(t) for t in texts):
            skipped["lines that an editor counts otherwise"] += 1
            continue
        workspace = SCRATCH / "models" / str(number)
        workspace.mkdir(parents=True)
        for path in included:
            shutil.copy(path, workspace / path.name)
        for directory in source.parent.iterdir():
            # What a model includes from below its directory
            if (directory.is_dir() and not directory.is_symlink()
                    and directory.name != "expected"):
                shutil.copytree(directory, workspace / directory.name,
                                symlinks=True,
                                ignore=lambda _, names: [n for n in names if n.endswith(".fpp")])
        shutil.copy(source, workspace / source.name)
        (workspace / ".fpp-lsp").write_text("scanWorkspace: true\n")
        models.append(Model(name, workspace.resolve(), [str(workspace.resolve() / source.name)]))
    return models, skipped


def fprime(directory):
    workspace = SCRATCH / "fprime"
    for part in MODEL_DIRS:
        shutil.copytree(pathlib.Path(directory) / part, workspace / part,
                        ignore=lambda at, names: [n for n in names if n == "test"
                                                  and pathlib.Path(at).name == "cmake"])
    (workspace / ".fpp-lsp").write_text("scanWorkspace: true\n")
    workspace = workspace.resolve()
    return Model("fprime", workspace, sorted(str(p) for p in workspace.rglob("*.fpp")))


PLANTED = ROOT / "fpp_lsp_server/tests/models/planted"


def planted_kinds():
    """The errors to plant: name -> text of the file"""
    valid = (PLANTED / "valid.fpp").read_text()
    kinds = {}
    for line in (PLANTED / "kinds.tsv").read_text().splitlines():
        name, text, replacement = line.split("\t")
        assert valid.count(text) == 1, line
        kinds[name] = valid.replace(text, replacement.replace("\\n", "\n"))
    return kinds


def plant(model, text):
    """Add the file with an error to the workspace of a model"""
    has_fw = False
    for path in model.workspace.rglob("*.fpp*"):
        try:
            has_fw = has_fw or "module Fw" in path.read_text()
        except (OSError, UnicodeDecodeError):
            pass
    if not has_fw:
        shutil.copy(PLANTED / "fw.fpp", model.workspace / "zz-planted-fw.fpp")
    (model.workspace / "zz-planted.fpp").write_text(text)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    parser.add_argument("--fprime")
    parser.add_argument("--only")
    parser.add_argument("--no-corpus", action="store_true")
    parser.add_argument("--planted")
    arguments = parser.parse_args()
    scala_oracle.build([])
    if SCRATCH.exists():
        remove_tree(SCRATCH)
    SCRATCH.mkdir(parents=True)
    models, skipped = ([], collections.Counter()) if arguments.no_corpus else corpus(arguments.only)
    if arguments.fprime:
        models.append(fprime(arguments.fprime))
    legend = legend_of_server()
    answers = oracle([["USES", *model.files] for model in models], arguments.jobs)
    accepted = []
    for model, (status, rows, line) in zip(models, answers):
        model.legend = legend
        if status == "OK":
            accepted.append((model, rows))
        else:
            skipped[f"the reference: {status}"] += 1
    # The variants of the packet sets that leave a channel uncovered
    candidates = []
    for model, _ in accepted:
        for path in model.files if model.name != "fprime" else sorted(
                str(p) for p in model.workspace.rglob("*.fpp*")):
            text = pathlib.Path(path).read_text()
            if "packets" not in text:
                continue
            for changed, offset in variants(text, tokenize(text)):
                candidates.append((model, path, changed, offset))
    UNCOVERED = "neither used nor marked as omitted"

    def with_variant(model, path, changed, run):
        """What `run` returns with the file of a model replaced by a variant"""
        original = pathlib.Path(path).read_bytes()
        pathlib.Path(path).write_text(changed)
        try:
            return run()
        finally:
            pathlib.Path(path).write_bytes(original)

    # One at a time: a variant replaces a file of its model for the reference
    for number, (model, path, changed, offset) in enumerate(candidates):
        status, _, line = with_variant(
            model, path, changed, lambda: oracle([["USES", *model.files]], 1)[0])
        if status == "REJECTED" and UNCOVERED in line:
            variant = SCRATCH / "variants" / f"{number}.fpp"
            variant.parent.mkdir(exist_ok=True)
            variant.write_text(changed)
            model.variants[str(variant)] = (path, offset)

    planted = collections.Counter()
    if arguments.planted:
        kinds = planted_kinds()
        names = sorted(kinds) if arguments.planted == "each" else [arguments.planted]
        for number, (model, _) in enumerate(accepted):
            name = names[number % len(names)]
            plant(model, kinds[name])
            planted[name] += 1

    def run(pair):
        model, rows = pair
        try:
            sweep(model, rows)
        except Exception as error:  # the server ended, or gave no answer
            model.failures.append(f"{model.name}: {type(error).__name__}: {error}")
            model.counts["FAIL sweep"] += 1
        return model

    counts, failures = collections.Counter(), []
    with concurrent.futures.ThreadPoolExecutor(arguments.jobs) as pool:
        for model in pool.map(run, accepted):
            counts.update(model.counts)
            failures += model.failures
    counts["model"] = len(accepted)
    # The trees of the formatted files, and the edited variants
    formatted, names, ended = [], [], []
    for model, _ in accepted:
        if any(deep in model.name for deep in REFERENCE_ENDS):
            # Not asked: the runtime takes its 10 minutes on each to end
            counts["[oracle] formatted file on which the reference ends"] += len(model.formatted)
            ended.append(model.name)
            continue
        formatted += model.formatted
        names += [model.name] * len(model.formatted)
    trees = oracle([["AST", path] for pair in formatted for path in pair], arguments.jobs)
    for n, (path, copy) in enumerate(formatted):
        (status, tree, _), (status_copy, tree_copy, line) = trees[2 * n], trees[2 * n + 1]
        if status == "OK" and status_copy == "ENDED":
            # The runtime of the reference ended on the copy (its memory or
            # its 10 minutes): no tree to compare with
            failures.append(f"{names[n]}: the reference ended on the formatted copy "
                            f"of {os.path.relpath(path, SCRATCH)}")
            counts["FAIL formatted file"] += 1
            continue
        if status != "OK":
            continue
        counts["formatted file"] += 1
        if status_copy != "OK" or tree != tree_copy:
            failures.append(f"{os.path.relpath(path, SCRATCH)}: the tree of the formatted file "
                            f"({copy}) is not the tree of the file: {line[:200]}")
            counts["FAIL formatted file"] += 1
    for model, _ in accepted:
        for variant, edited in model.actions:
            path = model.variants[variant][0]
            status, _, line = with_variant(
                model, path, pathlib.Path(edited).read_text(),
                lambda: oracle([["USES", *model.files]], 1)[0])
            counts["action applied"] += 1
            if UNCOVERED in line:
                failures.append(f"{model.name}: with the action applied ({edited}): {line[:300]}")
                counts["FAIL action applied"] += 1
    for name in ended:
        print(f"not asked, the reference ends on the formatted copy: {name}")
    for name, count in sorted(planted.items()):
        print(f"{count:8d} models with an error planted in another file: {name}")
    for what, count in sorted(skipped.items()):
        print(f"{count:8d} not compared: {what}")
    for what, count in sorted(counts.items()):
        print(f"{count:8d} {what}")
    missing = [what for what in REQUIRED if not counts[what]] if not arguments.only else []
    if arguments.no_corpus:
        missing = [what for what in ("use", "hover", "completion", "semantic token",
                                     "formatted file", "action applied") if not counts[what]]
    (SCRATCH / "failures.txt").write_text("".join(f"{failure}\n" for failure in failures))
    for failure in failures[:60]:
        print(failure)
    if failures or missing:
        print(f"{len(failures)} failures; never compared: {missing}")
        return 1
    print("the server answers as the reference resolves, on every model")
    return 0


if __name__ == "__main__":
    sys.exit(main())
