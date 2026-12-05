constant c68 = { f69 = 9 }
instance i170: C127 base id 0x301000 queue size 10
enum E385595: I32 { M15, M16, M17, M947594, M19, M20 }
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
struct S43 { m44: bool, m45: F32, m46: U64, m47: E21, m48: E7 }
constant c2 = 92
struct S50583 { m55: I16 }
type T62 = I64
type T61 = S25195
type T35941 = E7
enum E21: I32 { M22, M23 }
array A59 = [3] S37
