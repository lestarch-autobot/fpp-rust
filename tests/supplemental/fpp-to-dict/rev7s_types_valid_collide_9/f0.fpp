# valid: struct with these members, enum with these constants, arrays; all used by a component with records, containers, ports
enum E {
  xAaAaAaAa
  xAaAaAaBB
  xAaAaBBAa
  xAaAaBBBB
  xAaBBAaAa
  xAaBBAaBB
  xAaBBBBAa
  xAaBBBBBB
  xBBAaAaAa
}
array A = [3] U8
struct S {
  xAaAaAaAa: U32
  xAaAaAaBB: F64
  xAaAaBBAa: string size 8
  xAaAaBBBB: bool
  xAaBBAaAa: E
  xAaBBAaBB: A
  xAaBBBBAa: U32
  xAaBBBBBB: F64
  xBBAaAaAa: string size 8
}
type TxAaAaAaAa = U32
type TxAaAaAaBB = S
type TxAaAaBBAa = E
type TxAaAaBBBB = A
type TxAaBBAaAa = U32
type TxAaBBAaBB = S
type TxAaBBBBAa = E
type TxAaBBBBBB = A
type TxBBAaAaAa = U32
constant kxAaAaAaAa = { xAaAaAaAa = 0, xAaAaAaBB = 1, xAaAaBBAa = 2, xAaAaBBBB = 3, xAaBBAaAa = 4, xAaBBAaBB = 5, xAaBBBBAa = 6, xAaBBBBBB = 7, xBBAaAaAa = 8 }
constant kxAaAaAaBB = { xAaAaAaAa = 0, xAaAaAaBB = 1, xAaAaBBAa = 2, xAaAaBBBB = 3, xAaBBAaAa = 4, xAaBBAaBB = 5, xAaBBBBAa = 6, xAaBBBBBB = 7, xBBAaAaAa = 8 }
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry cxAaAaAaAa: TxAaAaAaAa
  event exAaAaAaAa(a: TxAaAaAaAa) severity activity low format "{}"
  sync command kxAaAaAaAa(a: TxAaAaAaAa)
  param pxAaAaAaAa: TxAaAaAaAa
  telemetry cxAaAaAaBB: TxAaAaAaBB
  event exAaAaAaBB(a: TxAaAaAaBB) severity activity low format "{}"
  sync command kxAaAaAaBB(a: TxAaAaAaBB)
  param pxAaAaAaBB: TxAaAaAaBB
  telemetry cxAaAaBBAa: TxAaAaBBAa
  event exAaAaBBAa(a: TxAaAaBBAa) severity activity low format "{}"
  sync command kxAaAaBBAa(a: TxAaAaBBAa)
  param pxAaAaBBAa: TxAaAaBBAa
  telemetry cxAaAaBBBB: TxAaAaBBBB
  event exAaAaBBBB(a: TxAaAaBBBB) severity activity low format "{}"
  sync command kxAaAaBBBB(a: TxAaAaBBBB)
  param pxAaAaBBBB: TxAaAaBBBB
  telemetry cxAaBBAaAa: TxAaBBAaAa
  event exAaBBAaAa(a: TxAaBBAaAa) severity activity low format "{}"
  sync command kxAaBBAaAa(a: TxAaBBAaAa)
  param pxAaBBAaAa: TxAaBBAaAa
  telemetry cxAaBBAaBB: TxAaBBAaBB
  event exAaBBAaBB(a: TxAaBBAaBB) severity activity low format "{}"
  sync command kxAaBBAaBB(a: TxAaBBAaBB)
  param pxAaBBAaBB: TxAaBBAaBB
  telemetry cxAaBBBBAa: TxAaBBBBAa
  event exAaBBBBAa(a: TxAaBBBBAa) severity activity low format "{}"
  sync command kxAaBBBBAa(a: TxAaBBBBAa)
  param pxAaBBBBAa: TxAaBBBBAa
  telemetry cxAaBBBBBB: TxAaBBBBBB
  event exAaBBBBBB(a: TxAaBBBBBB) severity activity low format "{}"
  sync command kxAaBBBBBB(a: TxAaBBBBBB)
  param pxAaBBBBBB: TxAaBBBBBB
  telemetry cxBBAaAaAa: TxBBAaAaAa
  event exBBAaAaAa(a: TxBBAaAaAa) severity activity low format "{}"
  sync command kxBBAaAaAa(a: TxBBAaAaAa)
  param pxBBAaAaAa: TxBBAaAaAa
  product get port productGetOut
  product send port productSendOut
  product record rxAaAaAaAa: TxAaAaAaAa
  product container dxAaAaAaAa
  product record rxAaAaAaBB: TxAaAaAaBB
  product container dxAaAaAaBB
  product record rxAaAaBBAa: TxAaAaBBAa
  product container dxAaAaBBAa
  product record rxAaAaBBBB: TxAaAaBBBB
  product container dxAaAaBBBB
  product record rxAaBBAaAa: TxAaBBAaAa
  product container dxAaBBAaAa
  product record rxAaBBAaBB: TxAaBBAaBB
  product container dxAaBBAaBB
  product record rxAaBBBBAa: TxAaBBBBAa
  product container dxAaBBBBAa
  product record rxAaBBBBBB: TxAaBBBBBB
  product container dxAaBBBBBB
  product record rxBBAaAaAa: TxBBAaAaAa
  product container dxBBAaAaAa
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      c.cxBBAaAaAa
      c.cxAaBBBBBB
      c.cxAaBBBBAa
      c.cxAaBBAaBB
      c.cxAaBBAaAa
      c.cxAaAaBBBB
      c.cxAaAaBBAa
      c.cxAaAaAaBB
      c.cxAaAaAaAa
    }
  }
}
