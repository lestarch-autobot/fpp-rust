#!/usr/bin/env python3
"""Random topologies for fpp-to-layout: direct, pattern, matched, imported connections."""
import random, sys
seed, size = int(sys.argv[1]), int(sys.argv[2])
r = random.Random(seed * 1000 + size)
o = []
o.append("""port P
port Q(a: U32)
port R -> U32
passive component Plain {
  sync input port pIn: [8] P
  guarded input port qIn: [3] Q
  sync input port rIn: [2] R
  output port pOut: [8] P
  output port qOut: [3] Q
  output port rOut: [2] R
  sync input port sIn: [5] serial
  output port sOut: [5] serial
  sync input port $port: P
  output port $state: P
}
passive component Matched {
  sync input port mIn: [6] P
  output port mOut: [6] P
  match mOut with mIn
}
active component Act {
  async input port aIn: [4] P
  output port aOut: [4] P
  async input port schedIn: Svc.Sched
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  async command C
  event E severity activity high format "e"
  telemetry T: U32
  param PP: U32 default 1
}
passive component CmdDisp {
  sync input port cmdRegIn: [10] Fw.CmdReg
  output port cmdOut: [10] Fw.Cmd
  sync input port cmdRespIn: Fw.CmdResponse
}
passive component Services {
  sync input port eventIn: Fw.Log
  sync input port textIn: Fw.LogText
  sync input port timeIn: Fw.Time
  sync input port tlmIn: Fw.Tlm
  sync input port prmGet: Fw.PrmGet
  sync input port prmSet: Fw.PrmSet
}
""")
names = []
pool = ["a", "b", "zeta", "Alpha", "$instance", "_x", "x9", "m1", "LongInstanceNameForLayout", "B", "aa", "ab", "ba"]
ninst = min(len(pool) + 20, 2 + size)
kinds = {}
mods = {}
for i in range(ninst):
    nm = pool[i] if i < len(pool) else f"i{i}"
    k = r.choice(["Plain", "Plain", "Matched", "Act"])
    mod = r.choice([None, None, "M", "M.N"])
    extra = " queue size 10 stack size 1024 priority 1" if k == "Act" else ""
    decl = f"instance {nm}: {k} base id {hex(0x1000 * (i + 1))}{extra}"
    if mod:
        parts = mod.split(".")
        decl = "".join(f"module {p} {{ " for p in parts) + decl + " }" * len(parts)
    o.append(decl)
    q = (mod + "." if mod else "") + nm
    names.append(q); kinds[q] = k
o.append("instance cmdDisp: CmdDisp base id 0x900000")
o.append("instance services: Services base id 0x910000")
OUT = {"Plain": [("pOut", 8, "P"), ("qOut", 3, "Q"), ("rOut", 2, "R"), ("sOut", 5, "S"), ("$state", 1, "P")], "Matched": [("mOut", 6, "P")], "Act": [("aOut", 4, "P")]}
IN = {"Plain": [("pIn", 8, "P"), ("qIn", 3, "Q"), ("rIn", 2, "R"), ("sIn", 5, "S"), ("$port", 1, "P")], "Matched": [("mIn", 6, "P")], "Act": [("aIn", 4, "P")]}
gpool = ["G", "g", "Aa", "BB", "$connections", "Z9", "_", "Command", "Events", "LongGraphName" * 3] + [f"G{i}" for i in range(40)]
# For each topology, the port numbers it connects: (instance, port) ->
# [numbers given, connections without a number]. A model is valid only if
# the numbers of an output port differ and its connections fit in the port
# array, counting the connections of imported topologies. The two ports of
# a matched pair are counted as one port, input included: a number is used
# once at either, and what is left is free at both for matched numbering.
usage = {}
def slot(inst, port):
    """The key of a port in a usage and the size of its array."""
    return ((inst, "matched"), 6) if kinds[inst] == "Matched" else ((inst, port[0]), port[1])
def merged_usage(imports):
    """The usage of the imports that fit together, and those imports."""
    used, kept = {}, []
    for im in imports:
        trial = {key: [set(v[0]), v[1], v[2]] for key, v in used.items()}
        for key, (numbers, unnumbered, limit) in usage[im].items():
            entry = trial.setdefault(key, [set(), 0, limit])
            if entry[0] & numbers: break
            entry[0] |= numbers; entry[1] += unnumbered
            if len(entry[0]) + entry[1] > limit: break
        else:
            used, kept = trial, kept + [im]
    return used, kept
def topo(name, insts, ngraph, nconn, imports):
    used, imports = merged_usage(imports)
    pairs = set()
    t = [f"topology {name} {{"]
    for im in imports: t.append(f"  import {im}")
    for q in insts: t.append(f"  instance {q}")
    def fits(inst, port):
        key, limit = slot(inst, port)
        entry = used.get(key, [set(), 0])
        return len(entry[0]) + entry[1] < limit
    def take(inst, port, number):
        """Reserve a connection at a port; false if it does not fit."""
        key, limit = slot(inst, port)
        entry = used.setdefault(key, [set(), 0, limit])
        if not fits(inst, port) or number in entry[0]: return False
        if number is None: entry[1] += 1
        else: entry[0].add(number)
        return True
    for g in range(ngraph):
        gn = r.choice(gpool[:max(3, min(len(gpool), size + 2))])
        t.append(f"  connections {gn} {{")
        for _ in range(r.randrange(0, nconn + 1)):
            a = r.choice(insts); b = r.choice(insts)
            po = r.choice(OUT[kinds[a]])
            cands = [p for p in IN[kinds[b]] if p[2] == po[2] or "S" in (p[2], po[2])]
            cands = [p for p in cands if not (p[2] == "S" and po[2] == "R") and not (po[2] == "S" and p[2] == "R")]
            if not cands: continue
            pi = r.choice(cands)
            number = r.randrange(po[1]) if r.random() < 0.5 else None
            to = r.randrange(pi[1]) if r.random() < 0.5 else None
            if kinds[a] == "Matched" and kinds[b] == "Matched" and a != b and r.random() < 0.5:
                # A matched pair, once for two instances: the tool picks
                # one number for both ends of both connections
                if (a, b) not in pairs and fits(a, po) and fits(b, po):
                    take(a, po, None); take(b, po, None)
                    pairs.update([(a, b), (b, a)])
                    t.append(f"    {a}.mOut -> {b}.mIn"); t.append(f"    {b}.mOut -> {a}.mIn")
                continue
            if kinds[b] == "Matched" and not fits(b, pi): continue
            if not take(a, po, number): continue
            if kinds[b] == "Matched" and not take(b, pi, to): to = None; take(b, pi, to)
            fo = "" if number is None else f"[{number}]"
            ti = "" if to is None else f"[{to}]"
            um = "unmatched " if "Matched" in (kinds[a], kinds[b]) else ""
            t.append(f"    {um}{a}.{po[0]}{fo} -> {b}.{pi[0]}{ti}")
        t.append("  }")
    if any(kinds[q] == "Act" for q in insts) and r.random() < 0.6:
        t.append("  instance cmdDisp"); t.append("  instance services")
        pats = ["command connections instance cmdDisp", "event connections instance services", "text event connections instance services",
                "time connections instance services", "telemetry connections instance services", "param connections instance services"]
        r.shuffle(pats)
        for p in pats[:r.randrange(1, 7)]:
            if r.random() < 0.3:
                tg = [q for q in insts if kinds[q] == "Act"]
                p += " {" + ", ".join(r.sample(tg, r.randrange(1, len(tg) + 1))) + "}"
            t.append("  " + p)
    t.append("}")
    return "\n".join(t), used
ntop = 1 + r.randrange(1 + size // 4)
tn = []
for i in range(ntop):
    nm = r.choice(["T", "Top", "$topology", "M_T", "A_B_C"]) + (str(i) if i else "")
    insts = r.sample(names, r.randrange(1, min(len(names), 3 + size) + 1))
    imports = r.sample(tn, r.randrange(0, min(2, len(tn)) + 1)) if r.random() < 0.4 else []
    body, used = topo(nm, insts, r.randrange(0, 2 + size), 1 + size * 2, imports)
    # Not `A.B`: inside it, `B` would be the module and not the instance
    mod = r.choice([None, None, "M", "A.K"])
    if mod:
        parts = mod.split(".")
        body = "".join(f"module {p} {{\n" for p in parts) + body + "\n}" * len(parts)
        tn.append(mod + "." + nm)
    else: tn.append(nm)
    usage[tn[-1]] = used
    o.append(body)
print("\n".join(o))
