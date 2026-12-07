# valid: containers and records with these names and explicit ids in reverse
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
  product get port productGetOut
  product send port productSendOut
  product record rxAaAaAa: U32 id 17
  product container dxAaAaAa id 17 default priority 0
  product record rq4_long_name_for_ordering: U32 id 16
  product container dq4_long_name_for_ordering id 16 default priority 1
  product record rq6_long_name_for_ordering: U32 id 15
  product container dq6_long_name_for_ordering id 15 default priority 2
  product record rq7_long_name_for_ordering: U32 id 14
  product container dq7_long_name_for_ordering id 14 default priority 3
  product record rq3_long_name_for_ordering: U32 id 13
  product container dq3_long_name_for_ordering id 13 default priority 4
  product record rxBBAaAa: U32 id 12
  product container dxBBAaAa id 12 default priority 5
  product record rxBBAaBB: U32 id 11
  product container dxBBAaBB id 11 default priority 6
  product record rq5_long_name_for_ordering: U32 id 10
  product container dq5_long_name_for_ordering id 10 default priority 7
  product record rxBBBBAa: U32 id 9
  product container dxBBBBAa id 9 default priority 8
  product record rxBBBBBB: U32 id 8
  product container dxBBBBBB id 8 default priority 9
  product record rq2_long_name_for_ordering: U32 id 7
  product container dq2_long_name_for_ordering id 7 default priority 10
  product record rq0_long_name_for_ordering: U32 id 6
  product container dq0_long_name_for_ordering id 6 default priority 11
  product record rq1_long_name_for_ordering: U32 id 5
  product container dq1_long_name_for_ordering id 5 default priority 12
  product record rq8_long_name_for_ordering: U32 id 4
  product container dq8_long_name_for_ordering id 4 default priority 13
  product record rxAaAaBB: U32 id 3
  product container dxAaAaBB id 3 default priority 14
  product record rxAaBBBB: U32 id 2
  product container dxAaBBBB id 2 default priority 15
  product record rxAaBBAa: U32 id 1
  product container dxAaBBAa id 1 default priority 16
}
instance c: C base id 0x100
topology T {
  instance c
}
