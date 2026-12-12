#!/usr/bin/env python3
"""The nestable constructs of FPP, each as a model nested n deep (from the
eighth external review). usage: depth_shapes.py N OUTDIR"""
import os, sys
j = "".join
SHAPES = {
    "struct_value": lambda n: "constant a = " + "{ x = " * n + "1" + " }" * n + "\n",
    "array_value": lambda n: "constant a = " + "[" * n + "1" + "]" * n + "\n",
    "mixed_value": lambda n: "constant a = " + "[{ x = " * n + "1" + " }]" * n + "\n",
    "parens": lambda n: "constant a = " + "(" * n + "1" + ")" * n + "\n",
    "unary": lambda n: "constant a = " + "-" * n + "1\n",
    "binop_left": lambda n: "constant a = " + "1 + " * n + "1\n",
    "binop_right": lambda n: "constant a = " + "1 + (" * n + "1" + ")" * n + "\n",
    "dot_chain": lambda n: "constant s = 1\nconstant a = s" + ".b" * n + "\n",
    "subscript_chain": lambda n: "constant x = [1]\nconstant a = x" + "[0]" * n + "\n",
    "subscript_nest": lambda n: "constant x = [0]\nconstant a = " + "x[" * n + "0" + "]" * n + "\n",
    "modules": lambda n: "module M {" * n + " constant c = 1 " + "}" * n + "\n",
    "modules_distinct": lambda n: j("module M%d {" % i for i in range(n)) + " constant c = 1 " + "}" * n + "\nconstant d = " + j("M%d." % i for i in range(n)) + "c\n",
    "states": lambda n: "state machine S { initial enter A\n" + "state A { initial enter A\n" * n + "state A" + "}\n" * n + " }\n",
    "states_distinct": lambda n: "state machine S { initial enter A0\n" + j("state A%d { initial enter A%d\n" % (i, i + 1) for i in range(n)) + "state A%d" % n + "\n}" * n + " }\n",
    "choice_chain": lambda n: "state machine S { guard g\n initial enter C0\n" + j("choice C%d { if g enter C%d else enter C%d }\n" % (i, i + 1, i + 1) for i in range(n)) + "state T\nchoice C%d { if g enter T else enter T } }\n" % n,
    "struct_type_chain": lambda n: j("struct S%d { x: S%d }\n" % (i, i + 1) for i in range(n)) + "struct S%d { x: U32 }\n" % n,
    "array_type_chain": lambda n: j("array A%d = [1] A%d\n" % (i, i + 1) for i in range(n)) + "array A%d = [1] U32\n" % n,
    "alias_chain": lambda n: j("type A%d = A%d\n" % (i, i + 1) for i in range(n)) + "type A%d = U32\n" % n,
    "struct_type_default": lambda n: j("struct S%d { x: S%d }\n" % (i, i + 1) for i in range(n)) + "struct S%d { x: U32 }\nconstant v = " % n + "{ x = " * n + "{ x = 1 }" + " }" * n + "\narray Z = [1] S0 default [v]\n",
    "const_chain": lambda n: j("constant c%d = c%d + 1\n" % (i, i + 1) for i in range(n)) + "constant c%d = 0\n" % n,
    "const_struct_chain": lambda n: j("constant c%d = { x = c%d }\n" % (i, i + 1) for i in range(n)) + "constant c%d = 0\n" % n,
    "const_array_chain": lambda n: j("constant c%d = [ c%d ]\n" % (i, i + 1) for i in range(n)) + "constant c%d = 0\n" % n,
    "topology_import_chain": lambda n: j("topology T%d { import T%d }\n" % (i, i + 1) for i in range(n)) + "topology T%d {}\n" % n,
    "interface_import_chain": lambda n: "port P\n" + j("interface I%d { import I%d }\n" % (i, i + 1) for i in range(n)) + "interface I%d { sync input port p: P }\npassive component C { import I0 }\n" % n,
    "annotations": lambda n: "@ a\n" * n + "constant a = 1" + "\n@< b" * n + "\n",
    "enum_const_chain": lambda n: j("enum E%d { A = E%d.A + 1 }\n" % (i, i + 1) for i in range(n)) + "enum E%d { A = 0 }\n" % n,
    "array_size_chain": lambda n: j("array A%d = [c%d] U8\nconstant c%d = c%d\n" % (i, i, i, i + 1) for i in range(n)) + "constant c%d = 1\n" % n,
    "sm_state_transitions_up": lambda n: "state machine S { signal s\n initial enter A0\n" + j("state A%d { initial enter A%d\n" % (i, i + 1) for i in range(n)) + "state A%d { on s enter A0 }" % n + "\n}" * n + " }\n",
    "component_in_modules": lambda n: "module M {" * n + " passive component C { state machine S { initial enter A\n state A }\n state machine instance s: S } " + "}" * n + "\n",
    "topology_in_modules": lambda n: "passive component C {}\ninstance c: C base id 1\n" + "module M {" * n + " topology T { instance c } " + "}" * n + "\n",
    "string_concat_like": lambda n: "constant s0 = \"a\"\n" + j("constant s%d = [s%d, s%d]\n" % (i + 1, i, i) for i in range(min(n, 24))),
    "open_parens": lambda n: "constant a = " + "(" * n + "\n",
    "open_states": lambda n: "state machine S { " + "state A { " * n + "\n",
    "open_structs": lambda n: "constant a = " + "{ x = " * n + "\n",
    "open_arrays_type": lambda n: "struct Q { m: " + "[" * n + "\n",
    "tlm_packet_group_expr": lambda n: "passive component C { telemetry port t\n time get port g\n telemetry T: U32 }\ninstance c: C base id 0\ntopology T { instance c\n telemetry packets P { packet A id " + "(" * n + "0" + ")" * n + " group 0 { c.T } } }\n",
    "unicode_deep": lambda n: "constant a = " + "{ x = " * n + "\"\U0001F600\u00e9\"" + " }" * n + " @< caf\u00e9 \u202e\n",
    "crlf_deep": lambda n: "constant a = " + "[\r\n" * n + "1" + "]\r" * n + "\r\n",
}


def cases(n):
    for name, text in SHAPES.items():
        yield name, text(n)


if __name__ == "__main__":
    n, out = int(sys.argv[1]), sys.argv[2]
    os.makedirs(out, exist_ok=True)
    for name, text in cases(n):
        with open(os.path.join(out, name + ".fpp"), "w", encoding="utf-8", newline="") as f:
            f.write(text)
