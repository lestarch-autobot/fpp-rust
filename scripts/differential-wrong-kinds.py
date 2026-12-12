#!/usr/bin/env python3
"""Differential test of uses that resolve to a symbol of the wrong kind,
and of token mutants of the reference models.

usage: scripts/differential-wrong-kinds.py [--jobs N] [--mutants N] [--seed S]
                                           [--tools a,b] [--keep DIR] [--list]

Part 1, wrong kinds. Every place of the language that names a definition
(the template of an expansion, a template argument, a type, a constant, a
port, a component, an instance, a topology, an interface, a state machine,
a location specifier, the parts of a connection) is written with the name
of a definition of every kind (module, template, constant, type, enum
constant, port, component, instance, topology, interface, state machine,
template parameters, and a name that is not defined), and that definition
is placed before the use, after it, and in a module (a qualified name).
The reference keeps several kinds in one name group (a module is found
where a template, a type, a constant or a component is looked up), so a
name that resolves is not yet a name of the right kind, and some of its
lookups throw instead of reporting.

Part 1b, state machines. Every use inside a state machine (transition
targets, signals, guards, actions) with the name of a member of every kind.

Why this script exists: the seventh review found `expand T { ... }` with
`T` a module accepted by fpp-rust. The generators shipped until then
(`differential-errors.sh`, `differential-pass-boundaries.py`) write each
error from a fixed model in which a use names a definition of the right
kind or no definition; none wrote a use with a definition of another kind
of the same name group, and none mutated the reference models, which is
how the reviewer found it.

Part 2, mutants (--mutants N, default 0). N seeded token mutations of the
`.fpp` files of the reference test suites of fpp-check (a token deleted,
replaced, doubled, two exchanged, a line deleted, repeated or moved).

Each model is run through the tools (default fpp-check, fpp-locate-defs,
fpp-locate-uses, fpp-depend) of the reference and of fpp-rust; standard
output, the exit status and standard error without the frames of a JVM
stack trace (lines that start with a tab and `at `) must be equal.

Environment: FPP_REFERENCE_BIN (default target/reference/bin; the native
image in target/reference/native is ten times faster) and FPP_RUST_BIN
(default target/release). The exit status is 1 if a command differs, or if
the reference throws at a site of the analysis that
docs/scala-crash-sites.tsv does not list as reached (the frames need the
native image or the jar; both print them).
"""

import argparse
import concurrent.futures
import os
import pathlib
import random
import re
import shutil
import subprocess
import sys
import tempfile

from scratch import remove_tree

ROOT = pathlib.Path(__file__).resolve().parent.parent
REFERENCE_BIN = pathlib.Path(os.environ.get("FPP_REFERENCE_BIN", ROOT / "target/reference/bin")).resolve()
RUST_BIN = pathlib.Path(os.environ.get("FPP_RUST_BIN", ROOT / "target/release")).resolve()
MUTANT_SOURCES = ROOT / "reference/fpp/compiler/tools/fpp-check/test"
TOOLS = "fpp-check,fpp-locate-defs,fpp-locate-uses,fpp-depend"

# Definitions that every model has, so that a use of the right kind is valid
PRELUDE = """\
port okPort
interface OkIface { sync input port okIn: okPort }
passive component OkComp { import OkIface
  output port okOut: okPort }
instance okInst: OkComp base id 0x9000
state machine OkSm
"""

# kind -> (definition of the name X, the name to use). `{X}` is the name.
KINDS = {
    "module": "module {X} {{ constant inner = 1 }}",
    "empty_module": "module {X} {{}}",
    "template": "module template {X}() {{ constant inner = 1 }}",
    "template_param": "module template {X}(constant q: U32) {{ constant inner = q }}",
    "constant": "constant {X} = 1",
    "abs_type": "type {X}",
    "alias_type": "type {X} = U32",
    "array": "array {X} = [2] U32",
    "struct": "struct {X} {{ m: U32 }}",
    "enum": "enum {X} {{ A, B }}",
    "port": "port {X}",
    "component": "passive component {X} {{ sync input port xIn: okPort }}",
    "instance": "instance {X}: OkComp base id 0x100",
    "topology": "topology {X} {{ instance okInst }}",
    "interface": "interface {X} {{ sync input port xIn: okPort }}",
    "state_machine": "state machine {X}",
    "undefined": "",
}

# Places that name a definition. `{N}` is the name in use.
USES = {
    "expand": "expand {N}",
    "expand_parens": "expand {N}()",
    "expand_members": "expand {N} {{ constant u1 = 0 }}",
    "expand_members_use": "expand {N} {{ constant u1 = 0 }}\nconstant u2 = u1",
    "expand_arg": "expand {N}(constant 1)",
    "expand_in_module": "module UM {{ expand {N} {{ constant u1 = 0 }} }}\nconstant u2 = UM.u1",
    "expand_in_template": "module template UT() {{ expand {N} }}\nexpand UT()",
    "expand_twice": "expand {N} {{ constant u1 = 0 }}\nmodule UM {{ expand {N} {{ constant u1 = 0 }} }}",
    "arg_constant": "module template UT(constant q: U32) {{ constant u1 = q }}\nexpand UT(constant {N})",
    "arg_type": "module template UT(type Q) {{ type U1 = Q }}\nexpand UT(type {N})",
    "arg_instance": "module template UT(instance q: OkIface) {{ topology U1 {{ instance q }} }}\nexpand UT(instance {N})",
    "arg_iface_kind": "module template UT(instance q: {N}) {{ topology U1 {{ instance q }} }}\nexpand UT(instance okInst)",
    "arg_const_kind": "module template UT(constant q: {N}) {{ constant u1 = q }}\nexpand UT(constant 1)",
    "constant": "constant u1 = {N}",
    "constant_member": "constant u1 = {N}.inner",
    "constant_dot_a": "constant u1 = {N}.A",
    "sizeof": "constant u1 = sizeof({N})",
    "array_size": "array U1 = [{N}] U32",
    "array_elt": "array U1 = [2] {N}",
    "alias": "type U1 = {N}",
    "struct_member": "struct U1 {{ m: {N} }}",
    "enum_rep": "enum U1: {N} {{ A }}",
    "enum_default": "enum U1 {{ A }} default {N}",
    "port_param": "port U1(a: {N})",
    "port_return": "port U1 -> {N}",
    "port_instance": "passive component U1 {{ sync input port p: {N} }}",
    "comp_import": "passive component U1 {{ import {N} }}",
    "comp_sm": "active component U1 {{ state machine instance s: {N} }}",
    "comp_tlm": "passive component U1 {{ telemetry t: {N} }}",
    "comp_port_size": "passive component U1 {{ sync input port p: [{N}] okPort }}",
    "iface_import": "interface U1 {{ import {N} }}",
    "instance": "instance u1: {N} base id 0x200",
    "instance_base": "instance u1: OkComp base id {N}",
    "top_instance": "topology U1 {{ instance {N} }}",
    "top_import": "topology U1 {{ import {N} }}",
    "top_conn_from": "topology U1 {{ instance okInst\n connections C {{ {N}.okOut -> okInst.okIn }} }}",
    "top_conn_to": "topology U1 {{ instance okInst\n connections C {{ okInst.okOut -> {N}.okIn }} }}",
    "top_conn_index": "topology U1 {{ instance okInst\n connections C {{ okInst.okOut[{N}] -> okInst.okIn }} }}",
    "top_port": "topology U1 {{ instance okInst\n port p = {N}.okIn }}",
    "top_pattern": "topology U1 {{ instance okInst\n health connections instance {N} }}",
    "top_pattern_target": "topology U1 {{ instance okInst\n health connections instance okInst {{ {N} }} }}",
    "top_tlm": 'topology U1 {{ instance okInst\n telemetry packets P {{ packet A id 0 group 0 {{ {N}.t }} }} }}',
    "locate_constant": 'locate constant {N} at "x.fpp"\nconstant u1 = {N}',
    "locate_type": 'locate type {N} at "x.fpp"\ntype U1 = {N}',
    "locate_port": 'locate port {N} at "x.fpp"',
    "locate_component": 'locate component {N} at "x.fpp"',
    "locate_instance": 'locate instance {N} at "x.fpp"',
    "locate_topology": 'locate topology {N} at "x.fpp"',
    "locate_interface": 'locate interface {N} at "x.fpp"',
    "locate_sm": 'locate state machine {N} at "x.fpp"',
}

# Uses of a parameter of the enclosing template, of each kind of parameter
PARAM_USES = {
    "param_constant": "constant q: U32",
    "param_type": "type q",
    "param_instance": "instance q: OkIface",
}
PARAM_ARGS = {
    "param_constant": "constant 1",
    "param_type": "type U32",
    "param_instance": "instance okInst",
}


def wrong_kind_models():
    """Yield (name, text) of every model of part 1"""
    for kind, definition in KINDS.items():
        for use, text in USES.items():
            for place in ("before", "after", "module", "enum_constant"):
                if place == "enum_constant":
                    # The name of an enum constant, once per use
                    if kind != "enum":
                        continue
                    parts = [definition.format(X="X"), text.format(N="X.A")]
                elif place == "module":
                    inner = definition.format(X="X")
                    parts = [f"module XM {{ {inner} }}", text.format(N="XM.X")]
                else:
                    parts = [definition.format(X="X"), text.format(N="X")]
                    if place == "after":
                        parts.reverse()
                    elif kind == "undefined":
                        continue
                yield f"{use}-{kind}-{place}", PRELUDE + "\n".join(p for p in parts if p) + "\n"
    for param, formal in PARAM_USES.items():
        for use, text in USES.items():
            body = text.format(N="q").replace("\n", "\n  ")
            yield (
                f"{use}-{param}",
                f"{PRELUDE}module template XT({formal}) {{\n  {body}\n}}\n"
                f"expand XT({PARAM_ARGS[param]})\n",
            )


# Part 1b: inside a state machine, every use written with the name of a
# member of every kind (states and choices share a name group; actions,
# guards and signals have one each)
SM_MEMBERS = {
    "action": "action X",
    "guard": "guard X",
    "signal": "signal X",
    "state": "state X",
    "choice": "choice X { if g enter S else enter S }",
    "substate": "state P { initial enter X\n state X }",
    "undefined": "",
}
SM_USES = {
    "initial": "initial enter {N}",
    "initial_do": "initial do {{ {N} }} enter S",
    "target": "state U {{ on s enter {N} }}",
    "on_signal": "state U {{ on {N} enter S }}",
    "on_guard": "state U {{ on s if {N} enter S }}",
    "on_do": "state U {{ on s do {{ {N} }} enter S }}",
    "entry": "state U {{ entry do {{ {N} }} }}",
    "exit": "state U {{ exit do {{ {N} }} }}",
    "choice_if": "choice C {{ if {N} enter S else enter S }}",
    "choice_then": "choice C {{ if g enter {N} else enter S }}",
    "choice_else": "choice C {{ if g enter S else enter {N} }}",
    "choice_do": "choice C {{ if g do {{ {N} }} enter S else enter S }}",
}


def state_machine_models():
    """Yield (name, text) of every model of part 1b"""
    for kind, member in SM_MEMBERS.items():
        for use, text in SM_USES.items():
            name = "P.X" if kind == "substate" else "X"
            lines = ["action a", "guard g", "signal s", "state S", member, text.format(N=name)]
            if use != "initial":
                lines.append("initial enter S")
            for order in ("before", "after"):
                body = "\n  ".join(line for line in lines if line)
                yield f"sm-{use}-{kind}-{order}", f"state machine M {{\n  {body}\n}}\n"
                lines[4], lines[5] = lines[5], lines[4]


TOKEN = re.compile(r'[A-Za-z_][A-Za-z_0-9]*|0x[0-9a-fA-F]+|\d+\.\d+|\d+|"[^"\n]*"|[^\sA-Za-z_0-9]')
WORDS = (
    "U8 U32 U64 I32 F32 bool string sync async guarded input output passive active queued"
    " component instance topology import module constant array struct enum type port state"
    " machine signal action guard choice initial enter if else do on telemetry event command"
    " param size default format id base priority severity template expand interface -1 0 1 255"
    " 65536 4294967296 18446744073709551616 1.5 true false [ ] { } ( ) , . : = -> + - * /"
    " sizeof dictionary unmatched match with ref locate at"
).split()


def mutate(r, text):
    """One seeded mutation of a source text"""
    tokens = [(m.start(), m.end()) for m in TOKEN.finditer(text)]
    lines = text.split("\n")
    how = r.randrange(9)
    if not tokens:
        return text + "\n"
    a, b = r.choice(tokens)
    if how == 0:
        return text[:a] + text[b:]
    if how == 1:
        return text[:a] + r.choice(WORDS) + text[b:]
    if how == 2:
        return text[:b] + " " + r.choice(WORDS) + text[b:]
    if how == 3 and len(tokens) > 1:
        (a, b), (c, d) = sorted(r.sample(tokens, 2))
        return text[:a] + text[c:d] + text[b:c] + text[a:b] + text[d:]
    if how == 4:
        i = r.randrange(len(lines))
        return "\n".join(lines[:i] + [lines[i]] + lines[i:])
    if how == 5:
        i = r.randrange(len(lines))
        return "\n".join(lines[:i] + lines[i + 1 :])
    if how == 6 and len(lines) > 1:
        i, j = r.sample(range(len(lines)), 2)
        lines[i], lines[j] = lines[j], lines[i]
        return "\n".join(lines)
    if how == 7:
        # Another identifier of the same file in the place of this one: the
        # mutation that makes a use resolve to a definition of another kind
        names = sorted({text[c:d] for c, d in tokens if text[c].isalpha() or text[c] == "_"})
        if names and (text[a].isalpha() or text[a] == "_"):
            return text[:a] + r.choice(names) + text[b:]
    token = text[a:b]
    if token.isdigit():
        return text[:a] + str(r.choice([0, -1, int(token) + 1, 2**31, 2**32, 2**63, 2**64])) + text[b:]
    return text[:a] + token + token + text[b:]


def mutant_models(count, seed):
    """Yield (name, text, directory of the mutated file) of part 2"""
    r = random.Random(seed)
    files = sorted(MUTANT_SOURCES.rglob("*.fpp"))
    for i in range(count):
        source = r.choice(files)
        text = mutate(r, source.read_text(errors="replace"))
        if r.random() < 0.3:
            text = mutate(r, text)
        yield f"mutant-{seed}-{i}", text, source.parent


def run(binary, name, cwd):
    try:
        p = subprocess.run(
            [str(binary), name],
            cwd=cwd,
            capture_output=True,
            timeout=300,
            stdin=subprocess.DEVNULL,
            env={**os.environ, "LC_ALL": "C.UTF-8"},
        )
    except subprocess.TimeoutExpired:
        return ("timeout", b"", b""), None
    stderr = b"".join(line for line in p.stderr.splitlines(True) if not line.startswith(b"\tat "))
    return (p.returncode, p.stdout, stderr), throw_site(p.stderr)


def throw_site(stderr):
    """The first frame of the analysis in a stack trace: `File.scala:line`"""
    match = re.search(rb"\tat fpp\.compiler\.analysis\.[^(]*\(([A-Za-z]+\.scala:[0-9]+)\)", stderr)
    return match.group(1).decode() if match else None


def compare(job):
    name, text, cwd, tools = job
    path = pathlib.Path(cwd) / f"{name}.fpp"
    path.write_text(text)
    differences = []
    thrown = set()
    for tool in tools:
        reference, site = run(REFERENCE_BIN / tool, path.name, cwd)
        rust, _ = run(RUST_BIN / tool, path.name, cwd)
        if reference != rust:
            differences.append((tool, reference, rust))
        if reference[2].startswith(b"Exception in thread"):
            # The exception without the locations, which name the model
            line = reference[2].split(b"\n")[0].split(b"(")[0].decode(errors="replace")
            thrown.add((site or "outside the analysis", line))
    return name, text, differences, thrown


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 1)
    parser.add_argument("--mutants", type=int, default=0)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--tools", default=TOOLS)
    parser.add_argument("--keep", help="directory that gets the models that differ")
    parser.add_argument("--no-kinds", action="store_true", help="part 2 only")
    parser.add_argument("--list", action="store_true", help="print the names of the models")
    args = parser.parse_args()
    tools = args.tools.split(",")

    scratch = pathlib.Path(tempfile.mkdtemp(prefix="fpp-wrong-kinds-"))
    mutants = scratch / "mutants"
    jobs = []
    if not args.no_kinds:
        jobs += [(name, text, scratch, tools) for name, text in wrong_kind_models()]
        jobs += [(name, text, scratch, tools) for name, text in state_machine_models()]
    if args.mutants:
        # The mutants run next to the files that their sources include
        shutil.copytree(MUTANT_SOURCES, mutants)
        for name, text, parent in mutant_models(args.mutants, args.seed):
            jobs.append((name, text, mutants / parent.relative_to(MUTANT_SOURCES), tools))
    if args.list:
        print("\n".join(job[0] for job in jobs))
        return 0

    different = 0
    thrown = {}
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        for name, text, differences, exceptions in pool.map(compare, jobs):
            for exception in exceptions:
                thrown[exception] = thrown.get(exception, 0) + 1
            for tool, reference, rust in differences:
                different += 1
                print(f"DIFFERENT {tool} {name}")
                print(f"  reference: status {reference[0]} {reference[2][:300]!r}")
                print(f"  fpp-rust:  status {rust[0]} {rust[2][:300]!r}")
                if args.keep:
                    keep = pathlib.Path(args.keep)
                    keep.mkdir(parents=True, exist_ok=True)
                    (keep / f"{name}.fpp").write_text(text)
    remove_tree(scratch, ignore_errors=True)
    print(f"{len(jobs)} models, {len(tools)} tools: {different} commands differ")
    # The places where the reference throws: evidence that the models reach them
    for (site, exception), count in sorted(thrown.items()):
        print(f"  the reference throws on {count} models at {site}: {exception}")
    # A site that the inventory says no input reaches, and that a model reached
    unlisted = sorted({site for site, _ in thrown} - reached_sites() - {"outside the analysis"})
    for site in unlisted:
        print(f"NOT IN THE INVENTORY AS REACHED: {site} (docs/scala-crash-sites.tsv)")
    return 1 if different or unlisted else 0


def reached_sites():
    """The sites of class `reached` of the inventory, as `File.scala:line`"""
    sites = set()
    for row in (ROOT / "docs/scala-crash-sites.tsv").read_text().splitlines():
        fields = row.split("\t")
        if len(fields) >= 3 and fields[2] == "reached":
            sites.add(fields[0].rsplit("/", 1)[-1])
    return sites


if __name__ == "__main__":
    sys.exit(main())
