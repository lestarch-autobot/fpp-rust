port P(ref a: U32, b: string) -> U32
interface I { sync input port p: P; import J }
interface J { }
topology T { import U; instance M.i; port x = M.i.p
  command connections instance M.i; health connections instance M.i { M.i }
  telemetry packets P { packet A id 1 group 2 { M.i.t } } omit { M.i.t }
}
topology U {}
dictionary constant dc = 1
