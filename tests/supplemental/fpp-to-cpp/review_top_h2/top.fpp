# same channel names across instances with base ids that exercise BigInt hashing (int, long, beyond long)
instance q0: N.Queued base id 0 queue size 1
instance q1: N.Queued base id 0x7FFFFFF0 queue size 1
instance q2: N.Queued base id 0x80000000 queue size 1
instance q3: N.Queued base id 0xFFFFFFF0 queue size 1
instance q4: N.Queued base id 0x100000000 queue size 1
instance q5: N.Queued base id 0x8000000000000000 queue size 1
instance q6: N.Queued base id 0xFFFFFFFFFFFFFFFFFFF0 queue size 1
instance q7: N.Queued base id 1000 queue size 1
deployment topology Huge {
  instance q0
  instance q1
  instance q2
  instance q3
  instance q4
  instance q5
  instance q6
  instance q7
  telemetry packets P {
    packet A group 1 { q7.T1, q6.T1, q5.T1, q4.T1, q3.T1, q2.T1, q1.T1, q0.T1 }
    packet B group 1 { q0.T2, q1.T2, q2.T2, q3.T2, q4.T2, q5.T2, q6.T2, q7.T2, q7.T3, q6.T3, q5.T3, q4.T3, q3.T3, q2.T3, q1.T3, q0.T3 }
    packet C group 1 { q0.T4, q1.T4, q2.T4, q3.T4, q4.T4, q5.T4, q6.T4, q7.T4, q7.T5, q6.T5, q5.T5, q4.T5, q3.T5, q2.T5, q1.T5, q0.T5 }
    packet D group 1 { q0.T6, q1.T6, q2.T6, q3.T6, q4.T6, q5.T6, q6.T6, q7.T6 }
  }
}
