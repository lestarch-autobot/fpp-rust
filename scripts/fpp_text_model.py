"""What a component or a state machine declares, read from the FPP text.

An oracle for the diagram smoke test that shares no code with the tools: it
knows only the words that introduce a port, an interface import and a
transition, and the braces around a definition.
"""

import re
from pathlib import Path

# A comment or an annotation to the end of the line, a string, a line
# continuation
NOISE = re.compile(r'#[^\n]*|@<?[^\n]*|"""(?:.|\n)*?"""|"[^"\n]*"|\\\n')
TOKEN = re.compile(r"\$?\w+|[{}()\[\]]|\n|[^\s\w]")


def tokens(file, seen=()):
    """The tokens of `file`, with the files it includes in their place."""
    text = Path(file).read_text()
    result, at = [], 0
    for include in re.finditer(r'^[ \t]*include[ \t]+"([^"]+)"', text, re.MULTILINE):
        result += TOKEN.findall(NOISE.sub(" ", text[at:include.start()]))
        included = (Path(file).parent / include.group(1)).resolve()
        if included not in seen:
            result += tokens(included, (*seen, included))
        at = include.end()
    return result + TOKEN.findall(NOISE.sub(" ", text[at:]))


def definitions(file_tokens, keyword):
    """The definitions that `keyword` (a list of words) introduces in a token
    list: {qualified name: the tokens between its braces}."""
    found, scope, opened = {}, [], []
    index, width = 0, len(keyword)
    while index < len(file_tokens):
        token = file_tokens[index]
        named, is_definition = None, False
        if file_tokens[index:index + width] == keyword:
            named, index, is_definition = file_tokens[index + width], index + width, True
        elif token in ("module", "component"):
            # A scope that qualifies the names of the definitions inside it
            named, index = file_tokens[index + 1], index + 1
        if named is not None and file_tokens[index + 1:index + 2] == ["{"]:
            scope.append(named)
            opened.append((len(scope), index + 2, is_definition))
            index += 1
        elif token == "{":
            opened.append(None)
        elif token == "}" and opened:
            start = opened.pop()
            if start is not None:
                depth, body, is_definition = start
                if is_definition:
                    found[".".join(scope[:depth])] = file_tokens[body:index]
                del scope[depth - 1:]
        index += 1
    return found


def ports(body):
    """The names of the ports a component or interface body declares
    (internal ports too), and the interfaces it imports."""
    names, imports = set(), []
    index = 0
    while index < len(body):
        if body[index] == "port":
            names.add(body[index + 1].lstrip("$"))
        elif body[index] == "import":
            name = [body[index + 1]]
            while body[index + 2:index + 3] == ["."]:
                name.append(body[index + 3])
                index += 2
            imports.append(".".join(name))
        index += 1
    return names, imports


def transitions(body):
    """The transitions of a state machine body: (source, target) of each
    `enter`, where the source is the innermost state or choice (for the
    initial transition of a state, that state), or "initial" for the initial
    transition of the machine; and the states and choices."""
    edges, nodes, scope, opened, head = [], [], [], [], None
    for index, token in enumerate(body):
        if token in ("state", "choice") and body[index + 2:index + 3] == ["{"]:
            scope.append(body[index + 1])
            nodes.append(body[index + 1])
        elif token == "state":
            # A state without a body
            nodes.append(body[index + 1])
        elif token == "{":
            # The braces of a state or choice, or those of an action list
            opened.append(body[index - 2] in ("state", "choice"))
        elif token == "}":
            if opened.pop():
                scope.pop()
        elif token in ("initial", "on", "if", "else"):
            head = token
        elif token == "enter" and head is not None:
            edges.append((scope[-1] if scope else "initial", body[index + 1]))
    return sorted(edges), sorted(nodes)
