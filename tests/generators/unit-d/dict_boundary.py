#!/usr/bin/env python3
"""A model whose dictionary has a chosen length, for the limits of the
string that the reference prints a dictionary into.

    dict_boundary.py <elements> <name length> <constant length> [unicode]

The dictionary holds an array of <elements> structs with one member whose
name has <name length> characters, and a string constant of <constant
length> characters, the first of them outside of Latin-1 with `unicode`.
The model is short; the dictionary has about <elements> * <name length>
characters.
"""
import sys

elements, name_length, constant_length = (int(arg) for arg in sys.argv[1:4])
first = "日" if len(sys.argv) > 4 else ""
print(f"""struct S {{ {"m" * name_length}: U8 }}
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
