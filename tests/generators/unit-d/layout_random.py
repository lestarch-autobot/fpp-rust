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
def topo(name, insts, ngraph, nconn, imports):
    t = [f"topology {name} {{"]
    for im in imports: t.append(f"  import {im}")
    for q in insts: t.append(f"  instance {q}")
    used_out = {}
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
            fo = f"[{r.randrange(po[1])}]" if r.random() < 0.5 else ""
            ti = f"[{r.randrange(pi[1])}]" if r.random() < 0.5 else ""
            if fo:
                key = (a, po[0], fo)
                if key in used_out: continue
                used_out[key] = 1
            if kinds[a] == "Matched" or kinds[b] == "Matched":
                if r.random() < 0.7: continue
                um = "unmatched " if r.random() < 0.5 else ""
            else: um = ""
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
    return "\n".join(t)
ntop = 1 + r.randrange(1 + size // 4)
tn = []
for i in range(ntop):
    nm = r.choice(["T", "Top", "$topology", "M_T", "A_B_C"]) + (str(i) if i else "")
    insts = r.sample(names, r.randrange(1, min(len(names), 3 + size) + 1))
    imports = r.sample(tn, r.randrange(0, min(2, len(tn)) + 1)) if r.random() < 0.4 else []
    body = topo(nm, insts, r.randrange(0, 2 + size), 1 + size * 2, imports)
    mod = r.choice([None, None, "M", "A.B"])
    if mod:
        parts = mod.split(".")
        body = "".join(f"module {p} {{\n" for p in parts) + body + "\n}" * len(parts)
        tn.append(mod + "." + nm)
    else: tn.append(nm)
    o.append(body)
print("\n".join(o))
