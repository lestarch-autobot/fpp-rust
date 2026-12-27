#!/usr/bin/env python3
"""Fails when a workflow, action or script pipes into a command that ends early.

usage: scripts/check-pipes.py [FILE ...]

The steps run under `bash -eo pipefail`. A reader that ends before its
input does leaves the command before the pipe writing to a closed pipe: it
ends on SIGPIPE with status 141, and the step fails although the text was
found (`unzip -l ... | grep -q ...`: 75 of 200 runs on macOS). The text is
captured first and searched afterwards, or read by a command that reads to
the end (`sed -n 1p`).

What is read: the workflows, the actions, and every shell script of the
repository that sets `pipefail` (without it a reader that ends early
changes no status). Not read: shell text inside Python scripts, and the
reference checkout.

A reader is the command after `|`, `|&` or `>(`, behind `command`, `exec`,
`env`, `builtin`, `time`, `nice`, assignments and a path, and every command
of a group `( ... )` or `{ ...; }` there. It ends early when it is

- `head`;
- of the `grep` family (`grep`, `egrep`, `fgrep`, `zgrep`, `zegrep`,
  `zfgrep`, `bzgrep`, `xzgrep`, `rg`, `ag`, `ack`) with an option that
  stops at a match, anywhere among its arguments: `-q`, `-m`, `-l`, `-L`
  alone or in a group of letters, `--quiet`, `--silent`, `--max-count`,
  `--files-with-matches`, `--files-without-match`;
- `sed` with a script that quits (`q` or `Q` as a command);
- `awk`, `gawk`, `mawk`, `nawk` with a program that says `exit`;
- `read`, `true`, `false`, `:` (one line or nothing is read; `while read`
  reads to the end and is no reader of this kind).

Not found: a program given to an interpreter that stops reading (`python3
-c`, `perl -e`), `xargs` that ends on a failed command, and a reader
named through a variable or a function.

There is no `--self-test`: every call first runs the assertions of
`self_test` (each form above, and forms that are no early end) and then
reads the files, so a run that reports the files clean has also passed
its own test.
"""

import glob
import os
import re
import subprocess
import sys

GREPS = {"grep", "egrep", "fgrep", "zgrep", "zegrep", "zfgrep", "bzgrep", "xzgrep", "rg", "ag", "ack"}
LONG = ("--quiet", "--silent", "--max-count", "--files-with-matches", "--files-without-match")
AWKS = {"awk", "gawk", "mawk", "nawk"}
BEFORE = {"command", "exec", "env", "builtin", "time", "nice", "nohup", "sudo"}
NOTHING = {"read", "true", "false", ":"}
#: A pipe (not `||`) or the start of a process substitution that is written to
PIPE = re.compile(r"(?<!\|)\|&?(?!\|)|>\(")
QUIT = re.compile(r"(?:^|[\s;{}/$\d!])[qQ]\s*\d*\s*(?:$|[;}\n])")
ASSIGNMENT = re.compile(r"^\w+=")


def words(text):
    """The words of the command at the start of `text` and what is left
    after it: to the next `|`, `;`, `&`, `)`, `}` or end of line outside
    quotes. A quoted word may go over lines."""
    out, word, at, quote, any_word = [], "", 0, None, False
    while at < len(text):
        c = text[at]
        if quote:
            if c == quote:
                quote = None
            elif c == "\\" and quote == '"' and at + 1 < len(text):
                at += 1
                word += text[at]
            else:
                word += c
        elif c in "'\"":
            quote, any_word = c, True
        elif c == "\\" and at + 1 < len(text):
            at += 1
            if text[at] != "\n":
                word += text[at]
        elif c in " \t":
            if word or any_word:
                out.append(word)
            word, any_word = "", False
        elif c in "|;&)}\n":
            break
        else:
            word += c
        at += 1
    if word or any_word:
        out.append(word)
    return out, text[at:]


def ends_early(command):
    """What of the words of a command says that it ends before its input,
    or None"""
    while command and (command[0] in BEFORE or ASSIGNMENT.match(command[0]) or command[0].startswith("-")):
        command = command[1:]
    if not command:
        return None
    name, arguments = os.path.basename(command[0]), command[1:]
    if name == "head" or name in NOTHING:
        return name
    if name in GREPS:
        for argument in arguments:
            if argument == "--":
                break
            if argument.startswith(LONG):
                return f"{name} {argument.split('=')[0]}"
            if re.match(r"^-[A-Za-z0-9]*[qmlL]", argument) and not argument.startswith("--"):
                return f"{name} {argument}"
    if name == "sed":
        scripts = [a for a in arguments if not a.startswith("-")]
        if any(QUIT.search(script) for script in scripts):
            return "sed q"
    if name in AWKS and any(re.search(r"\bexit\b", a) for a in arguments):
        return f"{name} exit"
    return None


def group(text):
    """The commands of a group `( ... )` or `{ ... }` at the start of
    `text`, as texts"""
    close = ")" if text[0] == "(" else "}"
    depth, at = 0, 0
    for at, c in enumerate(text):
        depth += c in "({"
        depth -= c in ")}"
        if depth == 0 and c == close:
            break
    return re.split(r"[;\n|]|&&", text[1:at])


def early_ends(text):
    lines = [re.sub(r"(^|\s)#.*$", "", line) for line in text.splitlines()]
    text = "\n".join(lines)
    found = []
    for pipe in PIPE.finditer(text):
        rest = re.sub(r"^(?:\s|\\\n)+", "", text[pipe.end():])
        if pipe.group() == ">(":
            rest = "(" + rest
        commands = group(rest) if rest[:1] in ("(", "{") else [rest]
        for command in commands:
            how = ends_early(words(command.lstrip())[0])
            if how:
                found.append((text.count("\n", 0, pipe.start()) + 1, how))
    return found


#: Each form with what is found in it (seventeenth review, finding 7)
FORMS = [
    ("a | grep -q b", "grep -q"),
    ("a |\n  grep -Eq b", "grep -Eq"),
    ("a | \\\n  head -n 1", "head"),
    ("a | grep -c -m1 b", "grep -m1"),
    ("a | grep --quiet b", "grep --quiet"),
    ("a | grep --silent b", "grep --silent"),
    ("a | grep --max-count=1 b", "grep --max-count"),
    ("a | grep --max-count 1 b", "grep --max-count"),
    ("a | grep -m 1 b", "grep -m"),
    ("a | grep -l b", "grep -l"),
    ("a | egrep -q b", "egrep -q"),
    ("a | fgrep -m1 b", "fgrep -m1"),
    ("a | zgrep -q b", "zgrep -q"),
    ("a | rg -q b", "rg -q"),
    ("a | grep -F -e b -q", "grep -q"),
    ("a | grep b -q", "grep -q"),
    ("a | /usr/bin/grep -q b", "grep -q"),
    ("a | command grep -q b", "grep -q"),
    ("a | LC_ALL=C grep -q b", "grep -q"),
    ("a | env LC_ALL=C grep -q b", "grep -q"),
    ("a |& grep -q b", "grep -q"),
    ("a|grep -q b", "grep -q"),
    ("a | (grep -q b)", "grep -q"),
    ("a | ( cd x && grep -q b )", "grep -q"),
    ("a | cut -c1-5 | { head -1; }", "head"),
    ("a | tee >(grep -q b)", "grep -q"),
    ("if a | grep -q b; then echo; fi", "grep -q"),
    ("x=$(a | head -1)", "head"),
    ("a | tail -n +1 | head -1", "head"),
    ("a | sed q", "sed q"),
    ("a | sed -n 1q", "sed q"),
    ("a | sed -n '/b/{p;q}'", "sed q"),
    ("a | sed -e 's/a/b/' -e 3q", "sed q"),
    ("a | awk 'NR==1{print; exit}'", "awk exit"),
    ("a | awk '\n  /b/ { print\n  exit }'", "awk exit"),
    ("a | gawk '{exit}'", "gawk exit"),
    ("a | read x", "read"),
    ("yes | true", "true"),
    ("a | : ", ":"),
    # Readers to the end, and what is no pipe
    ("# a | grep -q b", None),
    ('grep -q b <<< "$a"', None),
    ("a | grep b | sed -n 1p", None),
    ("a | grep -c b", None),
    ("a | grep -E 'q|m' -A1", None),
    ("a | grep -- -q", None),
    ("a | grep -e quiet --color=never", None),
    ("a || grep -q b f", None),
    ("a | sed 's/q/x/; s/a/q/'", None),
    ("a | sed -n '$p'", None),
    ("a | awk '{print $1}'", None),
    ("a | while read x; do b; done", None),
    ("a | tail -n 1", None),
    ("a | sort | uniq -c", None),
    ("a | tee b >/dev/null", None),
    ("grep -q b f && a | cat", None),
]


def files():
    listed = subprocess.run(["git", "ls-files", "*.sh"], capture_output=True, text=True, check=True)
    scripts = []
    for path in listed.stdout.split():
        with open(path, errors="replace") as script:
            if "pipefail" in script.read():
                scripts.append(path)
    assert len(scripts) >= 5, scripts
    return sorted(glob.glob(".github/workflows/*.yml") + glob.glob(".github/actions/*/action.yml")) + scripts


def main():
    for form, expected in FORMS:
        found = early_ends(form + "\n")
        assert [how for _, how in found] == ([expected] if expected else []), (form, found)
    assert early_ends("b\na |\n  grep -q b\n") == [(2, "grep -q")]
    found = 0
    paths = sys.argv[1:] or files()
    for path in paths:
        with open(path, errors="replace") as text:
            for line, command in early_ends(text.read()):
                print(f"{path}:{line}: a pipe into `{command}`, which ends before its input")
                found += 1
    if found:
        sys.exit(1)
    print(f"{len(paths)} workflows, actions and scripts: no pipe into a command that ends early")


if __name__ == "__main__":
    main()
