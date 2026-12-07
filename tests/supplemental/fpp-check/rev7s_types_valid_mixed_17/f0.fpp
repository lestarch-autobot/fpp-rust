# valid: struct with these members, enum with these constants, arrays; all used by a component with records, containers, ports
enum E {
  xAaAaAa
  q4_long_name_for_ordering
  q6_long_name_for_ordering
  q7_long_name_for_ordering
  q3_long_name_for_ordering
  xBBAaAa
  xBBAaBB
  q5_long_name_for_ordering
  xBBBBAa
  xBBBBBB
  q2_long_name_for_ordering
  q0_long_name_for_ordering
  q1_long_name_for_ordering
  q8_long_name_for_ordering
  xAaAaBB
  xAaBBBB
  xAaBBAa
}
array A = [3] U8
struct S {
  xAaAaAa: U32
  q4_long_name_for_ordering: F64
  q6_long_name_for_ordering: string size 8
  q7_long_name_for_ordering: bool
  q3_long_name_for_ordering: E
  xBBAaAa: A
  xBBAaBB: U32
  q5_long_name_for_ordering: F64
  xBBBBAa: string size 8
  xBBBBBB: bool
  q2_long_name_for_ordering: E
  q0_long_name_for_ordering: A
  q1_long_name_for_ordering: U32
  q8_long_name_for_ordering: F64
  xAaAaBB: string size 8
  xAaBBBB: bool
  xAaBBAa: E
}
type TxAaAaAa = U32
type Tq4_long_name_for_ordering = S
type Tq6_long_name_for_ordering = E
type Tq7_long_name_for_ordering = A
type Tq3_long_name_for_ordering = U32
type TxBBAaAa = S
type TxBBAaBB = E
type Tq5_long_name_for_ordering = A
type TxBBBBAa = U32
type TxBBBBBB = S
type Tq2_long_name_for_ordering = E
type Tq0_long_name_for_ordering = A
type Tq1_long_name_for_ordering = U32
type Tq8_long_name_for_ordering = S
type TxAaAaBB = E
type TxAaBBBB = A
type TxAaBBAa = U32
constant kxAaAaAa = { xAaAaAa = 0, q4_long_name_for_ordering = 1, q6_long_name_for_ordering = 2, q7_long_name_for_ordering = 3, q3_long_name_for_ordering = 4, xBBAaAa = 5, xBBAaBB = 6, q5_long_name_for_ordering = 7, xBBBBAa = 8, xBBBBBB = 9, q2_long_name_for_ordering = 10, q0_long_name_for_ordering = 11, q1_long_name_for_ordering = 12, q8_long_name_for_ordering = 13, xAaAaBB = 14, xAaBBBB = 15, xAaBBAa = 16 }
constant kq4_long_name_for_ordering = { xAaAaAa = 0, q4_long_name_for_ordering = 1, q6_long_name_for_ordering = 2, q7_long_name_for_ordering = 3, q3_long_name_for_ordering = 4, xBBAaAa = 5, xBBAaBB = 6, q5_long_name_for_ordering = 7, xBBBBAa = 8, xBBBBBB = 9, q2_long_name_for_ordering = 10, q0_long_name_for_ordering = 11, q1_long_name_for_ordering = 12, q8_long_name_for_ordering = 13, xAaAaBB = 14, xAaBBBB = 15, xAaBBAa = 16 }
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
  telemetry cxAaAaAa: TxAaAaAa
  event exAaAaAa(a: TxAaAaAa) severity activity low format "{}"
  sync command kxAaAaAa(a: TxAaAaAa)
  param pxAaAaAa: TxAaAaAa
  telemetry cq4_long_name_for_ordering: Tq4_long_name_for_ordering
  event eq4_long_name_for_ordering(a: Tq4_long_name_for_ordering) severity activity low format "{}"
  sync command kq4_long_name_for_ordering(a: Tq4_long_name_for_ordering)
  param pq4_long_name_for_ordering: Tq4_long_name_for_ordering
  telemetry cq6_long_name_for_ordering: Tq6_long_name_for_ordering
  event eq6_long_name_for_ordering(a: Tq6_long_name_for_ordering) severity activity low format "{}"
  sync command kq6_long_name_for_ordering(a: Tq6_long_name_for_ordering)
  param pq6_long_name_for_ordering: Tq6_long_name_for_ordering
  telemetry cq7_long_name_for_ordering: Tq7_long_name_for_ordering
  event eq7_long_name_for_ordering(a: Tq7_long_name_for_ordering) severity activity low format "{}"
  sync command kq7_long_name_for_ordering(a: Tq7_long_name_for_ordering)
  param pq7_long_name_for_ordering: Tq7_long_name_for_ordering
  telemetry cq3_long_name_for_ordering: Tq3_long_name_for_ordering
  event eq3_long_name_for_ordering(a: Tq3_long_name_for_ordering) severity activity low format "{}"
  sync command kq3_long_name_for_ordering(a: Tq3_long_name_for_ordering)
  param pq3_long_name_for_ordering: Tq3_long_name_for_ordering
  telemetry cxBBAaAa: TxBBAaAa
  event exBBAaAa(a: TxBBAaAa) severity activity low format "{}"
  sync command kxBBAaAa(a: TxBBAaAa)
  param pxBBAaAa: TxBBAaAa
  telemetry cxBBAaBB: TxBBAaBB
  event exBBAaBB(a: TxBBAaBB) severity activity low format "{}"
  sync command kxBBAaBB(a: TxBBAaBB)
  param pxBBAaBB: TxBBAaBB
  telemetry cq5_long_name_for_ordering: Tq5_long_name_for_ordering
  event eq5_long_name_for_ordering(a: Tq5_long_name_for_ordering) severity activity low format "{}"
  sync command kq5_long_name_for_ordering(a: Tq5_long_name_for_ordering)
  param pq5_long_name_for_ordering: Tq5_long_name_for_ordering
  telemetry cxBBBBAa: TxBBBBAa
  event exBBBBAa(a: TxBBBBAa) severity activity low format "{}"
  sync command kxBBBBAa(a: TxBBBBAa)
  param pxBBBBAa: TxBBBBAa
  telemetry cxBBBBBB: TxBBBBBB
  event exBBBBBB(a: TxBBBBBB) severity activity low format "{}"
  sync command kxBBBBBB(a: TxBBBBBB)
  param pxBBBBBB: TxBBBBBB
  telemetry cq2_long_name_for_ordering: Tq2_long_name_for_ordering
  event eq2_long_name_for_ordering(a: Tq2_long_name_for_ordering) severity activity low format "{}"
  sync command kq2_long_name_for_ordering(a: Tq2_long_name_for_ordering)
  param pq2_long_name_for_ordering: Tq2_long_name_for_ordering
  telemetry cq0_long_name_for_ordering: Tq0_long_name_for_ordering
  event eq0_long_name_for_ordering(a: Tq0_long_name_for_ordering) severity activity low format "{}"
  sync command kq0_long_name_for_ordering(a: Tq0_long_name_for_ordering)
  param pq0_long_name_for_ordering: Tq0_long_name_for_ordering
  telemetry cq1_long_name_for_ordering: Tq1_long_name_for_ordering
  event eq1_long_name_for_ordering(a: Tq1_long_name_for_ordering) severity activity low format "{}"
  sync command kq1_long_name_for_ordering(a: Tq1_long_name_for_ordering)
  param pq1_long_name_for_ordering: Tq1_long_name_for_ordering
  telemetry cq8_long_name_for_ordering: Tq8_long_name_for_ordering
  event eq8_long_name_for_ordering(a: Tq8_long_name_for_ordering) severity activity low format "{}"
  sync command kq8_long_name_for_ordering(a: Tq8_long_name_for_ordering)
  param pq8_long_name_for_ordering: Tq8_long_name_for_ordering
  telemetry cxAaAaBB: TxAaAaBB
  event exAaAaBB(a: TxAaAaBB) severity activity low format "{}"
  sync command kxAaAaBB(a: TxAaAaBB)
  param pxAaAaBB: TxAaAaBB
  telemetry cxAaBBBB: TxAaBBBB
  event exAaBBBB(a: TxAaBBBB) severity activity low format "{}"
  sync command kxAaBBBB(a: TxAaBBBB)
  param pxAaBBBB: TxAaBBBB
  telemetry cxAaBBAa: TxAaBBAa
  event exAaBBAa(a: TxAaBBAa) severity activity low format "{}"
  sync command kxAaBBAa(a: TxAaBBAa)
  param pxAaBBAa: TxAaBBAa
  product get port productGetOut
  product send port productSendOut
  product record rxAaAaAa: TxAaAaAa
  product container dxAaAaAa
  product record rq4_long_name_for_ordering: Tq4_long_name_for_ordering
  product container dq4_long_name_for_ordering
  product record rq6_long_name_for_ordering: Tq6_long_name_for_ordering
  product container dq6_long_name_for_ordering
  product record rq7_long_name_for_ordering: Tq7_long_name_for_ordering
  product container dq7_long_name_for_ordering
  product record rq3_long_name_for_ordering: Tq3_long_name_for_ordering
  product container dq3_long_name_for_ordering
  product record rxBBAaAa: TxBBAaAa
  product container dxBBAaAa
  product record rxBBAaBB: TxBBAaBB
  product container dxBBAaBB
  product record rq5_long_name_for_ordering: Tq5_long_name_for_ordering
  product container dq5_long_name_for_ordering
  product record rxBBBBAa: TxBBBBAa
  product container dxBBBBAa
  product record rxBBBBBB: TxBBBBBB
  product container dxBBBBBB
  product record rq2_long_name_for_ordering: Tq2_long_name_for_ordering
  product container dq2_long_name_for_ordering
  product record rq0_long_name_for_ordering: Tq0_long_name_for_ordering
  product container dq0_long_name_for_ordering
  product record rq1_long_name_for_ordering: Tq1_long_name_for_ordering
  product container dq1_long_name_for_ordering
  product record rq8_long_name_for_ordering: Tq8_long_name_for_ordering
  product container dq8_long_name_for_ordering
  product record rxAaAaBB: TxAaAaBB
  product container dxAaAaBB
  product record rxAaBBBB: TxAaBBBB
  product container dxAaBBBB
  product record rxAaBBAa: TxAaBBAa
  product container dxAaBBAa
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      c.cxAaBBAa
      c.cxAaBBBB
      c.cxAaAaBB
      c.cq8_long_name_for_ordering
      c.cq1_long_name_for_ordering
      c.cq0_long_name_for_ordering
      c.cq2_long_name_for_ordering
      c.cxBBBBBB
      c.cxBBBBAa
      c.cq5_long_name_for_ordering
      c.cxBBAaBB
      c.cxBBAaAa
      c.cq3_long_name_for_ordering
      c.cq7_long_name_for_ordering
      c.cq6_long_name_for_ordering
      c.cq4_long_name_for_ordering
      c.cxAaAaAa
    }
  }
}
