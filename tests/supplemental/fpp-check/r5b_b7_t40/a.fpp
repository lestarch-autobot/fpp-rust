module template T(type X, constant a: X) { constant c: X = a
 struct S { m: X } default { m = a } }
module M { expand T(type U8, constant 300) }
module N { expand T(type string, constant 300) }
