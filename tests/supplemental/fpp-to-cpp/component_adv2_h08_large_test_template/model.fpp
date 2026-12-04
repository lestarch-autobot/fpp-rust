port P(a: U32)
port R -> U32
active component Big {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  async input port a0: [1] P priority 0 assert
  sync input port s0: R
  guarded input port g0: P
  output port o0: [1] R
  async command C0(a: U8, s: string size 1)
  event E0(a: I8) severity activity high format "{}"
  telemetry T0: F32
  param P0: U32 default 0
  internal port i0(a: U8)
  async input port a1: [2] P priority 1 block
  sync input port s1: R
  guarded input port g1: P
  output port o1: [2] R
  sync command C1(a: U16, s: string size 2)
  event E1(a: I16) severity warning low format "{}" throttle 2
  telemetry T1: F64
  param P1: U32 default 1
  internal port i1(a: U8)
  async input port a2: [3] P priority 2 drop
  sync input port s2: R
  guarded input port g2: P
  output port o2: [3] R
  guarded command C2(a: U32, s: string size 3)
  event E2(a: I32) severity diagnostic format "{}"
  telemetry T2: F32
  param P2: U32 default 2
  internal port i2(a: U8)
  async input port a3: [4] P priority 3 hook
  sync input port s3: R
  guarded input port g3: P
  output port o3: [1] R
  async command C3(a: U64, s: string size 4)
  event E3(a: I64) severity command format "{}" throttle 4
  telemetry T3: F64
  param P3: U32 default 3
  internal port i3(a: U8)
  async input port a4: [1] P priority 4 assert
  sync input port s4: R
  guarded input port g4: P
  output port o4: [2] R
  sync command C4(a: U8, s: string size 5)
  event E4(a: I8) severity activity high format "{}"
  telemetry T4: F32
  param P4: U32 default 4
  internal port i4(a: U8)
  async input port a5: [2] P priority 5 block
  sync input port s5: R
  guarded input port g5: P
  output port o5: [3] R
  guarded command C5(a: U16, s: string size 6)
  event E5(a: I16) severity warning low format "{}" throttle 6
  telemetry T5: F64
  param P5: U32 default 5
  internal port i5(a: U8)
  async input port a6: [3] P priority 6 drop
  sync input port s6: R
  guarded input port g6: P
  output port o6: [1] R
  async command C6(a: U32, s: string size 7)
  event E6(a: I32) severity diagnostic format "{}"
  telemetry T6: F32
  param P6: U32 default 6
  internal port i6(a: U8)
  async input port a7: [4] P priority 7 hook
  sync input port s7: R
  guarded input port g7: P
  output port o7: [2] R
  sync command C7(a: U64, s: string size 8)
  event E7(a: I64) severity command format "{}" throttle 8
  telemetry T7: F64
  param P7: U32 default 7
  internal port i7(a: U8)
  async input port a8: [1] P priority 8 assert
  sync input port s8: R
  guarded input port g8: P
  output port o8: [3] R
  guarded command C8(a: U8, s: string size 9)
  event E8(a: I8) severity activity high format "{}"
  telemetry T8: F32
  param P8: U32 default 8
  internal port i8(a: U8)
  async input port a9: [2] P priority 9 block
  sync input port s9: R
  guarded input port g9: P
  output port o9: [1] R
  async command C9(a: U16, s: string size 10)
  event E9(a: I16) severity warning low format "{}" throttle 10
  telemetry T9: F64
  param P9: U32 default 9
  internal port i9(a: U8)
  async input port a10: [3] P priority 10 drop
  sync input port s10: R
  guarded input port g10: P
  output port o10: [2] R
  sync command C10(a: U32, s: string size 11)
  event E10(a: I32) severity diagnostic format "{}"
  telemetry T10: F32
  param P10: U32 default 10
  internal port i10(a: U8)
  async input port a11: [4] P priority 11 hook
  sync input port s11: R
  guarded input port g11: P
  output port o11: [3] R
  guarded command C11(a: U64, s: string size 12)
  event E11(a: I64) severity command format "{}" throttle 12
  telemetry T11: F64
  param P11: U32 default 11
  internal port i11(a: U8)
  async input port a12: [1] P priority 12 assert
  sync input port s12: R
  guarded input port g12: P
  output port o12: [1] R
  async command C12(a: U8, s: string size 13)
  event E12(a: I8) severity activity high format "{}"
  telemetry T12: F32
  param P12: U32 default 12
  internal port i12(a: U8)
  async input port a13: [2] P priority 13 block
  sync input port s13: R
  guarded input port g13: P
  output port o13: [2] R
  sync command C13(a: U16, s: string size 14)
  event E13(a: I16) severity warning low format "{}" throttle 14
  telemetry T13: F64
  param P13: U32 default 13
  internal port i13(a: U8)
  async input port a14: [3] P priority 14 drop
  sync input port s14: R
  guarded input port g14: P
  output port o14: [3] R
  guarded command C14(a: U32, s: string size 15)
  event E14(a: I32) severity diagnostic format "{}"
  telemetry T14: F32
  param P14: U32 default 14
  internal port i14(a: U8)
  async input port a15: [4] P priority 15 hook
  sync input port s15: R
  guarded input port g15: P
  output port o15: [1] R
  async command C15(a: U64, s: string size 16)
  event E15(a: I64) severity command format "{}" throttle 16
  telemetry T15: F64
  param P15: U32 default 15
  internal port i15(a: U8)
  async input port a16: [1] P priority 16 assert
  sync input port s16: R
  guarded input port g16: P
  output port o16: [2] R
  sync command C16(a: U8, s: string size 17)
  event E16(a: I8) severity activity high format "{}"
  telemetry T16: F32
  param P16: U32 default 16
  internal port i16(a: U8)
  async input port a17: [2] P priority 17 block
  sync input port s17: R
  guarded input port g17: P
  output port o17: [3] R
  guarded command C17(a: U16, s: string size 18)
  event E17(a: I16) severity warning low format "{}" throttle 18
  telemetry T17: F64
  param P17: U32 default 17
  internal port i17(a: U8)
  async input port a18: [3] P priority 18 drop
  sync input port s18: R
  guarded input port g18: P
  output port o18: [1] R
  async command C18(a: U32, s: string size 19)
  event E18(a: I32) severity diagnostic format "{}"
  telemetry T18: F32
  param P18: U32 default 18
  internal port i18(a: U8)
  async input port a19: [4] P priority 19 hook
  sync input port s19: R
  guarded input port g19: P
  output port o19: [2] R
  sync command C19(a: U64, s: string size 20)
  event E19(a: I64) severity command format "{}" throttle 20
  telemetry T19: F64
  param P19: U32 default 19
  internal port i19(a: U8)
  async input port a20: [1] P priority 20 assert
  sync input port s20: R
  guarded input port g20: P
  output port o20: [3] R
  guarded command C20(a: U8, s: string size 21)
  event E20(a: I8) severity activity high format "{}"
  telemetry T20: F32
  param P20: U32 default 20
  internal port i20(a: U8)
  async input port a21: [2] P priority 21 block
  sync input port s21: R
  guarded input port g21: P
  output port o21: [1] R
  async command C21(a: U16, s: string size 22)
  event E21(a: I16) severity warning low format "{}" throttle 22
  telemetry T21: F64
  param P21: U32 default 21
  internal port i21(a: U8)
  async input port a22: [3] P priority 22 drop
  sync input port s22: R
  guarded input port g22: P
  output port o22: [2] R
  sync command C22(a: U32, s: string size 23)
  event E22(a: I32) severity diagnostic format "{}"
  telemetry T22: F32
  param P22: U32 default 22
  internal port i22(a: U8)
  async input port a23: [4] P priority 23 hook
  sync input port s23: R
  guarded input port g23: P
  output port o23: [3] R
  guarded command C23(a: U64, s: string size 24)
  event E23(a: I64) severity command format "{}" throttle 24
  telemetry T23: F64
  param P23: U32 default 23
  internal port i23(a: U8)
  async input port a24: [1] P priority 24 assert
  sync input port s24: R
  guarded input port g24: P
  output port o24: [1] R
  async command C24(a: U8, s: string size 25)
  event E24(a: I8) severity activity high format "{}"
  telemetry T24: F32
  param P24: U32 default 24
  internal port i24(a: U8)
  async input port a25: [2] P priority 25 block
  sync input port s25: R
  guarded input port g25: P
  output port o25: [2] R
  sync command C25(a: U16, s: string size 26)
  event E25(a: I16) severity warning low format "{}" throttle 26
  telemetry T25: F64
  param P25: U32 default 25
  internal port i25(a: U8)
  async input port a26: [3] P priority 26 drop
  sync input port s26: R
  guarded input port g26: P
  output port o26: [3] R
  guarded command C26(a: U32, s: string size 27)
  event E26(a: I32) severity diagnostic format "{}"
  telemetry T26: F32
  param P26: U32 default 26
  internal port i26(a: U8)
  async input port a27: [4] P priority 27 hook
  sync input port s27: R
  guarded input port g27: P
  output port o27: [1] R
  async command C27(a: U64, s: string size 28)
  event E27(a: I64) severity command format "{}" throttle 28
  telemetry T27: F64
  param P27: U32 default 27
  internal port i27(a: U8)
  async input port a28: [1] P priority 28 assert
  sync input port s28: R
  guarded input port g28: P
  output port o28: [2] R
  sync command C28(a: U8, s: string size 29)
  event E28(a: I8) severity activity high format "{}"
  telemetry T28: F32
  param P28: U32 default 28
  internal port i28(a: U8)
  async input port a29: [2] P priority 29 block
  sync input port s29: R
  guarded input port g29: P
  output port o29: [3] R
  guarded command C29(a: U16, s: string size 30)
  event E29(a: I16) severity warning low format "{}" throttle 30
  telemetry T29: F64
  param P29: U32 default 29
  internal port i29(a: U8)
  async input port a30: [3] P priority 30 drop
  sync input port s30: R
  guarded input port g30: P
  output port o30: [1] R
  async command C30(a: U32, s: string size 31)
  event E30(a: I32) severity diagnostic format "{}"
  telemetry T30: F32
  param P30: U32 default 30
  internal port i30(a: U8)
  async input port a31: [4] P priority 31 hook
  sync input port s31: R
  guarded input port g31: P
  output port o31: [2] R
  sync command C31(a: U64, s: string size 32)
  event E31(a: I64) severity command format "{}" throttle 32
  telemetry T31: F64
  param P31: U32 default 31
  internal port i31(a: U8)
  async input port a32: [1] P priority 32 assert
  sync input port s32: R
  guarded input port g32: P
  output port o32: [3] R
  guarded command C32(a: U8, s: string size 33)
  event E32(a: I8) severity activity high format "{}"
  telemetry T32: F32
  param P32: U32 default 32
  internal port i32(a: U8)
  async input port a33: [2] P priority 33 block
  sync input port s33: R
  guarded input port g33: P
  output port o33: [1] R
  async command C33(a: U16, s: string size 34)
  event E33(a: I16) severity warning low format "{}" throttle 34
  telemetry T33: F64
  param P33: U32 default 33
  internal port i33(a: U8)
  async input port a34: [3] P priority 34 drop
  sync input port s34: R
  guarded input port g34: P
  output port o34: [2] R
  sync command C34(a: U32, s: string size 35)
  event E34(a: I32) severity diagnostic format "{}"
  telemetry T34: F32
  param P34: U32 default 34
  internal port i34(a: U8)
  async input port a35: [4] P priority 35 hook
  sync input port s35: R
  guarded input port g35: P
  output port o35: [3] R
  guarded command C35(a: U64, s: string size 36)
  event E35(a: I64) severity command format "{}" throttle 36
  telemetry T35: F64
  param P35: U32 default 35
  internal port i35(a: U8)
  async input port a36: [1] P priority 36 assert
  sync input port s36: R
  guarded input port g36: P
  output port o36: [1] R
  async command C36(a: U8, s: string size 37)
  event E36(a: I8) severity activity high format "{}"
  telemetry T36: F32
  param P36: U32 default 36
  internal port i36(a: U8)
  async input port a37: [2] P priority 37 block
  sync input port s37: R
  guarded input port g37: P
  output port o37: [2] R
  sync command C37(a: U16, s: string size 38)
  event E37(a: I16) severity warning low format "{}" throttle 38
  telemetry T37: F64
  param P37: U32 default 37
  internal port i37(a: U8)
  async input port a38: [3] P priority 38 drop
  sync input port s38: R
  guarded input port g38: P
  output port o38: [3] R
  guarded command C38(a: U32, s: string size 39)
  event E38(a: I32) severity diagnostic format "{}"
  telemetry T38: F32
  param P38: U32 default 38
  internal port i38(a: U8)
  async input port a39: [4] P priority 39 hook
  sync input port s39: R
  guarded input port g39: P
  output port o39: [1] R
  async command C39(a: U64, s: string size 40)
  event E39(a: I64) severity command format "{}" throttle 40
  telemetry T39: F64
  param P39: U32 default 39
  internal port i39(a: U8)
  async input port a40: [1] P priority 40 assert
  sync input port s40: R
  guarded input port g40: P
  output port o40: [2] R
  sync command C40(a: U8, s: string size 41)
  event E40(a: I8) severity activity high format "{}"
  telemetry T40: F32
  param P40: U32 default 40
  internal port i40(a: U8)
  async input port a41: [2] P priority 41 block
  sync input port s41: R
  guarded input port g41: P
  output port o41: [3] R
  guarded command C41(a: U16, s: string size 42)
  event E41(a: I16) severity warning low format "{}" throttle 42
  telemetry T41: F64
  param P41: U32 default 41
  internal port i41(a: U8)
  async input port a42: [3] P priority 42 drop
  sync input port s42: R
  guarded input port g42: P
  output port o42: [1] R
  async command C42(a: U32, s: string size 43)
  event E42(a: I32) severity diagnostic format "{}"
  telemetry T42: F32
  param P42: U32 default 42
  internal port i42(a: U8)
  async input port a43: [4] P priority 43 hook
  sync input port s43: R
  guarded input port g43: P
  output port o43: [2] R
  sync command C43(a: U64, s: string size 44)
  event E43(a: I64) severity command format "{}" throttle 44
  telemetry T43: F64
  param P43: U32 default 43
  internal port i43(a: U8)
  async input port a44: [1] P priority 44 assert
  sync input port s44: R
  guarded input port g44: P
  output port o44: [3] R
  guarded command C44(a: U8, s: string size 45)
  event E44(a: I8) severity activity high format "{}"
  telemetry T44: F32
  param P44: U32 default 44
  internal port i44(a: U8)
  async input port a45: [2] P priority 45 block
  sync input port s45: R
  guarded input port g45: P
  output port o45: [1] R
  async command C45(a: U16, s: string size 46)
  event E45(a: I16) severity warning low format "{}" throttle 46
  telemetry T45: F64
  param P45: U32 default 45
  internal port i45(a: U8)
  async input port a46: [3] P priority 46 drop
  sync input port s46: R
  guarded input port g46: P
  output port o46: [2] R
  sync command C46(a: U32, s: string size 47)
  event E46(a: I32) severity diagnostic format "{}"
  telemetry T46: F32
  param P46: U32 default 46
  internal port i46(a: U8)
  async input port a47: [4] P priority 47 hook
  sync input port s47: R
  guarded input port g47: P
  output port o47: [3] R
  guarded command C47(a: U64, s: string size 48)
  event E47(a: I64) severity command format "{}" throttle 48
  telemetry T47: F64
  param P47: U32 default 47
  internal port i47(a: U8)
  async input port a48: [1] P priority 48 assert
  sync input port s48: R
  guarded input port g48: P
  output port o48: [1] R
  async command C48(a: U8, s: string size 49)
  event E48(a: I8) severity activity high format "{}"
  telemetry T48: F32
  param P48: U32 default 48
  internal port i48(a: U8)
  async input port a49: [2] P priority 49 block
  sync input port s49: R
  guarded input port g49: P
  output port o49: [2] R
  sync command C49(a: U16, s: string size 50)
  event E49(a: I16) severity warning low format "{}" throttle 50
  telemetry T49: F64
  param P49: U32 default 49
  internal port i49(a: U8)
  async input port a50: [3] P priority 50 drop
  sync input port s50: R
  guarded input port g50: P
  output port o50: [3] R
  guarded command C50(a: U32, s: string size 51)
  event E50(a: I32) severity diagnostic format "{}"
  telemetry T50: F32
  param P50: U32 default 50
  internal port i50(a: U8)
  async input port a51: [4] P priority 51 hook
  sync input port s51: R
  guarded input port g51: P
  output port o51: [1] R
  async command C51(a: U64, s: string size 52)
  event E51(a: I64) severity command format "{}" throttle 52
  telemetry T51: F64
  param P51: U32 default 51
  internal port i51(a: U8)
  async input port a52: [1] P priority 52 assert
  sync input port s52: R
  guarded input port g52: P
  output port o52: [2] R
  sync command C52(a: U8, s: string size 53)
  event E52(a: I8) severity activity high format "{}"
  telemetry T52: F32
  param P52: U32 default 52
  internal port i52(a: U8)
  async input port a53: [2] P priority 53 block
  sync input port s53: R
  guarded input port g53: P
  output port o53: [3] R
  guarded command C53(a: U16, s: string size 54)
  event E53(a: I16) severity warning low format "{}" throttle 54
  telemetry T53: F64
  param P53: U32 default 53
  internal port i53(a: U8)
  async input port a54: [3] P priority 54 drop
  sync input port s54: R
  guarded input port g54: P
  output port o54: [1] R
  async command C54(a: U32, s: string size 55)
  event E54(a: I32) severity diagnostic format "{}"
  telemetry T54: F32
  param P54: U32 default 54
  internal port i54(a: U8)
  async input port a55: [4] P priority 55 hook
  sync input port s55: R
  guarded input port g55: P
  output port o55: [2] R
  sync command C55(a: U64, s: string size 56)
  event E55(a: I64) severity command format "{}" throttle 56
  telemetry T55: F64
  param P55: U32 default 55
  internal port i55(a: U8)
  async input port a56: [1] P priority 56 assert
  sync input port s56: R
  guarded input port g56: P
  output port o56: [3] R
  guarded command C56(a: U8, s: string size 57)
  event E56(a: I8) severity activity high format "{}"
  telemetry T56: F32
  param P56: U32 default 56
  internal port i56(a: U8)
  async input port a57: [2] P priority 57 block
  sync input port s57: R
  guarded input port g57: P
  output port o57: [1] R
  async command C57(a: U16, s: string size 58)
  event E57(a: I16) severity warning low format "{}" throttle 58
  telemetry T57: F64
  param P57: U32 default 57
  internal port i57(a: U8)
  async input port a58: [3] P priority 58 drop
  sync input port s58: R
  guarded input port g58: P
  output port o58: [2] R
  sync command C58(a: U32, s: string size 59)
  event E58(a: I32) severity diagnostic format "{}"
  telemetry T58: F32
  param P58: U32 default 58
  internal port i58(a: U8)
  async input port a59: [4] P priority 59 hook
  sync input port s59: R
  guarded input port g59: P
  output port o59: [3] R
  guarded command C59(a: U64, s: string size 60)
  event E59(a: I64) severity command format "{}" throttle 60
  telemetry T59: F64
  param P59: U32 default 59
  internal port i59(a: U8)
  async input port a60: [1] P priority 60 assert
  sync input port s60: R
  guarded input port g60: P
  output port o60: [1] R
  async command C60(a: U8, s: string size 61)
  event E60(a: I8) severity activity high format "{}"
  telemetry T60: F32
  param P60: U32 default 60
  internal port i60(a: U8)
  async input port a61: [2] P priority 61 block
  sync input port s61: R
  guarded input port g61: P
  output port o61: [2] R
  sync command C61(a: U16, s: string size 62)
  event E61(a: I16) severity warning low format "{}" throttle 62
  telemetry T61: F64
  param P61: U32 default 61
  internal port i61(a: U8)
  async input port a62: [3] P priority 62 drop
  sync input port s62: R
  guarded input port g62: P
  output port o62: [3] R
  guarded command C62(a: U32, s: string size 63)
  event E62(a: I32) severity diagnostic format "{}"
  telemetry T62: F32
  param P62: U32 default 62
  internal port i62(a: U8)
  async input port a63: [4] P priority 63 hook
  sync input port s63: R
  guarded input port g63: P
  output port o63: [1] R
  async command C63(a: U64, s: string size 64)
  event E63(a: I64) severity command format "{}" throttle 64
  telemetry T63: F64
  param P63: U32 default 63
  internal port i63(a: U8)
  async input port a64: [1] P priority 64 assert
  sync input port s64: R
  guarded input port g64: P
  output port o64: [2] R
  sync command C64(a: U8, s: string size 65)
  event E64(a: I8) severity activity high format "{}"
  telemetry T64: F32
  param P64: U32 default 64
  internal port i64(a: U8)
  async input port a65: [2] P priority 65 block
  sync input port s65: R
  guarded input port g65: P
  output port o65: [3] R
  guarded command C65(a: U16, s: string size 66)
  event E65(a: I16) severity warning low format "{}" throttle 66
  telemetry T65: F64
  param P65: U32 default 65
  internal port i65(a: U8)
  async input port a66: [3] P priority 66 drop
  sync input port s66: R
  guarded input port g66: P
  output port o66: [1] R
  async command C66(a: U32, s: string size 67)
  event E66(a: I32) severity diagnostic format "{}"
  telemetry T66: F32
  param P66: U32 default 66
  internal port i66(a: U8)
  async input port a67: [4] P priority 67 hook
  sync input port s67: R
  guarded input port g67: P
  output port o67: [2] R
  sync command C67(a: U64, s: string size 68)
  event E67(a: I64) severity command format "{}" throttle 68
  telemetry T67: F64
  param P67: U32 default 67
  internal port i67(a: U8)
  async input port a68: [1] P priority 68 assert
  sync input port s68: R
  guarded input port g68: P
  output port o68: [3] R
  guarded command C68(a: U8, s: string size 69)
  event E68(a: I8) severity activity high format "{}"
  telemetry T68: F32
  param P68: U32 default 68
  internal port i68(a: U8)
  async input port a69: [2] P priority 69 block
  sync input port s69: R
  guarded input port g69: P
  output port o69: [1] R
  async command C69(a: U16, s: string size 70)
  event E69(a: I16) severity warning low format "{}" throttle 70
  telemetry T69: F64
  param P69: U32 default 69
  internal port i69(a: U8)
  async input port a70: [3] P priority 70 drop
  sync input port s70: R
  guarded input port g70: P
  output port o70: [2] R
  sync command C70(a: U32, s: string size 71)
  event E70(a: I32) severity diagnostic format "{}"
  telemetry T70: F32
  param P70: U32 default 70
  internal port i70(a: U8)
  async input port a71: [4] P priority 71 hook
  sync input port s71: R
  guarded input port g71: P
  output port o71: [3] R
  guarded command C71(a: U64, s: string size 72)
  event E71(a: I64) severity command format "{}" throttle 72
  telemetry T71: F64
  param P71: U32 default 71
  internal port i71(a: U8)
  async input port a72: [1] P priority 72 assert
  sync input port s72: R
  guarded input port g72: P
  output port o72: [1] R
  async command C72(a: U8, s: string size 73)
  event E72(a: I8) severity activity high format "{}"
  telemetry T72: F32
  param P72: U32 default 72
  internal port i72(a: U8)
  async input port a73: [2] P priority 73 block
  sync input port s73: R
  guarded input port g73: P
  output port o73: [2] R
  sync command C73(a: U16, s: string size 74)
  event E73(a: I16) severity warning low format "{}" throttle 74
  telemetry T73: F64
  param P73: U32 default 73
  internal port i73(a: U8)
  async input port a74: [3] P priority 74 drop
  sync input port s74: R
  guarded input port g74: P
  output port o74: [3] R
  guarded command C74(a: U32, s: string size 75)
  event E74(a: I32) severity diagnostic format "{}"
  telemetry T74: F32
  param P74: U32 default 74
  internal port i74(a: U8)
  async input port a75: [4] P priority 75 hook
  sync input port s75: R
  guarded input port g75: P
  output port o75: [1] R
  async command C75(a: U64, s: string size 76)
  event E75(a: I64) severity command format "{}" throttle 76
  telemetry T75: F64
  param P75: U32 default 75
  internal port i75(a: U8)
  async input port a76: [1] P priority 76 assert
  sync input port s76: R
  guarded input port g76: P
  output port o76: [2] R
  sync command C76(a: U8, s: string size 77)
  event E76(a: I8) severity activity high format "{}"
  telemetry T76: F32
  param P76: U32 default 76
  internal port i76(a: U8)
  async input port a77: [2] P priority 77 block
  sync input port s77: R
  guarded input port g77: P
  output port o77: [3] R
  guarded command C77(a: U16, s: string size 78)
  event E77(a: I16) severity warning low format "{}" throttle 78
  telemetry T77: F64
  param P77: U32 default 77
  internal port i77(a: U8)
  async input port a78: [3] P priority 78 drop
  sync input port s78: R
  guarded input port g78: P
  output port o78: [1] R
  async command C78(a: U32, s: string size 79)
  event E78(a: I32) severity diagnostic format "{}"
  telemetry T78: F32
  param P78: U32 default 78
  internal port i78(a: U8)
  async input port a79: [4] P priority 79 hook
  sync input port s79: R
  guarded input port g79: P
  output port o79: [2] R
  sync command C79(a: U64, s: string size 80)
  event E79(a: I64) severity command format "{}" throttle 80
  telemetry T79: F64
  param P79: U32 default 79
  internal port i79(a: U8)
  async input port a80: [1] P priority 80 assert
  sync input port s80: R
  guarded input port g80: P
  output port o80: [3] R
  guarded command C80(a: U8, s: string size 81)
  event E80(a: I8) severity activity high format "{}"
  telemetry T80: F32
  param P80: U32 default 80
  internal port i80(a: U8)
  async input port a81: [2] P priority 81 block
  sync input port s81: R
  guarded input port g81: P
  output port o81: [1] R
  async command C81(a: U16, s: string size 82)
  event E81(a: I16) severity warning low format "{}" throttle 82
  telemetry T81: F64
  param P81: U32 default 81
  internal port i81(a: U8)
  async input port a82: [3] P priority 82 drop
  sync input port s82: R
  guarded input port g82: P
  output port o82: [2] R
  sync command C82(a: U32, s: string size 83)
  event E82(a: I32) severity diagnostic format "{}"
  telemetry T82: F32
  param P82: U32 default 82
  internal port i82(a: U8)
  async input port a83: [4] P priority 83 hook
  sync input port s83: R
  guarded input port g83: P
  output port o83: [3] R
  guarded command C83(a: U64, s: string size 84)
  event E83(a: I64) severity command format "{}" throttle 84
  telemetry T83: F64
  param P83: U32 default 83
  internal port i83(a: U8)
  async input port a84: [1] P priority 84 assert
  sync input port s84: R
  guarded input port g84: P
  output port o84: [1] R
  async command C84(a: U8, s: string size 85)
  event E84(a: I8) severity activity high format "{}"
  telemetry T84: F32
  param P84: U32 default 84
  internal port i84(a: U8)
  async input port a85: [2] P priority 85 block
  sync input port s85: R
  guarded input port g85: P
  output port o85: [2] R
  sync command C85(a: U16, s: string size 86)
  event E85(a: I16) severity warning low format "{}" throttle 86
  telemetry T85: F64
  param P85: U32 default 85
  internal port i85(a: U8)
  async input port a86: [3] P priority 86 drop
  sync input port s86: R
  guarded input port g86: P
  output port o86: [3] R
  guarded command C86(a: U32, s: string size 87)
  event E86(a: I32) severity diagnostic format "{}"
  telemetry T86: F32
  param P86: U32 default 86
  internal port i86(a: U8)
  async input port a87: [4] P priority 87 hook
  sync input port s87: R
  guarded input port g87: P
  output port o87: [1] R
  async command C87(a: U64, s: string size 88)
  event E87(a: I64) severity command format "{}" throttle 88
  telemetry T87: F64
  param P87: U32 default 87
  internal port i87(a: U8)
  async input port a88: [1] P priority 88 assert
  sync input port s88: R
  guarded input port g88: P
  output port o88: [2] R
  sync command C88(a: U8, s: string size 89)
  event E88(a: I8) severity activity high format "{}"
  telemetry T88: F32
  param P88: U32 default 88
  internal port i88(a: U8)
  async input port a89: [2] P priority 89 block
  sync input port s89: R
  guarded input port g89: P
  output port o89: [3] R
  guarded command C89(a: U16, s: string size 90)
  event E89(a: I16) severity warning low format "{}" throttle 90
  telemetry T89: F64
  param P89: U32 default 89
  internal port i89(a: U8)
  async input port a90: [3] P priority 90 drop
  sync input port s90: R
  guarded input port g90: P
  output port o90: [1] R
  async command C90(a: U32, s: string size 91)
  event E90(a: I32) severity diagnostic format "{}"
  telemetry T90: F32
  param P90: U32 default 90
  internal port i90(a: U8)
  async input port a91: [4] P priority 91 hook
  sync input port s91: R
  guarded input port g91: P
  output port o91: [2] R
  sync command C91(a: U64, s: string size 92)
  event E91(a: I64) severity command format "{}" throttle 92
  telemetry T91: F64
  param P91: U32 default 91
  internal port i91(a: U8)
  async input port a92: [1] P priority 92 assert
  sync input port s92: R
  guarded input port g92: P
  output port o92: [3] R
  guarded command C92(a: U8, s: string size 93)
  event E92(a: I8) severity activity high format "{}"
  telemetry T92: F32
  param P92: U32 default 92
  internal port i92(a: U8)
  async input port a93: [2] P priority 93 block
  sync input port s93: R
  guarded input port g93: P
  output port o93: [1] R
  async command C93(a: U16, s: string size 94)
  event E93(a: I16) severity warning low format "{}" throttle 94
  telemetry T93: F64
  param P93: U32 default 93
  internal port i93(a: U8)
  async input port a94: [3] P priority 94 drop
  sync input port s94: R
  guarded input port g94: P
  output port o94: [2] R
  sync command C94(a: U32, s: string size 95)
  event E94(a: I32) severity diagnostic format "{}"
  telemetry T94: F32
  param P94: U32 default 94
  internal port i94(a: U8)
  async input port a95: [4] P priority 95 hook
  sync input port s95: R
  guarded input port g95: P
  output port o95: [3] R
  guarded command C95(a: U64, s: string size 96)
  event E95(a: I64) severity command format "{}" throttle 96
  telemetry T95: F64
  param P95: U32 default 95
  internal port i95(a: U8)
  async input port a96: [1] P priority 96 assert
  sync input port s96: R
  guarded input port g96: P
  output port o96: [1] R
  async command C96(a: U8, s: string size 97)
  event E96(a: I8) severity activity high format "{}"
  telemetry T96: F32
  param P96: U32 default 96
  internal port i96(a: U8)
  async input port a97: [2] P priority 97 block
  sync input port s97: R
  guarded input port g97: P
  output port o97: [2] R
  sync command C97(a: U16, s: string size 98)
  event E97(a: I16) severity warning low format "{}" throttle 98
  telemetry T97: F64
  param P97: U32 default 97
  internal port i97(a: U8)
  async input port a98: [3] P priority 98 drop
  sync input port s98: R
  guarded input port g98: P
  output port o98: [3] R
  guarded command C98(a: U32, s: string size 99)
  event E98(a: I32) severity diagnostic format "{}"
  telemetry T98: F32
  param P98: U32 default 98
  internal port i98(a: U8)
  async input port a99: [4] P priority 99 hook
  sync input port s99: R
  guarded input port g99: P
  output port o99: [1] R
  async command C99(a: U64, s: string size 100)
  event E99(a: I64) severity command format "{}" throttle 100
  telemetry T99: F64
  param P99: U32 default 99
  internal port i99(a: U8)
  async input port a100: [1] P priority 100 assert
  sync input port s100: R
  guarded input port g100: P
  output port o100: [2] R
  sync command C100(a: U8, s: string size 101)
  event E100(a: I8) severity activity high format "{}"
  telemetry T100: F32
  param P100: U32 default 100
  internal port i100(a: U8)
  async input port a101: [2] P priority 101 block
  sync input port s101: R
  guarded input port g101: P
  output port o101: [3] R
  guarded command C101(a: U16, s: string size 102)
  event E101(a: I16) severity warning low format "{}" throttle 102
  telemetry T101: F64
  param P101: U32 default 101
  internal port i101(a: U8)
  async input port a102: [3] P priority 102 drop
  sync input port s102: R
  guarded input port g102: P
  output port o102: [1] R
  async command C102(a: U32, s: string size 103)
  event E102(a: I32) severity diagnostic format "{}"
  telemetry T102: F32
  param P102: U32 default 102
  internal port i102(a: U8)
  async input port a103: [4] P priority 103 hook
  sync input port s103: R
  guarded input port g103: P
  output port o103: [2] R
  sync command C103(a: U64, s: string size 104)
  event E103(a: I64) severity command format "{}" throttle 104
  telemetry T103: F64
  param P103: U32 default 103
  internal port i103(a: U8)
  async input port a104: [1] P priority 104 assert
  sync input port s104: R
  guarded input port g104: P
  output port o104: [3] R
  guarded command C104(a: U8, s: string size 105)
  event E104(a: I8) severity activity high format "{}"
  telemetry T104: F32
  param P104: U32 default 104
  internal port i104(a: U8)
  async input port a105: [2] P priority 105 block
  sync input port s105: R
  guarded input port g105: P
  output port o105: [1] R
  async command C105(a: U16, s: string size 106)
  event E105(a: I16) severity warning low format "{}" throttle 106
  telemetry T105: F64
  param P105: U32 default 105
  internal port i105(a: U8)
  async input port a106: [3] P priority 106 drop
  sync input port s106: R
  guarded input port g106: P
  output port o106: [2] R
  sync command C106(a: U32, s: string size 107)
  event E106(a: I32) severity diagnostic format "{}"
  telemetry T106: F32
  param P106: U32 default 106
  internal port i106(a: U8)
  async input port a107: [4] P priority 107 hook
  sync input port s107: R
  guarded input port g107: P
  output port o107: [3] R
  guarded command C107(a: U64, s: string size 108)
  event E107(a: I64) severity command format "{}" throttle 108
  telemetry T107: F64
  param P107: U32 default 107
  internal port i107(a: U8)
  async input port a108: [1] P priority 108 assert
  sync input port s108: R
  guarded input port g108: P
  output port o108: [1] R
  async command C108(a: U8, s: string size 109)
  event E108(a: I8) severity activity high format "{}"
  telemetry T108: F32
  param P108: U32 default 108
  internal port i108(a: U8)
  async input port a109: [2] P priority 109 block
  sync input port s109: R
  guarded input port g109: P
  output port o109: [2] R
  sync command C109(a: U16, s: string size 110)
  event E109(a: I16) severity warning low format "{}" throttle 110
  telemetry T109: F64
  param P109: U32 default 109
  internal port i109(a: U8)
  async input port a110: [3] P priority 110 drop
  sync input port s110: R
  guarded input port g110: P
  output port o110: [3] R
  guarded command C110(a: U32, s: string size 111)
  event E110(a: I32) severity diagnostic format "{}"
  telemetry T110: F32
  param P110: U32 default 110
  internal port i110(a: U8)
  async input port a111: [4] P priority 111 hook
  sync input port s111: R
  guarded input port g111: P
  output port o111: [1] R
  async command C111(a: U64, s: string size 112)
  event E111(a: I64) severity command format "{}" throttle 112
  telemetry T111: F64
  param P111: U32 default 111
  internal port i111(a: U8)
  async input port a112: [1] P priority 112 assert
  sync input port s112: R
  guarded input port g112: P
  output port o112: [2] R
  sync command C112(a: U8, s: string size 113)
  event E112(a: I8) severity activity high format "{}"
  telemetry T112: F32
  param P112: U32 default 112
  internal port i112(a: U8)
  async input port a113: [2] P priority 113 block
  sync input port s113: R
  guarded input port g113: P
  output port o113: [3] R
  guarded command C113(a: U16, s: string size 114)
  event E113(a: I16) severity warning low format "{}" throttle 114
  telemetry T113: F64
  param P113: U32 default 113
  internal port i113(a: U8)
  async input port a114: [3] P priority 114 drop
  sync input port s114: R
  guarded input port g114: P
  output port o114: [1] R
  async command C114(a: U32, s: string size 115)
  event E114(a: I32) severity diagnostic format "{}"
  telemetry T114: F32
  param P114: U32 default 114
  internal port i114(a: U8)
  async input port a115: [4] P priority 115 hook
  sync input port s115: R
  guarded input port g115: P
  output port o115: [2] R
  sync command C115(a: U64, s: string size 116)
  event E115(a: I64) severity command format "{}" throttle 116
  telemetry T115: F64
  param P115: U32 default 115
  internal port i115(a: U8)
  async input port a116: [1] P priority 116 assert
  sync input port s116: R
  guarded input port g116: P
  output port o116: [3] R
  guarded command C116(a: U8, s: string size 117)
  event E116(a: I8) severity activity high format "{}"
  telemetry T116: F32
  param P116: U32 default 116
  internal port i116(a: U8)
  async input port a117: [2] P priority 117 block
  sync input port s117: R
  guarded input port g117: P
  output port o117: [1] R
  async command C117(a: U16, s: string size 118)
  event E117(a: I16) severity warning low format "{}" throttle 118
  telemetry T117: F64
  param P117: U32 default 117
  internal port i117(a: U8)
  async input port a118: [3] P priority 118 drop
  sync input port s118: R
  guarded input port g118: P
  output port o118: [2] R
  sync command C118(a: U32, s: string size 119)
  event E118(a: I32) severity diagnostic format "{}"
  telemetry T118: F32
  param P118: U32 default 118
  internal port i118(a: U8)
  async input port a119: [4] P priority 119 hook
  sync input port s119: R
  guarded input port g119: P
  output port o119: [3] R
  guarded command C119(a: U64, s: string size 120)
  event E119(a: I64) severity command format "{}" throttle 120
  telemetry T119: F64
  param P119: U32 default 119
  internal port i119(a: U8)
  async input port a120: [1] P priority 120 assert
  sync input port s120: R
  guarded input port g120: P
  output port o120: [1] R
  async command C120(a: U8, s: string size 121)
  event E120(a: I8) severity activity high format "{}"
  telemetry T120: F32
  param P120: U32 default 120
  internal port i120(a: U8)
  async input port a121: [2] P priority 121 block
  sync input port s121: R
  guarded input port g121: P
  output port o121: [2] R
  sync command C121(a: U16, s: string size 122)
  event E121(a: I16) severity warning low format "{}" throttle 122
  telemetry T121: F64
  param P121: U32 default 121
  internal port i121(a: U8)
  async input port a122: [3] P priority 122 drop
  sync input port s122: R
  guarded input port g122: P
  output port o122: [3] R
  guarded command C122(a: U32, s: string size 123)
  event E122(a: I32) severity diagnostic format "{}"
  telemetry T122: F32
  param P122: U32 default 122
  internal port i122(a: U8)
  async input port a123: [4] P priority 123 hook
  sync input port s123: R
  guarded input port g123: P
  output port o123: [1] R
  async command C123(a: U64, s: string size 124)
  event E123(a: I64) severity command format "{}" throttle 124
  telemetry T123: F64
  param P123: U32 default 123
  internal port i123(a: U8)
  async input port a124: [1] P priority 124 assert
  sync input port s124: R
  guarded input port g124: P
  output port o124: [2] R
  sync command C124(a: U8, s: string size 125)
  event E124(a: I8) severity activity high format "{}"
  telemetry T124: F32
  param P124: U32 default 124
  internal port i124(a: U8)
  async input port a125: [2] P priority 125 block
  sync input port s125: R
  guarded input port g125: P
  output port o125: [3] R
  guarded command C125(a: U16, s: string size 126)
  event E125(a: I16) severity warning low format "{}" throttle 126
  telemetry T125: F64
  param P125: U32 default 125
  internal port i125(a: U8)
  async input port a126: [3] P priority 126 drop
  sync input port s126: R
  guarded input port g126: P
  output port o126: [1] R
  async command C126(a: U32, s: string size 127)
  event E126(a: I32) severity diagnostic format "{}"
  telemetry T126: F32
  param P126: U32 default 126
  internal port i126(a: U8)
  async input port a127: [4] P priority 127 hook
  sync input port s127: R
  guarded input port g127: P
  output port o127: [2] R
  sync command C127(a: U64, s: string size 128)
  event E127(a: I64) severity command format "{}" throttle 128
  telemetry T127: F64
  param P127: U32 default 127
  internal port i127(a: U8)
  async input port a128: [1] P priority 128 assert
  sync input port s128: R
  guarded input port g128: P
  output port o128: [3] R
  guarded command C128(a: U8, s: string size 129)
  event E128(a: I8) severity activity high format "{}"
  telemetry T128: F32
  param P128: U32 default 128
  internal port i128(a: U8)
  async input port a129: [2] P priority 129 block
  sync input port s129: R
  guarded input port g129: P
  output port o129: [1] R
  async command C129(a: U16, s: string size 130)
  event E129(a: I16) severity warning low format "{}" throttle 130
  telemetry T129: F64
  param P129: U32 default 129
  internal port i129(a: U8)
  async input port a130: [3] P priority 130 drop
  sync input port s130: R
  guarded input port g130: P
  output port o130: [2] R
  sync command C130(a: U32, s: string size 131)
  event E130(a: I32) severity diagnostic format "{}"
  telemetry T130: F32
  param P130: U32 default 130
  internal port i130(a: U8)
  async input port a131: [4] P priority 131 hook
  sync input port s131: R
  guarded input port g131: P
  output port o131: [3] R
  guarded command C131(a: U64, s: string size 132)
  event E131(a: I64) severity command format "{}" throttle 132
  telemetry T131: F64
  param P131: U32 default 131
  internal port i131(a: U8)
  async input port a132: [1] P priority 132 assert
  sync input port s132: R
  guarded input port g132: P
  output port o132: [1] R
  async command C132(a: U8, s: string size 133)
  event E132(a: I8) severity activity high format "{}"
  telemetry T132: F32
  param P132: U32 default 132
  internal port i132(a: U8)
  async input port a133: [2] P priority 133 block
  sync input port s133: R
  guarded input port g133: P
  output port o133: [2] R
  sync command C133(a: U16, s: string size 134)
  event E133(a: I16) severity warning low format "{}" throttle 134
  telemetry T133: F64
  param P133: U32 default 133
  internal port i133(a: U8)
  async input port a134: [3] P priority 134 drop
  sync input port s134: R
  guarded input port g134: P
  output port o134: [3] R
  guarded command C134(a: U32, s: string size 135)
  event E134(a: I32) severity diagnostic format "{}"
  telemetry T134: F32
  param P134: U32 default 134
  internal port i134(a: U8)
  async input port a135: [4] P priority 135 hook
  sync input port s135: R
  guarded input port g135: P
  output port o135: [1] R
  async command C135(a: U64, s: string size 136)
  event E135(a: I64) severity command format "{}" throttle 136
  telemetry T135: F64
  param P135: U32 default 135
  internal port i135(a: U8)
  async input port a136: [1] P priority 136 assert
  sync input port s136: R
  guarded input port g136: P
  output port o136: [2] R
  sync command C136(a: U8, s: string size 137)
  event E136(a: I8) severity activity high format "{}"
  telemetry T136: F32
  param P136: U32 default 136
  internal port i136(a: U8)
  async input port a137: [2] P priority 137 block
  sync input port s137: R
  guarded input port g137: P
  output port o137: [3] R
  guarded command C137(a: U16, s: string size 138)
  event E137(a: I16) severity warning low format "{}" throttle 138
  telemetry T137: F64
  param P137: U32 default 137
  internal port i137(a: U8)
  async input port a138: [3] P priority 138 drop
  sync input port s138: R
  guarded input port g138: P
  output port o138: [1] R
  async command C138(a: U32, s: string size 139)
  event E138(a: I32) severity diagnostic format "{}"
  telemetry T138: F32
  param P138: U32 default 138
  internal port i138(a: U8)
  async input port a139: [4] P priority 139 hook
  sync input port s139: R
  guarded input port g139: P
  output port o139: [2] R
  sync command C139(a: U64, s: string size 140)
  event E139(a: I64) severity command format "{}" throttle 140
  telemetry T139: F64
  param P139: U32 default 139
  internal port i139(a: U8)
  async input port a140: [1] P priority 140 assert
  sync input port s140: R
  guarded input port g140: P
  output port o140: [3] R
  guarded command C140(a: U8, s: string size 141)
  event E140(a: I8) severity activity high format "{}"
  telemetry T140: F32
  param P140: U32 default 140
  internal port i140(a: U8)
  async input port a141: [2] P priority 141 block
  sync input port s141: R
  guarded input port g141: P
  output port o141: [1] R
  async command C141(a: U16, s: string size 142)
  event E141(a: I16) severity warning low format "{}" throttle 142
  telemetry T141: F64
  param P141: U32 default 141
  internal port i141(a: U8)
  async input port a142: [3] P priority 142 drop
  sync input port s142: R
  guarded input port g142: P
  output port o142: [2] R
  sync command C142(a: U32, s: string size 143)
  event E142(a: I32) severity diagnostic format "{}"
  telemetry T142: F32
  param P142: U32 default 142
  internal port i142(a: U8)
  async input port a143: [4] P priority 143 hook
  sync input port s143: R
  guarded input port g143: P
  output port o143: [3] R
  guarded command C143(a: U64, s: string size 144)
  event E143(a: I64) severity command format "{}" throttle 144
  telemetry T143: F64
  param P143: U32 default 143
  internal port i143(a: U8)
  async input port a144: [1] P priority 144 assert
  sync input port s144: R
  guarded input port g144: P
  output port o144: [1] R
  async command C144(a: U8, s: string size 145)
  event E144(a: I8) severity activity high format "{}"
  telemetry T144: F32
  param P144: U32 default 144
  internal port i144(a: U8)
  async input port a145: [2] P priority 145 block
  sync input port s145: R
  guarded input port g145: P
  output port o145: [2] R
  sync command C145(a: U16, s: string size 146)
  event E145(a: I16) severity warning low format "{}" throttle 146
  telemetry T145: F64
  param P145: U32 default 145
  internal port i145(a: U8)
  async input port a146: [3] P priority 146 drop
  sync input port s146: R
  guarded input port g146: P
  output port o146: [3] R
  guarded command C146(a: U32, s: string size 147)
  event E146(a: I32) severity diagnostic format "{}"
  telemetry T146: F32
  param P146: U32 default 146
  internal port i146(a: U8)
  async input port a147: [4] P priority 147 hook
  sync input port s147: R
  guarded input port g147: P
  output port o147: [1] R
  async command C147(a: U64, s: string size 148)
  event E147(a: I64) severity command format "{}" throttle 148
  telemetry T147: F64
  param P147: U32 default 147
  internal port i147(a: U8)
  async input port a148: [1] P priority 148 assert
  sync input port s148: R
  guarded input port g148: P
  output port o148: [2] R
  sync command C148(a: U8, s: string size 149)
  event E148(a: I8) severity activity high format "{}"
  telemetry T148: F32
  param P148: U32 default 148
  internal port i148(a: U8)
  async input port a149: [2] P priority 149 block
  sync input port s149: R
  guarded input port g149: P
  output port o149: [3] R
  guarded command C149(a: U16, s: string size 150)
  event E149(a: I16) severity warning low format "{}" throttle 150
  telemetry T149: F64
  param P149: U32 default 149
  internal port i149(a: U8)
}
