#!/usr/bin/env python3
"""Ordering sweep: N definitions of every kind, N channels/events/commands/params/records/containers, N packets, N instances."""
import sys
n = int(sys.argv[1]); o = []
def isp(x): return x > 1 and all(x % d for d in range(2, int(x ** 0.5) + 1))
p = max(n + 7, 37)
while not isp(p) or p in (7919, 104729): p += 1
for i in range(n):
    k = i % 5
    o.append(f"dictionary constant K{i} = {[str(i), f'{i}.5', 'true', f'\"s{i}\"', f'E{i % max(1, n)}.A'][k]}")
    o.append(f"dictionary enum DE{i} {{ A, B }}") if i % 2 else o.append(f"enum E{i}: U{[8,16,32,64][i%4]} {{ A = {i}, B = {i+1} }} default B")
    if i % 2: o.append(f"enum E{i} {{ A }}")
    o.append(f"array Ar{i} = [{1 + i % 3}] {['U8','E'+str(i),'St'+str(i),'string size 4','Al'+str(i)][k]}")
    o.append(f"struct St{i} {{ " + ", ".join(f"m{j}: {['U32','F32','bool','E'+str(i)][j % 4]}" for j in range(1 + i % 7)) + " }")
    o.append(f"type Al{i} = {['U16','St'+str(i),'E'+str(i),'F64','string'][k]}")
o.append("active component C {")
o.append("""  async input port schedIn: Svc.Sched
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut""")
for i in range(n):
    o.append(f"  async command Cm{i}(a: Ar{i}) opcode {(i * 7919 + 1) % p * 3 + 1000}")
    o.append(f"  event Ev{i}(a: Al{i}) severity activity high id {(i * 104729 + 2) % p} format \"{{}}\"")
    o.append(f"  telemetry Ch{i}: St{i} id {(i * 31 + 3) % p}")
    o.append(f"  param Pr{i}: E{i} id {(i * 17 + 4) % p} set opcode {100000 + 2 * ((i * 13 + 5) % p)} save opcode {100001 + 2 * ((i * 13 + 5) % p)}")
    o.append(f"  product record Re{i}: Ar{i} id {(i * 5 + 1) % p}")
    o.append(f"  product container Co{i} id {(i * 3 + 2) % p}")
o.append("}")
ni = 1 + n // 25
for j in range(ni):
    o.append(f"instance c{j}: C base id {hex(0x100000 * (ni - j))} queue size 10 stack size 1024 priority 1")
o.append("deployment topology T {")
for j in range(ni): o.append(f"  instance c{j}")
for s in range(1 + n // 60):
    o.append(f"  telemetry packets PS{s} {{")
    for i in range(n):
        if (i + s) % 4 == 3: continue
        o.append(f"    packet Pk{i} id {(i * 11 + 6) % p} group {i % 5} {{ c{i % ni}.Ch{i}" + (f", c0.Ch{(i * 3) % n}" if i % 3 == 0 else "") + " }")
    o.append("  } omit {")
    seen = set()
    for j in range(ni):
        for i in range(n):
            used = any((i2 % ni == j and i2 == i) or (j == 0 and i2 % 3 == 0 and (i2 * 3) % n == i) for i2 in range(n) if (i2 + s) % 4 != 3)
            if not used: o.append(f"    c{j}.Ch{i}")
    o.append("  }")
o.append("}")
print("\n".join(o))
