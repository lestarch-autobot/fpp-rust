module I {
  type A1 = U32
  type A2 = A1
  type AS = string size 5
  type AAS = AS
  type Abs
  type AAbs = Abs
  enum En { X, Y }
  type AEn = En
  array Arr = [2] AAS
  type AArr = Arr
  struct St { a: AArr, b: AEn, c: A2 }
  type ASt = St
  port PA(a: A2, ref b: AAS, c: AAbs, ref d: AEn, e: AArr, ref f: ASt, g: AS) 
  port PR(a: AAbs) -> AAbs
  port PRS -> AEn
  port PRA -> AArr
  port PRString -> A2
  interface Base { sync input port baseIn: [2] PA; output port baseOut: [2] PA }
  interface Mid { import Base; guarded input port midR: PR; output port midO: [3] PR }
  interface Sp { command recv port cmdIn; command reg port cmdRegOut; command resp port cmdResponseOut; event port eventOut; text event port textEventOut; telemetry port tlmOut; time get port timeGetOut; param get port prmGetOut; param set port prmSetOut }
  queued component K {
    import Mid
    import Sp
    match baseOut with baseIn
    async input port asyncA: [2] PA priority 3 block
    sync input port syncRS: PRS
    guarded input port gRA: PRA
    output port oRS: PRS
    output port oRA: [2] PRA
    output port oRStr: PRString
    async command C(a: A2, b: AAS, c: AEn, d: AArr, e: ASt, f: AS)
    event Ev(a: A2, b: AAS, c: AEn, d: AArr, e: ASt) severity activity low format "{} {} {} {} {}"
    telemetry Ta: A2
    telemetry Tb: AAS
    telemetry Tc: AEn
    telemetry Td: AArr
    telemetry Te: ASt
    param Pa: A2 default 3
    param Pb: AAS default "abc"
    param Pc: AEn
    param Pd: AArr
    param Pe: ASt
    external param Xa: AAS
    external param Xb: ASt default { a = ["q", "r"], b = En.Y, c = 0 }
    internal port ip(a: A2, b: AAS, c: AEn, d: AArr, e: ASt, f: AAbs) priority 2 drop
    internal port ip2
  }
}
