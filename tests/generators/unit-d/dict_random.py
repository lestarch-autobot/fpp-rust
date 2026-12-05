#!/usr/bin/env python3
"""Random FPP models for fpp-to-dict / fpp-to-layout differential testing."""
import random, sys

PRIMS = ["U8","I8","U16","I16","U32","I32","U64","I64","F32","F64","bool","string"]
INTS = ["U8","I8","U16","I16","U32","I32","U64","I64"]
COLL = ["Aa","BB","AaAa","BBBB","AaBB","BBAa","C#"]
ANN = ["plain", 'q "x" \\ y', "ünï 😀", "", "  lead", "a\tb", "</x>", "\u2028 z", "{} %d"]

class G:
    def __init__(s, seed, size):
        s.r = random.Random(seed); s.size = size; s.n = 0
        s.types = []     # (qualified name, kind, numeric?)
        s.iconsts = []   # qualified int constants (small positive)
        s.enums = []     # (qname, [consts])
        s.out = []
    def name(s, p):
        s.n += 1
        r = s.r
        if r.random() < 0.15:
            return f"{r.choice(['Aa','BB'])}{p}{s.n}"
        return f"{p}{s.n}"
    def ann(s, ind=""):
        r = s.r; o = ""
        for _ in range(r.choice([0,0,0,1,1,2])):
            o += f"{ind}@ {r.choice(ANN)}\n"
        return o
    def post(s):
        r = s.r
        return (" @< " + r.choice(ANN)) if r.random() < 0.2 else ""
    def dict_(s):
        return "dictionary " if s.r.random() < 0.4 else ""
    def intexpr(s):
        r = s.r; k = r.randrange(8)
        if k == 0 and s.iconsts: return r.choice(s.iconsts)
        if k == 1 and s.iconsts: return f"{r.choice(s.iconsts)} + {r.randrange(1,4)}"
        if k == 2: return f"0x{r.randrange(1,40):X}"
        if k == 3: return f"({r.randrange(1,5)} * {r.randrange(1,5)})"
        if k == 4 and s.iconsts: return f"({r.choice(s.iconsts)})"
        return str(r.randrange(1, 9))
    def tyname(s, numeric=False):
        r = s.r
        if numeric: return r.choice(INTS + ["F32","F64"])
        if s.types and r.random() < 0.5: return r.choice(s.types)[0]
        p = r.choice(PRIMS)
        if p == "string" and r.random() < 0.5: p = f"string size {s.intexpr()}"
        return p
    def const(s, q, ind):
        r = s.r; nm = s.name("c"); k = r.randrange(12)
        d = s.dict_()
        if k < 4:
            v = s.intexpr(); s.iconsts.append(q + nm)
        elif k == 4: v = r.choice(["-5","-0x10","1 - 9", "123456789012345678901234567890", "0"])
        elif k == 5: v = r.choice(["1.5","-2.25e10","1e-7","0.1 + 0.2","3.0","1e400","-0.0","5e-324","1/3.0","1e23","1.0e7"])
        elif k == 6: v = '"' + r.choice(["s","a\\\"b","é😀","","x\\\\y","t\\nn"]) + '"'
        elif k == 7: v = r.choice(["true","false"])
        elif k == 8 and s.enums:
            e = r.choice(s.enums); v = f"{e[0]}.{r.choice(e[1])}"
        elif k == 9: v = "[1, 2, 3]"; d = ""
        elif k == 10: v = '{ x = 1, y = "a" }'; d = ""
        else: v = str(r.randrange(0, 5))
        s.out.append(f"{s.ann(ind)}{ind}{d}constant {nm} = {v}{s.post()}")
    def enum(s, q, ind):
        r = s.r; nm = s.name("E"); n = r.randrange(1, 7)
        cs = [f"K{i}" for i in range(n)]
        rep = r.choice(["", "", ": U8", ": I32", ": U16", ": U64"])
        body = []
        explicit = r.random() < 0.4
        for i, c in enumerate(cs):
            body.append(f"{s.ann(ind+'  ')}{ind}  {c}" + (f" = {i*3+1}" if explicit else "") + s.post())
        dflt = f" default {r.choice(cs)}" if r.random() < 0.4 else ""
        s.out.append(f"{s.ann(ind)}{ind}{s.dict_()}enum {nm}{rep} {{\n" + "\n".join(body) + f"\n{ind}}}{dflt}")
        s.enums.append((q + nm, cs)); s.types.append((q + nm, "enum"))
    def array(s, q, ind):
        r = s.r; nm = s.name("A")
        ty = s.tyname()
        fmt = ' format "v={}"' if r.random() < 0.2 else ""
        dflt = ""
        if ty in INTS and r.random() < 0.3:
            dflt = f" default {r.randrange(0,9)}"
        s.out.append(f"{s.ann(ind)}{ind}{s.dict_()}array {nm} = [{s.intexpr()}] {ty}{dflt}{fmt}{s.post()}")
        s.types.append((q + nm, "array"))
    def struct(s, q, ind):
        r = s.r; nm = s.name("S"); n = r.randrange(1, 8)
        ms = []
        names = r.sample(["x","y","z","w","Aa","BB","mem","a1","b2","c3","longername"], n)
        for m in names:
            sz = f"[{s.intexpr()}] " if r.random() < 0.2 else ""
            fmt = ' format "{}"' if r.random() < 0.2 else ""
            ms.append(f"{s.ann(ind+'  ')}{ind}  {m}: {sz}{s.tyname()}{fmt}{s.post()}")
        s.out.append(f"{s.ann(ind)}{ind}{s.dict_()}struct {nm} {{\n" + "\n".join(ms) + f"\n{ind}}}")
        s.types.append((q + nm, "struct"))
    def alias(s, q, ind):
        nm = s.name("T")
        s.out.append(f"{s.ann(ind)}{ind}{s.dict_()}type {nm} = {s.tyname()}{s.post()}")
        s.types.append((q + nm, "alias"))
    def defs(s, q, ind, n):
        r = s.r
        for _ in range(n):
            k = r.randrange(11)
            if k < 3: s.const(q, ind)
            elif k < 5: s.enum(q, ind)
            elif k < 7: s.array(q, ind)
            elif k < 9: s.struct(q, ind)
            elif k < 10: s.alias(q, ind)
            else:
                m = s.name("M")
                s.out.append(f"{ind}module {m} {{")
                s.defs(q + m + ".", ind + "  ", r.randrange(1, 4))
                s.out.append(f"{ind}}}")
    def params(s):
        r = s.r; n = r.choice([0,1,1,2,3])
        ps = []
        for i in range(n):
            ps.append(f"{s.ann('      ')}      p{i}: {s.tyname()}{s.post()}")
        return ("(\n" + "\n".join(ps) + "\n    )") if ps else "", n
    def component(s, i):
        r = s.r; nm = f"Comp{i}"
        kind = r.choice(["active","queued","passive"])
        o = [f"{s.ann()}{kind} component {nm} {{",
             "  command recv port cmdIn", "  command reg port cmdRegOut", "  command resp port cmdResponseOut",
             "  event port eventOut", "  text event port textEventOut", "  time get port timeGetOut",
             "  telemetry port tlmOut", "  param get port prmGetOut", "  param set port prmSetOut",
             "  product get port productGetOut", "  product request port productRequestOut",
             "  sync product recv port productRecvIn", "  product send port productSendOut"]
        if kind != "passive": o.append("  async input port schedIn: Svc.Sched")
        chans = []
        for j in range(r.randrange(0, s.size)):
            k = r.randrange(6)
            if k == 0:
                num = r.random() < 0.4
                ty = s.tyname(numeric=num)
                upd = r.choice(["", " update always", " update on change"])
                fmt = ' format "c {}"' if r.random() < 0.2 else ""
                lim = ""
                if num:
                    kinds = r.sample(["red","orange","yellow"], r.randrange(0,4))
                    if kinds: lim += " low { " + ", ".join(f"{k} {-i-1}" if ty[0] != "U" else f"{k} {i}" for i,k in enumerate(kinds)) + " }"
                    kinds = r.sample(["red","orange","yellow"], r.randrange(0,4))
                    if kinds: lim += " high { " + ", ".join(f"{k} {i+10}" + (".5" if ty[0]=="F" else "") for i,k in enumerate(kinds)) + " }"
                idp = f" id 0x{j*4:X}" if r.random() < 0.5 else ""
                o.append(f"{s.ann('  ')}  telemetry ch{j}: {ty}{idp}{upd}{fmt}{lim}{s.post()}")
                chans.append(f"ch{j}")
            elif k == 1:
                ps, n = s.params()
                sev = r.choice(["activity high","activity low","command","diagnostic","fatal","warning high","warning low"])
                idp = f" id 0x{j*4:X}" if r.random() < 0.5 else ""
                thr = r.choice(["", "", " throttle 3", " throttle 5 every {seconds=1, useconds=5}", " throttle 2 every {seconds=10}"])
                fmt = " ".join(["{}"] * n) + r.choice([""," é"," \\\"q\\\""])
                o.append(f"{s.ann('  ')}  event ev{j}{ps} severity {sev}{idp} format \"{fmt}\"{thr}{s.post()}")
            elif k == 2:
                ps, n = s.params()
                ck = r.choice(["sync","guarded"] + (["async"] if kind != "passive" else []))
                op = f" opcode 0x{j*4:X}" if r.random() < 0.5 else ""
                extra = ""
                if ck == "async":
                    extra = r.choice([""," priority 3"," priority 3 drop"," block"," hook", " assert"])
                o.append(f"{s.ann('  ')}  {ck} command cmd{j}{ps}{op}{extra}{s.post()}")
            elif k == 3:
                ty = s.tyname(numeric=r.random()<0.5)
                d = ""
                if ty in INTS: d = f" default {r.randrange(0,100)}"
                elif ty in ("F32","F64"): d = r.choice([" default 1.5"," default 1e-3", " default 1"])
                idp = f" id 0x{j*4:X}" if r.random() < 0.5 else ""
                ops = f" set opcode 0x{0x800+j*4:X} save opcode 0x{0x801+j*4:X}" if r.random() < 0.3 else ""
                o.append(f"{s.ann('  ')}  param prm{j}: {ty}{d}{idp}{ops}{s.post()}")
            elif k == 4:
                arr = " array" if r.random() < 0.3 else ""
                idp = f" id 0x{j*4:X}" if r.random() < 0.5 else ""
                o.append(f"{s.ann('  ')}  product record rec{j}: {s.tyname()}{arr}{idp}{s.post()}")
            else:
                idp = f" id 0x{j*4:X}" if r.random() < 0.5 else ""
                dp = f" default priority {r.randrange(0,20)}" if r.random() < 0.5 else ""
                o.append(f"{s.ann('  ')}  product container cont{j}{idp}{dp}{s.post()}")
        if not any("product record" in l for l in o) : o.append("  product record recX: U8 id 0x7F0")
        if not any("product container" in l for l in o): o.append("  product container contX id 0x7F0")
        o.append("}")
        s.out += o
        return nm, kind, chans
    def gen(s):
        r = s.r
        s.defs("", "", r.randrange(1, s.size * 2))
        comps = [s.component(i) for i in range(r.randrange(1, 4))]
        insts = []
        for i in range(r.randrange(1, 9)):
            c, kind, chans = r.choice(comps)
            nm = s.name("inst")
            q = " queue size 10" if kind != "passive" else ""
            a = " stack size 1024 priority 5" if kind == "active" else ""
            s.out.append(f"{s.ann()}instance {nm}: {c} base id 0x{(i+1)*0x10000:X}{q}{a}")
            insts.append((nm, chans))
        for t in range(r.randrange(1, 4)):
            use = r.sample(insts, r.randrange(1, len(insts)+1))
            o = [f"{s.ann()}{'deployment ' if r.random()<0.85 else ''}topology Top{t} {{"]
            for nm, _ in use: o.append(f"  instance {nm}")
            allch = [f"{nm}.{c}" for nm, chans in use for c in chans]
            for ps in range(r.choice([0,0,1,2])):
                if not allch: break
                r.shuffle(allch)
                npk = r.randrange(1, 8); used = set()
                o.append(f"{s.ann('  ')}  telemetry packets PS{ps} {{")
                ids = r.sample(range(0, 5000), npk)
                for p in range(npk):
                    mem = r.sample(allch, r.randrange(1, min(4, len(allch))+1)); used |= set(mem)
                    idp = f" id {ids[p]}" if r.random() < 0.7 else ""
                    o.append(f"{s.ann('    ')}    packet P{p}{idp} group {r.randrange(0,4)} {{\n      " + "\n      ".join(mem) + "\n    }")
                om = [c for c in allch if c not in used]
                o.append("  } omit {\n    " + "\n    ".join(om) + "\n  }")
            o.append("}")
            s.out += o
            if r.random() < 0.3:
                s.out.append(f"system Sys{t}: Top{t}")
        return "\n".join(s.out) + "\n"

if __name__ == "__main__":
    seed = int(sys.argv[1]); size = int(sys.argv[2]) if len(sys.argv) > 2 else 6
    sys.stdout.write(G(seed, size).gen())
