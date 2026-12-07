dictionary constant KXa0 = 0
enum Eb0 { cc90, cZ99c01 }
struct SYY0 { m9ZqZZ00: F32, m09X01: string }
array A_9Z90 = [4] Eb0
type T0Z_0 = SYY0
dictionary constant K00Zq901 = true
enum EZ1 { ccqY0 }
struct SXqaqc1 { mY990: [3] U16, mqq_YX1: EZ1 }
array A9Yaa1 = [5] SXqaqc1
type T9c9c1 = U32
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  product send port productSendOut
  sync product recv port productRecvIn
  sync command Cb9cYXX0(a: A9Yaa1) opcode 44756
  event Ev_0(a: A9Yaa1) severity activity low id 1104 format "{}"
  telemetry TlaaZZcX0: A9Yaa1 id 97621
  product record Rabbbaa0: A9Yaa1 id 7702
  product container CoaZYccc0 id 85579
  param Pa_qaX0: U32 id 35796 set opcode 200000 save opcode 200001
  sync command Ca1(a: A_9Z90) opcode 95152
  event EvqbY1(a: A_9Z90) severity activity low id 25088 format "{}"
  telemetry Tl0aY1: A_9Z90 id 13915
  product record R9qaY1: A_9Z90 id 75290
  product container Coqc0X1 id 6411
  param PZ1: U32 id 77556 set opcode 200002 save opcode 200003
}
instance ia0: C base id 1994000000
instance ic9q_1: C base id 2108400000
deployment topology T {
  instance ia0
  instance ic9q_1
  telemetry packets PScZY0 {
    packet Pkcc0 id 4398 group 1 { ia0.Tl0aY1
 ic9q_1.TlaaZZcX0
 }
  } omit { ia0.TlaaZZcX0
 ic9q_1.Tl0aY1
 }
  telemetry packets PSX9aX1 {
  } omit { ia0.TlaaZZcX0
 ia0.Tl0aY1
 ic9q_1.TlaaZZcX0
 ic9q_1.Tl0aY1
 }
}
