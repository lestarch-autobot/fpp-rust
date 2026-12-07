#!/usr/bin/env python3
"""Seeded generator of invalid models: an error and where it is located.

usage: errors.py <seed> <directory>

Writes `<directory>/model.fpp` and the files it includes. A model holds one
or two definitions in error, taken from a catalog (uses of undefined symbols,
implied uses, type mismatches, duplicates, bad values, bad component and
topology members), or an error whose text prints five or more elements in
the order of a Scala hash collection (the members of anonymous struct types,
with names whose `String.hashCode` collide). Each is put at a random place: nested modules, components
and topologies, include specifiers at each of these levels (also in a
subdirectory, also chained), module templates and their expansions, behind
blank lines, comments, annotations and form feeds. So the text of the
error exercises the location, the `included at` chain and the `expanded at`
chain that the tools print.

The same seed gives the same model on every machine.
"""

import pathlib
import random
import sys

# Special ports, with the definitions they use
PRELUDE = """module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port Tlm
  port Time
  port PrmGet
  port PrmSet
  port DpRequest
  port DpResponse
  port DpSend
  port DpGet
}
"""

SPECIAL_PORTS = [
    "command recv port cmdIn",
    "command reg port cmdRegOut",
    "command resp port cmdResponseOut",
    "event port logOut",
    "text event port logTextOut",
    "telemetry port tlmOut",
    "time get port timeGetOut",
    "param get port prmGetOut",
    "param set port prmSetOut",
]

# Definitions in error at the level of a module; `N` is a fresh name
MODULE_ERRORS = [
    "constant N = undefinedSymbol",
    "constant N = Undefined.symbol",
    'constant N = 1 + "s"',
    "constant N = 1 / 0",
    "constant N = N",
    "constant N = [1, \"a\"]",
    "constant N = { a = 1, a = 2 }",
    "constant N = [1, 2][2]",
    "constant N = { a = 1 }.b",
    "constant N = 1\nconstant N = 2",
    "constant N = templateParam",
    "enum N_E { X, Y }\nconstant N = [ { }, { q0 = N_E.X } ]",
    "array N = [3] UndefinedType",
    "array N = [0] U32",
    "array N = [2] U32 default [1, 2, 3]",
    'array N = [2] U32 format "{f}"',
    "array N = [3] string size 0",
    "array N = [2] N",
    "struct N { x: U32, x: F32 }",
    'struct N { x: U32 format "{s}" }',
    "struct N { x: U32 } default { y = 1 }",
    "struct N { x: [0] U32 }",
    "enum N { A = 1, B = 1 }",
    "enum N { A, B = 2 }",
    "enum N: F32 { A }",
    "enum N { A } default 3",
    "enum N { A, A }",
    "type N = Undefined.N",
    "port N(a: U32, a: U32)",
    "port N(a: UndefinedType)",
    "instance N: UndefinedComponent base id 0x100",
    "passive component N { async input port p: N_P }",
    "passive component N { sync command C }",
    "passive component N { telemetry T: U32 }",
    "passive component N { event E severity activity high format \"e\" }",
    "passive component N { param P: U32 }",
    "active component N { }",
    "queued component N { }",
    "state machine N { initial enter S }",
    "state machine N { state S }",
    "state machine N { initial enter S\n state S { on s enter T } }",
    "state machine N { signal s\n initial enter S\n state S\n state T }",
    'locate constant N at "missing.fpp"',
    "topology N { instance undefinedInstance }",
    "topology N { import UndefinedTopology }",
    "interface N { sync input port p: UndefinedPort }",
    "interface N { import N }",
    "expand UndefinedTemplate(constant 1)",
]

# Members in error of a component that has the special ports
COMPONENT_ERRORS = [
    "async input port N: UndefinedPort",
    "sync input port N: [0] Fw.Cmd",
    "output port N: [1 + true] Fw.Cmd",
    "telemetry N: UndefinedType",
    "telemetry N: U32 id -1",
    "telemetry N: U32 id 1\ntelemetry N_2: U32 id 1",
    'telemetry N: U32 format "{s}"',
    'event N severity activity high format "{} {}"',
    'event N(a: U32) severity warning high id 0x10 format "{s}"',
    'event N severity activity high format "a"\nevent N severity activity low format "b"',
    'param N: U32 default "s"',
    "param N: UndefinedType",
    "async command N opcode 0x10",
    "sync command N(a: U32, a: U32)",
    "command recv port cmdIn",
    "product record N: U32",
    "internal port N",
    "state machine instance N: UndefinedMachine",
    "match N with N_2",
    "import UndefinedInterface",
    "constant N = undefinedSymbol",
    "enum N { A = 1, B = 1 }",
]

# Members in error of a topology that has the instances `a` and `b`
TOPOLOGY_ERRORS = [
    "instance undefinedInstance",
    "instance a",
    "connections N { a.out -> b.undefined }",
    "connections N { a.out[5] -> b.inp }",
    "connections N { a.inp -> b.inp }",
    "connections N { a.out -> a.out }",
    "connections N { undefinedInstance.out -> b.inp }",
    "command connections instance undefinedInstance",
    "time connections instance a",
    "telemetry packets N { packet A id 0 group 0 { a.undefined } }",
    "telemetry packets N { packet A id 0 group 0 { }\n packet A id 1 group 0 { } }",
    "import UndefinedTopology",
    "import N_T",
]


# Names with equal `String.hashCode` in groups (`Aa` and `BB` hash alike), so
# that members meet in collision nodes of the Scala hash tries
COLLIDING = [a + b + c for a in ("Aa", "BB") for b in ("Aa", "BB") for c in ("Aa", "BB")]
COLLIDING += [a + b for a in ("Aa", "BB") for b in ("Aa", "BB")]
PLAIN = list("abcdefghijklmnopqrstuvwxyz") + [f"m{i}" for i in range(40)]


class Model:
    """A model under construction: the files and the names in use"""

    def __init__(self, seed):
        self.random = random.Random(seed)
        self.files = {}
        self.count = 0

    def name(self, prefix):
        """A fresh name"""
        self.count += 1
        return f"{prefix}{self.count}"

    def error(self, catalog):
        """An entry of `catalog` with fresh names, as lines"""
        return self.random.choice(catalog).replace("N", self.name("n")).split("\n")

    def struct(self, names):
        """An anonymous struct value with members `names`"""
        values = ["0", "1", "2.5", "true", '"s"', "[1, 2]", "{ x = 1 }"]
        uniform = self.random.random() < 0.5
        members = [f"{n} = {'0' if uniform else self.random.choice(values)}" for n in names]
        return "{ " + ", ".join(members) + " }"

    def order_error(self):
        """An error that prints the type of anonymous structs with five or
        more members: the members come in the order of a Scala `Map`, and
        those of the common type of several structs in the order of
        `Map.++` (Type.scala, `commonType`)"""
        r = self.random
        pool = r.sample(COLLIDING, r.randint(2, len(COLLIDING))) + r.sample(PLAIN, r.randint(3, 20))
        r.shuffle(pool)
        name = self.name("n")
        if r.random() < 0.3:
            value = self.struct(pool)
        else:
            # Structs that share some members: integers, so the types agree
            structs = []
            for _ in range(r.choice([2, 2, 3])):
                names = r.sample(pool, r.randint(min(5, len(pool)), len(pool)))
                structs.append("{ " + ", ".join(f"{n} = {i}" for i, n in enumerate(names)) + " }")
            value = "[ " + ", ".join(structs) + " ]"
        use = r.choice([f"{name}.zzz", f"{name} + 1", f"{name}[100]", f'"s" + {name}'])
        return [f"constant {name} = {value}", f"constant {name}_2 = {use}"]

    def decorate(self, lines):
        """Put text that is not a definition around `lines`: it moves the
        location and must not move anything else"""
        r = self.random
        before = [
            [],
            [""],
            ["", ""],
            ["# a comment"],
            ["@ An annotation"],
            ["@ An annotation", "@ on two lines"],
            ["\f"],
            ["# a comment", "", "@ An annotation"],
        ]
        after = [[], [], [""], ["@< A post annotation"], ["# a comment"]]
        indent = r.choice(["", "", "  ", "    "])
        return r.choice(before) + [indent + line for line in lines] + r.choice(after)

    def write(self, file, lines, end):
        """Record the text of `file`. An include specifier names a file
        relative to the file it is in."""
        up = "../" * file.count("/")
        self.files[file] = "\n".join(lines).replace("@ROOT@", up) + end

    def include(self, lines):
        """Move `lines` to a file and include it"""
        directory = self.random.choice(["", "", "sub/", "sub/deeper/"])
        file = f"{directory}{self.name('inc')}.fppi"
        self.write(file, lines, "\n")
        return [f'include "@ROOT@{file}"']

    def in_module(self, lines):
        """`lines`, which are module members, at some place in a module"""
        r = self.random
        templates = 0
        for _ in range(r.randint(0, 4)):
            lines = self.decorate(lines)
            kind = r.choice(["module", "include", "include", "template", "template"])
            # A template in a template is an error of its own: make it rare
            if kind == "template":
                templates += 1
                if templates > 1 and r.random() < 0.9:
                    kind = "include"
            if kind == "module":
                lines = [f"module {self.name('M')} {{"] + lines + ["}"]
            elif kind == "include":
                lines = self.include(lines)
            else:
                template = self.name("T")
                lines = (
                    [f"module template {template}(constant templateParam: U32) {{"]
                    + lines
                    + ["}"]
                    + r.choice([[], [""], ["# a comment"]])
                    + r.choice(
                        [
                            [f"expand {template}(constant 3)"],
                            [f"module {self.name('M')} {{ expand {template}(constant 3) }}"],
                            [
                                f"expand {template}(constant 3)",
                                f"module {self.name('M')} {{ expand {template}(constant 4) }}",
                            ],
                        ]
                    )
                )
        return lines

    def in_definition(self, lines):
        """`lines`, which are members of a component or topology, directly or
        through include specifiers"""
        for _ in range(self.random.randint(0, 2)):
            lines = self.include(self.decorate(lines))
        return self.decorate(lines)

    def component_error(self):
        """A component with a member in error"""
        r = self.random
        ports = [p for p in SPECIAL_PORTS if r.random() < 0.9]
        members = [[p] for p in ports] + [self.in_definition(self.error(COMPONENT_ERRORS))]
        r.shuffle(members)
        kind = r.choice(["passive", "passive", "active", "queued"])
        lines = [f"{kind} component {self.name('C')} {{"]
        lines += ["  " + line for member in members for line in member]
        return lines + ["}"]

    def topology_error(self):
        """A topology with a member in error"""
        r = self.random
        c, port, top = self.name("C"), self.name("P"), self.name("Top")
        error = [line.replace("a.", f"a{c}.").replace("b.", f"b{c}.") for line in self.error(TOPOLOGY_ERRORS)]
        error = [line.replace("instance a", f"instance a{c}") for line in error]
        members = [[f"instance a{c}"], [f"instance b{c}"], self.in_definition(error)]
        r.shuffle(members)
        return [
            f"port {port}",
            f"passive component {c} {{",
            f"  sync input port inp: [2] {port}",
            f"  output port out: [2] {port}",
            "}",
            f"instance a{c}: {c} base id 0x{r.randint(1, 9)}000",
            f"instance b{c}: {c} base id 0x{r.randint(1, 9)}800",
            f"topology {top} {{",
            *["  " + line for member in members for line in member],
            "}",
        ]

    def generate(self):
        """Write the main file"""
        r = self.random
        parts = []
        if r.random() < 0.7:
            parts.append(PRELUDE.rstrip("\n").split("\n"))
        for _ in range(r.choice([1, 1, 1, 2])):
            kind = r.choice(["module", "module", "component", "topology", "order"])
            if kind == "module":
                lines = self.error(MODULE_ERRORS)
            elif kind == "order":
                lines = self.order_error()
            elif kind == "component":
                lines = self.component_error()
            else:
                lines = self.topology_error()
            parts.append(self.in_module(lines))
        for _ in range(r.randint(0, 3)):
            valid = r.choice(["constant N = 1", "array N = [3] U32", "struct N { x: U32 }", "port N"])
            parts.append(valid.replace("N", self.name("v")).split("\n"))
        prelude = parts[:1] if parts[0][0] == "module Fw {" and r.random() < 0.8 else []
        rest = parts[len(prelude):]
        r.shuffle(rest)
        end = r.choice(["\n", "\n", "", "\r\n"])
        self.write("model.fpp", [line for part in prelude + rest for line in part], end)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    model = Model(int(sys.argv[1]))
    directory = pathlib.Path(sys.argv[2])
    model.generate()
    for name, text in model.files.items():
        path = directory / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, newline="")


if __name__ == "__main__":
    main()
