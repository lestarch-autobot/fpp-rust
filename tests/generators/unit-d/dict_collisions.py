#!/usr/bin/env python3
"""Hash-collision models: 4 definitions whose JSON values have the same hash, after exotic syntax."""
import random, sys
PRE = [
"",
"# comment only\n",
"type Abs\n",
"port P1(a: U32, ref b: string size 4) -> U8\n",
"port P2\n",
"constant pa = [1, 2, [3][0]]\n" if False else "constant pa = [1, 2, 3]\n",
"constant pb = { x = 1, y = { z = \"s\" }, w = [true, false] }\n",
"constant pc = -(1 + 2) * 3 / 4 - 0x10\n",
"constant pd = pb.y.z\n",
"constant pe = 1.5e3; constant pf = \"\"\"\n  multi\n  \"\"\"\n",
"enum PE: U8 { X = 1, Y = 2 } default Y\n",
"array PA = [3] string size 8 default [\"a\", \"b\", \"c\"] format \"{}\"\n",
"struct PS { a: [2] U8 format \"{x}\", b: PE } default { b = PE.X }\n",
"state machine SM1\n",
"""state machine SM2 {
  action a1: U32
  guard g1
  signal s1: U32
  signal s2
  initial do { a1x } enter S1
  action a1x
  state S1 {
    entry do { a1x }
    exit do { a1x }
    on s1 if g1 do { a1 } enter S2
    on s2 enter C
    choice C { if g1 enter S2 else enter S1 }
    initial enter S1a
    state S1a
  }
  state S2 { on s2 do { a1x } }
}
""",
"interface I1 { sync input port pin: P2\n output port pout: [2] P2 }\n",
"""passive component PC1 {
  import I1
  sync input port a: [3] P2
  guarded input port b: P1
  output port c: P1
  internal port ip(x: U32) priority 3 drop
  match pout with a
}
""",
"""active component PC2 {
  async input port a: P2 priority 1 assert
  state machine instance sm: SM2 priority 2 hook
  enum Loc { A, B }
  constant lc = 3
  type LA
}
instance pc2: PC2 base id 0x900000 queue size 1 stack size 2 priority 3 cpu 0 {
  phase 1 \"\"\"
  code
  \"\"\"
}
""",
"module template MT(constant k: U32, type t) { constant tk = k\n array TA = [2] t }\nexpand MT(constant 3, type U8)\n",
"module PM { module PN { constant deep = 1 } }\nmodule PM { constant again = PN.deep }\n",
"locate constant nowhere at \"nowhere.fpp\"\n",
"constant ps = 1, constant pt = 2\n",
"@ pre\nconstant pann = 1 @< post\n",
"""passive component PC3 { sync input port i: P2
  output port o: P2 }
instance x1: PC3 base id 0x800000
instance x2: PC3 base id 0x810000
topology SubTop { instance x1
  instance x2
  connections G { x1.o -> x2.i
    x2.o[0] -> x1.i[0] }
}
""",
]
NAMES = ["AaAa", "AaBB", "BBAa", "BBBB"]
def body(r, nm):
    k = r.randrange(9)
    a = r.choice(["", "@ ann\n", "@ a1\n@ a2\n"])
    post = r.choice(["", " @< post"])
    d = "dictionary "
    if k == 0: return f"{a}{d}constant {nm} = {r.choice(['1','0x10','1 + 2','(3)','-4','2 * (1 + 1)'])}{post}"
    if k == 1: return f"{a}{d}constant {nm} = {r.choice(['1.5','true','\"s\"','1e3','-0.0'])}{post}"
    if k == 2: return f"{a}{d}enum {nm}{r.choice(['',': U8',': I64'])} {{ K0{r.choice([' = 1',''])}{r.choice([' @< kp',''])}\n  K1 }}{r.choice([' default K1',''])}"
    if k == 3: return f"{a}{d}array {nm} = [{r.choice(['3','1 + 2','0x3'])}] {r.choice(['U32','string','string size 3','F64','bool'])}{r.choice(['',' format \"{}\"'])}{post}"
    if k == 4: return f"{a}{d}array {nm} = [2] U8 default {r.choice(['[1, 2]','3','[1 + 1, 0x2]'])}{post}"
    if k == 5: return f"{a}{d}struct {nm} {{ x: {r.choice(['U32','[2] U8','string size 4'])}{r.choice(['',' format \"{}\"'])}{r.choice([' @< mp',''])}\n  y: F32 }}{r.choice(['',' default { x = 1 }']) if False else ''}"
    if k == 6: return f"{a}{d}type {nm} = {r.choice(['U32','string','string size 0x4','F32','bool'])}{post}"
    if k == 7: return f"{a}{d}struct {nm} {{ x: U32, y: F32 }} default {{ {r.choice(['x = 1','y = 1.5','x = 1, y = 2','y = 2, x = 1 + 1'])} }}"
    return f"{a}{d}constant {nm} = {r.choice(['AaE.K','\"é😀\"','0'])}{post}"
def gen(seed):
    r = random.Random(seed); o = []
    o.append("enum AaE { K }\n")
    base = [p for p in PRE if p.startswith(("port P1","port P2","constant pb","enum PE","state machine SM2","interface I1"))]
    keep = r.randrange(0, len(base) + 1) if r.random() < 0.5 else len(base)
    o.extend(base[:keep])
    full = keep == len(base)
    for _ in range(r.randrange(0, 6)):
        p = r.choice(PRE)
        if not full and any(w in p for w in ("P1","P2","pb","PE","SM2","I1")): continue
        if p not in o: o.append(p)
    names = NAMES[:]; r.shuffle(names)
    wrap = r.random() < 0.3
    r2 = random.Random(r.random()); st = r2.getstate()
    for i, nm in enumerate(names):
        r2.setstate(st)
        if wrap: o.append(f"module {nm} {{ " + body(r2, "X") + " }\n")
        else: o.append(body(r2, nm) + "\n")
        if r.random() < 0.3:
            p = r.choice(PRE)
            if (full or not any(w in p for w in ("P1","P2","pb","PE","SM2","I1"))) and p not in o: o.append(p)
    o.append("""passive component C { command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  sync command X }
instance c: C base id 0x100
deployment topology T { instance c }
""")
    return "".join(o)
sys.stdout.write(gen(int(sys.argv[1])))
