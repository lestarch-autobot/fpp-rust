array Arr = [2] U32
type AArr = Arr
struct St { a: AArr }
constant c = { a = 1 }
passive component K {
  param get port prmGetOut
  param set port prmSetOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param Xb: St default { a = 1 }
}
