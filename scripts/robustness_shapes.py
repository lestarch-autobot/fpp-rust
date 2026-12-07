"""Deep, long and expensive inputs in every expression and definition form.

`cases(n)` and `cases6(n)` yield `(name, text)`. These are the generators of
the fifth and of the sixth external review of unit F (`adv/py/gen.py`,
`gen6.py`), kept as written; the resource
soak (`scripts/robustness-soak.py`) runs each through the language server and
the Python bindings.
"""


def cases(n):
    y = lambda name, t: (name, t)
    yield y("add_chain", "constant a = " + " + ".join(["1"] * n) + "\n")
    yield y("sub_chain", "constant a = " + " - ".join(["1"] * n) + "\n")
    yield y("mul_chain", "constant a = " + " * ".join(["1"] * n) + "\n")
    yield y("div_chain", "constant a = " + " / ".join(["1"] * n) + "\n")
    yield y("mixed_chain", "constant a = " + "".join("1 %s " % "+-*/"[i % 4] for i in range(n)) + "1\n")
    yield y("unary_minus", "constant a = " + "-" * n + "1\n")
    yield y("unary_minus_sp", "constant a = " + "- " * n + "1\n")
    yield y("parens", "constant a = " + "(" * n + "1" + ")" * n + "\n")
    yield y("arrays", "constant a = " + "[" * n + "1" + "]" * n + "\n")
    yield y("structs", "constant a = " + "{ x = " * n + "1" + " }" * n + "\n")
    yield y("dot_chain", "constant a = a" + ".b" * n + "\n")
    yield y("dot_chain_struct", "constant s = { b = 1 }\nconstant a = s" + ".b" * n + "\n")
    yield y("subscript_chain", "constant a = x" + "[0]" * n + "\n")
    yield y("subscript_nest", "constant a = " + "x[" * n + "0" + "]" * n + "\n")
    yield y("neg_paren", "constant a = " + "-(" * n + "1" + ")" * n + "\n")
    yield y("array_wide", "constant a = [" + ", ".join(["1"] * n) + "]\n")
    yield y("struct_wide", "constant a = {" + ", ".join("m%d = 1" % i for i in range(n)) + "}\n")
    yield y("add_paren_right", "constant a = " + "1 + (" * n + "1" + ")" * n + "\n")
    yield y("string_long", 'constant a = "' + "x" * (n * 10) + '"\n')
    yield y("modules_nest", "module M {" * n + "}" * n + "\n")
    yield y("modules_nest_nl", "module M {\n" * n + "}\n" * n)
    yield y("qual_ident_type", "type T\narray A = [3] " + "M." * n + "T\n")
    yield y("qual_ident_instance", "instance " + "a." * n + "b: C base id 1\n")
    yield y("states_nest", "state machine S { initial enter A " + "state A { initial enter A " * n + "}" * n + " }\n")
    yield y("choice_chain", "state machine S { initial enter C0\n" + "".join("choice C%d { if g enter C%d else enter C%d }\n" % (i, i + 1, i + 1) for i in range(n)) + "guard g\nstate T\nchoice C%d { if g enter T else enter T } }\n" % n)
    yield y("state_wide", "state machine S { initial enter S0\n" + "".join("state S%d\n" % i for i in range(n)) + "}\n")
    yield y("do_actions", "state machine S { action a\n initial do { " + ", ".join(["a"] * n) + " } enter T\n state T }\n")
    yield y("enum_wide", "enum E { " + ", ".join("C%d" % i for i in range(n)) + " }\n")
    yield y("enum_dep_chain", "".join("constant c%d = c%d + 1\n" % (i, i + 1) for i in range(n)) + "constant c%d = 0\n" % n)
    yield y("const_cycle", "".join("constant c%d = c%d + 1\n" % (i, (i + 1) % n) for i in range(n)))
    yield y("array_type_chain", "".join("array A%d = [1] A%d\n" % (i, i + 1) for i in range(n)) + "array A%d = [1] U32\n" % n)
    yield y("alias_chain", "".join("type A%d = A%d\n" % (i, i + 1) for i in range(n)) + "type A%d = U32\n" % n)
    yield y("alias_cycle", "".join("type A%d = A%d\n" % (i, (i + 1) % n) for i in range(n)))
    yield y("struct_type_chain", "".join("struct S%d { x: S%d }\n" % (i, i + 1) for i in range(n)) + "struct S%d { x: U32 }\n" % n)
    yield y("struct_default_deep", "".join("struct S%d { x: S%d }\n" % (i, i + 1) for i in range(n)) + "struct S%d { x: U32 }\nconstant v = " % n + "{ x = " * n + "{ x = 1 }" + " }" * n + "\n")
    yield y("array_default_deep", "".join("array A%d = [1] A%d\n" % (i, i + 1) for i in range(n)) + "array A%d = [1] U32 default " % n + "1\n" + "array B = [1] A0 default " + "[" * (n + 1) + "1" + "]" * (n + 1) + "\n")
    yield y("topology_import_chain", "".join("topology T%d { import T%d }\n" % (i, i + 1) for i in range(n)) + "topology T%d {}\n" % n)
    yield y("topology_import_cycle", "".join("topology T%d { import T%d }\n" % (i, (i + 1) % n) for i in range(n)))
    yield y("interface_import_chain", "".join("interface I%d { import I%d }\n" % (i, i + 1) for i in range(n)) + "interface I%d {}\n" % n)
    yield y("connections_wide", "port P\npassive component C { output port o: [%d] P\n sync input port i: [%d] P }\ninstance c: C base id 1\ntopology T { instance c\n connections X {\n" % (n, n) + "".join("c.o[%d] -> c.i[%d]\n" % (i, i) for i in range(n)) + "} }\n")
    yield y("instances_wide", "passive component C {}\n" + "".join("instance c%d: C base id %d\n" % (i, i * 16) for i in range(n)) + "topology T {\n" + "".join("instance c%d\n" % i for i in range(n)) + "}\n")
    yield y("annotations", "@ a\n" * n + "constant a = 1" + "\n@< b" * n + "\n")
    yield y("line_cont", "constant a = 1" + " \\\n + 1" * n + "\n")
    yield y("semis", ";" * n + "constant a = 1" + ";" * n + "\n")
    yield y("commas_err", "constant a = [" + "," * n + "]\n")
    yield y("open_only", "constant a = " + "(" * n + "\n")
    yield y("open_braces", "module M {" * n + "\n")
    yield y("close_only", "}" * n + "\n")
    yield y("garbage_tokens", "@ " * n + "\n" + "-> " * n + "\n")
    yield y("format_string", 'passive component C { event E(' + ", ".join("a%d: U32" % i for i in range(n)) + ') severity activity high format "' + "{} " * n + '" }\n')
    yield y("params_wide", "port P(" + ", ".join("a%d: U32" % i for i in range(n)) + ")\n")
    yield y("string_size_chain", "type T = string size " + " + ".join(["1"] * n) + "\n")
    yield y("array_size_expr_deep", "array A = [" + "(" * n + "3" + ")" * n + "] U32\n")
    yield y("id_expr_deep", "passive component C { event E severity activity high id " + "-" * n + "1 format \"x\" }\n")
    yield y("tlm_packet_wide", "passive component C { telemetry port t\n time get port g\n" + "".join("telemetry T%d: U32\n" % i for i in range(n)) + "}\ninstance c: C base id 0\ntopology T { instance c\n telemetry packets P { packet A id 0 group 0 {\n" + "".join("c.T%d\n" % i for i in range(n)) + "} } }\n")
    yield y("include_self", 'include "self.fpp"\n')
    yield y("enum_const_expr_deep", "enum E { A = " + "(" * n + "1" + ")" * n + " }\n")
    yield y("default_enum_chain", "enum E { A } default " + "(" * n + "E.A" + ")" * n + "\n")
    yield y("priority_deep", "active component C { async input port p: P priority " + " + ".join(["1"] * n) + " }\nport P\n")
    yield y("transition_deep_sm", "state machine S { signal s\n initial enter S0\n" + "".join("state S%d { on s enter S%d }\n" % (i, (i + 1) % n) for i in range(n)) + "}\n")
    yield y("template_like", "module M { " + "constant c = 1; " * n + "}\n")


def cases6(n):
    j = "".join
    yield "struct_diamond", j("struct S%d { a: S%d, b: S%d }\n" % (i, i+1, i+1) for i in range(n)) + "struct S%d { a: U32 }\n" % n
    yield "const_diamond_arr", j("constant c%d = [c%d, c%d]\n" % (i, i+1, i+1) for i in range(n)) + "constant c%d = 1\n" % n
    yield "const_diamond_struct", j("constant c%d = { a = c%d, b = c%d }\n" % (i, i+1, i+1) for i in range(n)) + "constant c%d = 1\n" % n
    yield "const_diamond_add", j("constant c%d = c%d + c%d\n" % (i, i+1, i+1) for i in range(n)) + "constant c%d = 1\n" % n
    yield "const_mul_grow", j("constant c%d = c%d * c%d\n" % (i, i+1, i+1) for i in range(n)) + "constant c%d = 3\n" % n
    yield "array_pow", j("array A%d = [100] A%d\n" % (i, i+1) for i in range(n)) + "array A%d = [100] U8\n" % n
    yield "array_diamond_struct", j("struct S%d { a: [50] S%d }\n" % (i, i+1) for i in range(n)) + "struct S%d { a: U32 }\n" % n
    yield "alias_diamond", j("struct S%d { a: T%d, b: T%d }\ntype T%d = S%d\n" % (i, i, i, i, i+1) for i in range(n)) + "struct S%d { a: U32 }\n" % n
    yield "topo_import_dag", j("topology T%d { import T%d\n import T%d }\n" % (i, i+1, i+2) for i in range(n)) + "topology T%d {}\ntopology T%d {}\n" % (n, n+1)
    yield "topo_import_dag_inst", "passive component C {}\ninstance c: C base id 0\n" + j("topology T%d { import T%d\n import T%d }\n" % (i, i+1, i+2) for i in range(n)) + "topology T%d { instance c }\ntopology T%d { instance c }\n" % (n, n+1)
    yield "iface_import_dag", "port P\n" + j("interface I%d { import I%d\n import I%d }\n" % (i, i+1, i+2) for i in range(n)) + "interface I%d { sync input port p: P }\ninterface I%d { }\n" % (n, n+1)
    # state machines
    yield "sm_choice_diamond_actions", "state machine M { action a\n guard g\n initial enter C0\n" + j("choice C%d { if g do { a } enter D%d else do { a, a } enter E%d }\nchoice D%d { if g enter C%d else enter C%d }\nchoice E%d { if g enter C%d else enter C%d }\n" % (i, i, i, i, i+1, i+1, i, i+1, i+1) for i in range(n)) + "choice C%d { if g enter T else enter T }\n state T }\n" % n
    yield "sm_choice_typed", "state machine M { action a: U32\n guard g: U32\n signal s: U32\n initial enter T\n state T { on s if g do { a } enter C0 }\n" + j("choice C%d { if g do { a } enter C%d else do { a } enter C%d }\n" % (i, i+1, i+1) for i in range(n)) + "choice C%d { if g enter T else enter T }\n }\n" % n
    yield "sm_choice_fan", "state machine M { guard g\n initial enter C0\n" + j("choice C%d { if g enter C%d else enter C%d }\n" % (i, i+1, i+2) for i in range(n)) + "choice C%d { if g enter T else enter T }\nchoice C%d { if g enter T else enter T }\n state T }\n" % (n, n+1)
    yield "sm_nested_choice_states", "state machine M { guard g\n action a\n signal s\n initial enter S0\n" + j("state S%d { entry do { a }\n exit do { a }\n initial enter C%d\n choice C%d { if g enter L%d else enter R%d }\n state L%d { on s enter S%d }\n state R%d { on s enter S%d }\n }\n" % (i, i, i, i, i, i, (i+1) % n, i, (i+2) % n) for i in range(n)) + "}\n"
    yield "sm_state_tower_choice", "state machine M { guard g\n action a\n initial enter A0\n" + j("state A%d { entry do { a }\n initial enter K%d\n choice K%d { if g enter A%d else enter A%d }\n" % (i, i, i, i+1, i+1) for i in range(n)) + "state A%d { initial enter Z\n state Z\n" % n + "}\n" * (n + 1) + "}\n"
    yield "sm_signals_x_states", "state machine M { initial enter S0\n" + j("signal g%d\n" % i for i in range(n)) + j("state S%d { " % i + j("on g%d enter S%d\n" % (k, (i + k) % n) for k in range(n)) + "}\n" for i in range(n)) + "}\n"
    # topologies
    yield "topo_pattern_many", "port Time\nport Cmd\nport CmdReg\nport CmdResp\npassive component C { time get port t\n command recv port ci\n command reg port cr\n command resp port co\n sync command X }\npassive component S { sync input port t: [%d] Time }\n" % max(n,1) + j("instance c%d: C base id %d\n" % (i, i*256) for i in range(n)) + "instance s: S base id 99999999\ntopology T {\n instance s\n" + j("instance c%d\n" % i for i in range(n)) + " time connections instance s\n}\n"
    yield "topo_unmatched_ports", "port P\npassive component C { output port o: [%d] P\n sync input port i: [%d] P\n match o with i }\ninstance a: C base id 0\ninstance b: C base id 100\ntopology T { instance a\n instance b\n connections X {\n" % (n, n) + j("a.o -> b.i\nb.o -> a.i\n" for _ in range(n)) + "} }\n"
    yield "topo_auto_number", "port P\npassive component C { output port o: [%d] P\n sync input port i: [%d] P }\n" % (n, n) + j("instance c%d: C base id %d\n" % (i, i*16) for i in range(n)) + "topology T {\n" + j("instance c%d\n" % i for i in range(n)) + "connections X {\n" + j("c%d.o -> c%d.i\n" % (i, k) for i in range(n) for k in range(0, n, max(1, n//8))) + "} }\n"
    yield "base_id_overlap", "passive component C { " + j("sync command K%d\n" % i for i in range(64)) + "}\n" + j("instance c%d: C base id %d\n" % (i, i) for i in range(n)) + "topology T {\n" + j("instance c%d\n" % i for i in range(n)) + "}\n"
    yield "dup_names", j("constant a = %d\n" % i for i in range(n))
    yield "undef_many", j("constant c%d = u%d.x.y\n" % (i, i) for i in range(n))
    yield "enum_implied_values", "enum E { " + ", ".join("C%d = %d" % (i, i % 7) for i in range(n)) + " }\n"
    yield "struct_fmt_members", "struct S { " + ", ".join('m%d: [%d] F64 format "{.3f} %d"' % (i, (i % 9) + 1, i) for i in range(n)) + " }\n"
    yield "module_reopen", j("module M { module N { constant c%d = M.N.c%d + 1 } }\n" % (i, i+1) for i in range(n)) + "module M { module N { constant c%d = 0 } }\n" % n
    yield "shadow_scopes", j("module M%d { constant x = %s }\n" % (i, "M%d.x" % (i+1) if i < n-1 else "0") for i in range(n)) 
    yield "string_escapes", 'constant s = "' + "\\\\\\\"" * n + '"\n'
    yield "multiline_strings", j('constant s%d = """\n%s\n"""\n' % (i, "  x\\q" * 20) for i in range(n))
    yield "unicode_idents", j("constant caf\u00e9%d = \"\U0001F600\u0301\"\n" % i for i in range(n))
    yield "bidi_ctrl", j("constant c%d = 1 # \u202e\u2066 \x0b\x0c\x00 \ufeff\n" % i for i in range(n))
    yield "crlf_cr_mix", j("constant c%d = 1\r\n@ a\rconstant d%d = 2\r" % (i, i) for i in range(n))
    yield "huge_int", "constant a = " + "9" * (n * 20) + "\nconstant b = a * a\narray A = [a] U32\n"
    yield "hex_huge", "constant a = 0x" + "F" * (n * 20) + "\nconstant b = -a\n"
    yield "float_long", "constant a = " + "1" * n + "." + "5" * n + "e" + "9" * 5 + "\nconstant b = a / 0.0\n"
    yield "shift_like", "constant a = 2\n" + j("constant p%d = %s * %s\n" % (i, "p%d" % (i-1) if i else "a", "p%d" % (i-1) if i else "a") for i in range(n))
    yield "tlm_pkt_omit", "passive component C { telemetry port t\n time get port g\n" + j("telemetry T%d: U32\n" % i for i in range(n)) + "}\n" + j("instance c%d: C base id %d\n" % (i, i * 65536) for i in range(8)) + "topology T { " + j("instance c%d\n" % i for i in range(8)) + " telemetry packets P { packet A id 0 group 0 { c0.T0 }\n} omit {\n" + j("c%d.T%d\n" % (k, i) for k in range(8) for i in range(1, n)) + "} }\n"
    yield "param_dflt_big", "passive component C { param get port pg\n param set port ps\n command recv port ci\n command reg port cr\n command resp port co\n" + j("param P%d: [64] string size 2000 default [%s]\n" % (i, ", ".join(['"%s"' % ("x" * 100)] * 64)) for i in range(n)) + "}\n"
    yield "container_records", "passive component C { product get port g\n product send port s\n time get port t\n" + j("product record R%d: [4] U32 id %d\nproduct container K%d id %d default priority %d\n" % (i, i, i, i, i) for i in range(n)) + "}\n"
    yield "loc_specs", j('locate constant M%d.c at "%s.fpp"\n' % (i, "d/" * 50 + "f%d" % i) for i in range(n))
    yield "include_many_missing", j('include "missing%d.fppi"\n' % i for i in range(n))
    yield "port_matching_many", "port P\npassive component C { " + j("output port o%d: [4] P\n sync input port i%d: [4] P\n match o%d with i%d\n" % (i, i, i, i) for i in range(n)) + "}\ninstance a: C base id 0\ninstance b: C base id 100000\ntopology T { instance a\n instance b\n connections X { " + j("a.o%d -> b.i%d\n b.o%d -> a.i%d\n" % (i, i, i, i) for i in range(n)) + "} }\n"
    yield "deep_mixed", "constant a = " + "[{ x = -(" * n + "1" + ") }]" * n + "\n"
    yield "deep_type_array", "passive component C { event E(a: " + "[2] " * 1 + "U32) severity activity high format \"{}\" }\n" + "array X = " + "[2] " * 1 + "U32\n" + "struct Q { m: " + "[" * n + "\n"
    yield "deep_state_then_choice", "state machine M { initial enter S\n " + "state S { initial enter S\n" * n + "choice C { if g enter S else enter S }\n" + "}\n" * n + "}\n"
    yield "deep_topology_in_module", "module A { " * n + "topology T { instance x }" + " }" * n + "\n"
    yield "annot_long", "@ " + "x" * (n * 100) + "\nconstant a = 1 @< " + "y" * (n * 100) + "\n"
    yield "one_long_line", " ".join("constant c%d = %d;" % (i, i) for i in range(n)) + "\n"
    yield "dot_on_struct_values", "constant s = { " + ", ".join("m%d = %d" % (i, i) for i in range(n)) + " }\n" + j("constant d%d = s.m%d\n" % (i, i) for i in range(n))
    yield "enum_ref_fanout", "enum E { " + ", ".join("C%d" % i for i in range(n)) + " }\n" + "constant a = [" + ", ".join("E.C%d" % i for i in range(n)) + "]\n"
    # Not of the review: defaults stored as one element and a size
    yield "array_default_huge", "array A = [2147483647] U8\nstruct S { a: A, b: [%d] A }\n" % max(n, 1)
