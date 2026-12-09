module template T(constant a: string) { type S = string size a }
module M { expand T(constant "x") }
