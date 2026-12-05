struct S {
  mpp: bool
  mt1: E
  mgg: string
  mz: U8
  mAaBB: U8
  mEcho9: U32
  mc: F32
  mBBBB: E
  malpha: E
}
enum E { eXx = 0, err = 1, eLL = 2, egg = 3, eq = 4, eCc = 5, eBBBB = 6, ealpha = 7, eAa = 8 }
dictionary constant Kq = true
dictionary constant Kuu = 9.0
dictionary constant KBB = 10.5
dictionary struct DS { dAaBB: U8, drr: U8, df_x: U8, dt1: U8, dalpha: U8, dBBBB: U8, dj0: U8, dSs: U8, dww: U8 }
constant CS = { st1 = 0, sCc = 1, smm = 2, sAa = 3, sBB = 4, sff = 5, sj0 = 6, sn = 7, soO = 8 }
instance instSs: Q base id 2000
instance instLL: C base id 5000 queue size 10 stack size 100 priority 1
instance instBB: Q base id 6000
instance instuu: C base id 7000 queue size 10 stack size 100 priority 1
instance instalpha: Q base id 8000
topology Sub2 {
  instance instLL
  instance instBB
  instance instalpha
  instance instww
}
