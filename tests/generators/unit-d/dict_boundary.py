#!/usr/bin/env python3
"""A model whose dictionary has a chosen length, for the limits of the
string that the reference prints a dictionary into.

    dict_boundary.py <elements> <length> <constant length> [unicode|utf16]

The dictionary holds an array of <elements> structs and a string constant
of <constant length> characters, which it prints after the array.

- No fourth argument: the struct has one member whose name has <length>
  characters. The dictionary is Latin-1.
- `unicode`: the same, and the first character of the constant is outside
  of Latin-1: the string of the reference changes to UTF-16 at its end.
- `utf16`: the struct has a string member whose default value has <length>
  characters after a first one outside of Latin-1: the string of the
  reference is UTF-16 from the first element on.

The model is short; the dictionary has about <elements> * <length>
characters.
"""
import sys

elements, length, constant_length = (int(arg) for arg in sys.argv[1:4])
mode = sys.argv[4] if len(sys.argv) > 4 else ""
first = "日" if mode == "unicode" else ""
if mode == "utf16":
    struct = f'struct S {{ m: string size 20000 }} default {{ m = "日{"x" * length}" }}'
else:
    struct = f'struct S {{ {"m" * length}: U8 }}'
print(f"""{struct}
array A = [{elements}] S
dictionary constant K = "{first + "x" * constant_length}"
passive component C {{
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry T: A
}}
instance c: C base id 0x100
deployment topology T {{ instance c }}""")
