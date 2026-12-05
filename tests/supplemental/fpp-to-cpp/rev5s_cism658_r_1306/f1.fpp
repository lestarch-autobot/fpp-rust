array A90120 = [6] U16
array A84 = [6] I64
instance i497: C239 base id 0x1001000 queue size 10 stack size 1024 priority 10
instance i484: C325 base id 0x301000 queue size 10
array A83327 = [3] I8
array A73 = [4] I16
instance i492: C239 base id 0xb01000 queue size 10 stack size 1024 priority 10
array A642575 = [5] E314417
instance i500: C239 base id 0x1301000 queue size 10 stack size 1024 priority 10
instance i488: C325 base id 7344128 queue size 10
instance i509: C325 base id 29364224 queue size 10
array A58 = [5] U16
instance i510: C325 base id 30412800 queue size 10
array A83 = [1] F32
instance i491: C239 base id 0xa01000 queue size 10 stack size 1024 priority 10
instance i536709: C239 base id 8392704 queue size 10 stack size 1024 priority 10
array A604858 = [2] U64
instance i513: C239 base id 0x2001000 queue size 10 stack size 1024 priority 10
queued component C325 {
  state machine instance smi545560: SM361484
  guarded command CMD348() opcode 10702
  async input port p329: P132
  sync command CMD382(a378: A85, a379: I32, a380: I8, a984993: A59)
  async command CMD337()
  guarded command CMD345(a344: A74)
  guarded command CMD434(a761488: A56, a832913: A642575, a432: T87, a433: E314417) opcode 13301
  state machine instance smi477: SM361484
  state machine instance smi474: SM361484 block
  command resp port cmdRespOut
  telemetry ch443: U64
  output port p331: P127
  command reg port cmdRegOut
  guarded input port p328: P132
  param prm445: I16 default 1
  telemetry ch683934: string size 20 id 400 update on change
  async input port p642229: [3] P132
  state machine instance smi468: SM361484 drop
  state machine instance smi473: SM361484 block
  guarded command CMD408(a405: T437931, a406: U64, a407: A74) opcode 2502
  event Ev438(a435: U16, a436: U16, a983965: U8) severity fatal format "{} {} {}x" throttle 3
  state machine instance smi475: SM361484 priority 3
  telemetry ch440: A83 id 200
  state machine instance smi458: SM361484 priority 3
  guarded command CMD336(a332: A83327, a901116: A71, a334: A60, a335: F64)
  state machine instance smi470: SM361484 block
  guarded command CMD366(a364: A124787, a365: A71)
  state machine instance smi471: SM361484 drop
  state machine instance smi450: SM361484 block
  state machine instance smi447: SM361484 priority 3
  state machine instance smi465: SM361484 block
  state machine instance smi449: SM361484 drop
  state machine instance smi466: SM361484
  state machine instance smi451: SM361484 block
  sync command CMD371(a368: A90120, a369: U16, a370: F32)
  telemetry port tlmOut
  async command CMD393(a390: A79, a342454: A55, a392: U8)
  sync command CMD347(a346: A83327)
  state machine instance smi273512: SM361484
  telemetry ch39763: S18 update on change
  sync command CMD404(a401: T459168, a427683: T88, a993178: A658862) opcode 2401
  time get port timeOut
  state machine instance smi467: SM361484 drop
  async command CMD377(a376: A61)
  state machine instance smi299472: SM361484 priority 3
  guarded input port p327: P127
  async command CMD395(a394: A81)
  state machine instance smi459: SM361484 priority 3
  state machine instance smi31142: SM361484 priority 3
  guarded command CMD580749(a255210: A69, a388: A82) opcode 12000
  state machine instance smi464: SM361484 block
  state machine instance smi15893: SM361484
  guarded command CMD343(a341: A84, a342: A59)
  state machine instance smi472: SM361484 priority 3
  state machine instance smi480: SM138
  telemetry ch439: I32 update on change
  state machine instance smi36417: SM361484 drop
  state machine instance smi463: SM361484
  state machine instance smi461: SM361484
  state machine instance smi460: SM361484 block
  sync command CMD340(a338: A627864, a339: A604858) opcode 302
  sync command CMD400(a396: A723863, a702910: A74, a398: A124787, a399: bool)
  guarded input port p326: P132
  state machine instance smi455: SM361484
  async command CMD270942(a357: A83327, a358: A68) opcode 11000
  async command CMD490822(a409: A56, a410: A58, a411: A627463)
  guarded command CMD356(a577541: A70, a353: A77, a354: T437931, a355: T92) opcode 901
  state machine instance smi467028: SM361484 block
  sync command CMD940814(a360: A79, a361: A65, a362: I64)
  sync command CMD422()
  param set port prmSetOut
  guarded command CMD421(a60693: T459168, a418: A56, a419: T88, a420: A69)
  command recv port cmdIn
  sync command CMD385(a383: T88, a384: A81)
  async command CMD375(a372: A56, a448747: A82, a374: T88)
  sync command CMD351(a349: A704988, a350: A124787)
  param get port prmGetOut
  guarded command CMD367() opcode 11301
  state machine instance smi25481: SM361484 block
  telemetry ch441: A83
  state machine instance smi452: SM361484 priority 3
  async command CMD726570(a361455: A642575, a427: A723863, a596693: A69)
  guarded command CMD424(a423: A90120)
  async command CMD386()
  text event port textOut
  async command CMD321900()
  param prm446: bool default true
  event port logOut
  guarded command CMD416(a413: A723863, a414: A627864, a415: S18)
  state machine instance smi478: SM361484 block
  state machine instance smi454: SM361484
}
array A63 = [4] string size 20
array A704988 = [4] I8
instance i506: C239 base id 0x1901000 queue size 10 stack size 1024 priority 10
instance i880370: C239 base id 0x1101000 queue size 10 stack size 1024 priority 10
passive component PSrc {
  sync input port cmdRegIn: Fw.CmdReg
  output port cmdOut: [100] Fw.Cmd
  sync input port cmdRespIn: Fw.CmdResponse
  sync input port logIn: Fw.Log
  sync input port textIn: Fw.LogText
  sync input port tlmIn: Fw.Tlm
  sync input port timeIn: Fw.Time
  sync input port prmGetIn: Fw.PrmGet
  sync input port prmSetIn: Fw.PrmSet
}
instance psrc: PSrc base id 0x100
array A59 = [3] F32
constant c2 = 38
array A77 = [5] I64
instance i499: C325 base id 0x1201000 queue size 10
state machine SM138 {
  signal s500353: A61
  signal s140: string size 20
  signal s141: A70
  signal s142: A59
  signal s928390: T88
  signal s144: string
  signal s145: A69
  signal s146: string size 20
  signal s147: U8
  signal s148: A61
  signal s149: A84
  signal s150: I64
  signal s151: A63
  signal s152: T92
  signal s153: T437931
  signal s154: I64
  signal s557111: S18
  signal s156: A83327
  signal s157: A604858
  signal s1842: A85
  signal s159: A124787
  signal s160: A70
  signal s161: A61
  signal s162: U32
  signal s163: U32
  signal s768059: A85
  signal s165: I64
  signal s166: A59
  signal s167: A60
  signal s168: A55
  signal s169: A74
  signal s170: A84
  signal s171: A658862
  action act172
  action act751452
  action act174
  action act175
  action act176
  action act177
  guard g707249
  guard g179
  guard g933490
  guard g181
  guard g182
  signal tick
  choice Ch189 { if g707249 enter St183 else enter St188 }
  state St183 {
    on tick enter St184
  }
  state St184 {
    on tick enter St185
    on s148 enter St796007
    on s162 enter St187
  }
  state St185 {
    on tick enter St796007
    on s141 enter St185
    on s154 enter St796007
    on s140 enter St184
    on s161 enter St183
    on s768059 enter St183
    on s144 enter St188
  }
  state St796007 {
    on tick enter St187
  }
  state St187 {
    on tick enter St188
    on s168 enter St796007
    on s160 enter St184
    on s167 enter St184
  }
  state St188 {
    on tick enter Ch189
    on s152 enter St796007
    on s140 enter St796007
    on s148 enter St796007
    on s141 enter St185
  }
  initial enter St183
}
array A60 = [1] I8
instance i503: C239 base id 0x1601000 queue size 10 stack size 1024 priority 10
instance i490: C325 base id 0x901000 queue size 10
instance i493: C325 base id 12587008 queue size 10
constant c93 = { f94 = 4, f348170 = 2, f15752 = 6, f97 = 3, f475519 = 7, f99 = 7, f100 = 4, f101 = 8, f102 = 1, f103 = 0, f104 = 0, f105 = 8, f106 = 2, f107 = 2, f108 = 3, f109 = 7, f110 = 8, f480552 = 9, f818341 = 2, f113 = 5, f114 = 4, f115 = 5, f642667 = 7, f117 = 4, f118 = 0, f119 = 7, f692665 = 7, f121 = 8, f122 = 0, f123 = 2, f124 = 1, f125 = 8, f126 = 1 }
instance i482: C325 base id 0x101000 queue size 10
instance i485: C239 base id 0x401000 queue size 10 stack size 1024 priority 10
instance i487: C239 base id 6295552 queue size 10 stack size 1024 priority 10
port P127(ref a390206: A604858, ref a129: string size 20, a130: A65, ref a131: I32)
type T92 = A90120
array A61 = [2] U16
instance i502: C239 base id 0x1501000 queue size 10 stack size 1024 priority 10
instance i481: C239 base id 4096 queue size 10 stack size 1024 priority 10
