constant queueSize = 10

enum Phases {
  configConstants
  configObjects
  instances
  initComponents
  configComponents
  regCommands
  readParameters
  loadParameters
  startTasks
  stopTasks
  freeThreads
  tearDownComponents
  deinitComponents
}

module Svc {

  port Ping(key: U32)

  port Sched(context: U32)

  passive component Health {
    sync input port pingIn: [4] Svc.Ping
    output port pingOut: [4] Svc.Ping
    match pingOut with pingIn
  }

}

array A = [3] U32

struct S {
  x: U32
  y: string size 20
}

enum E { X, Y }

module N {

  port Typed(a: U32, s: string size 10, ref b: S) -> E

  port Data(a: U32, s: string size 10, ref b: S)

  @ An active component with every kind of dictionary entry
  active component Active {
    async input port schedIn: [2] Svc.Sched
    async input port pingIn: Svc.Ping
    output port pingOut: Svc.Ping
    output port typedOut: [3] Typed
    output port dataOut: [2] Data
    output port serialOut: [2] serial
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    telemetry port tlmOut
    time get port timeGetOut
    param get port prmGetOut
    param set port prmSetOut
    async command C
    event Ev severity activity high format "event"
    param P: U32 default 1
    telemetry T1: U32
    telemetry T2: A
    telemetry T3: S
    telemetry T4: E
    telemetry T5: string size 40
    telemetry T6: F64
  }

  queued component Queued {
    async input port schedIn: Svc.Sched
    sync input port pingIn: Svc.Ping
    output port pingOut: Svc.Ping
    sync input port typedIn: [2] Typed
    sync input port dataIn: [2] Data
    guarded input port serialIn: serial
    output port serialOut: serial
    telemetry port tlmOut
    time get port timeGetOut
    telemetry T1: U32
    telemetry T2: A
    telemetry T3: S
    telemetry T4: E
    telemetry T5: string size 40
    telemetry T6: F64
  }

  passive component Passive {
    sync input port typedIn: Typed
    sync input port dataIn: Data
    sync input port serialIn: [2] serial
    output port schedOut: [4] Svc.Sched
    sync input port timeGetIn: Fw.Time
    sync input port tlmIn: Fw.Tlm
    sync input port cmdRegIn: Fw.CmdReg
    sync input port cmdResponseIn: Fw.CmdResponse
    output port cmdOut: [3] Fw.Cmd
    sync input port eventIn: Fw.Log
    sync input port textEventIn: Fw.LogText
    sync input port prmGetIn: Fw.PrmGet
    sync input port prmSetIn: Fw.PrmSet
  }

}
