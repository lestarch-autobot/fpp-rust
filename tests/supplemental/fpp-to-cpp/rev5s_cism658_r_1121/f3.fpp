array A818438 = [3] U32
instance i786344: C127 base id 0x201000 queue size 10
array A60 = [4] I16
instance i54901: C127 base id 0x101000 queue size 10
constant c6 = c5 + 1
type T67 = S30
instance i171: C127 base id 4198400 queue size 10
constant c1 = 85
enum E24: I32 { M25, M26, M27, M28, M29 } default M29
topology Top174 {
  event connections instance psrc
  instance i171
  connections G176 {
    i170.p130 -> i54901.p129
    i172.p130 -> i170.p132
    i54901.p128 -> i170.p129
    i173.p133 -> i171.p132
  }
  instance i54901
  instance i173
  telemetry connections instance psrc { i167 }
  time connections instance psrc { i172, i170, i54901 }
  instance i167
  connections G175 {
    i173.p130 -> i171.p132
    i170.p133 -> i170.p129
    i167.p130 -> i167.p132
    i172.p128 -> i167.p129
    i167.p128 -> i172.p129
  }
  instance i172
  instance i170
  command connections instance psrc { i173, i172, i54901, i167, i170, i171 }
  instance psrc
}
queued component C127 {
  product send port dpSend
  event port logOut
  event Ev149(a147: I32, a876965: I16) severity warning low format "{} {}x"
  product request port dpReq
  telemetry port tlmOut
  telemetry ch152: I64 id 300 update on change
  telemetry ch153: A59
  output port p133: P80
  param get port prmGetOut
  product record rec131504: S37
  output port p130: [2] P80
  product container ctn164 id 201
  command reg port cmdRegOut
  sync command CMD143(a140: S30, a141: S25195, a142: string) opcode 10301
  state machine instance smi165: SM162315 block
  product container ctn163
  product record rec158: S52 array
  output port p128: [2] P80
  telemetry ch150: E385595
  param prm526784: U16 default 1
  state machine instance smi166: SM105 drop
  param set port prmSetOut
  text event port textOut
  product record rec160: string size 20 array id 300
  command resp port cmdRespOut
  product record rec161: E7 array
  async command CMD139(a135: T63, a136: string size 20, a137: S43, a138: I32)
  guarded input port p129: P80
  telemetry ch151: T13324 id 200 update on change
  async command CMD144()
  sync command CMD134()
  async input port p131: [2] P80
  time get port timeOut
  product record rec162: T63 id 501
  param prm154: F32 default 0 id 102
  sync product recv port dpRecv
  param prm156: bool default true
  guarded input port p132: P80
  sync command CMD146(a145: I8) opcode 10500
  param prm815403: U64 default 0
  command recv port cmdIn
}
constant c4 = c2 + 1
enum E7: I32 { M8, M803947, M10, M11, M12, M3115 } default M3115
type T537560 = S30
