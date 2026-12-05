enum En { A }
array Ar = [2] U8
struct St { x: U8 }
type Ab
passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E1(a: U8, f: F32, s: string, e: En, b: bool) severity activity high format "{d} {.3f} {} {} {}"
  event E2(a: I64, f: F64) severity activity high format "{x} {e} {{ }}"
  event E3(a: U8, f: F64) severity activity high format "{c} {g}"
  event E4(a: U8, f: F64) severity activity high format "{o} {.10e}"
  event E5(a: Ar, f: St) severity activity high format "{} {}"
}
