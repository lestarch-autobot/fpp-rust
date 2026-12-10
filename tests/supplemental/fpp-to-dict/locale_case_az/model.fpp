# Commands, events, telemetry, parameters and data products in the dictionary
module App {

  enum Mode { OFF, ON }
  array Triple = [3] F32 default [ 0.5, 1.5, 2.5 ] format "{.1f}"
  struct Config {
    gain: F64
    modes: [2] Mode
    name: string size 8
  } default { gain = 0.25, name = "cfg" }

  @ A queued component
  queued component Worker {

    @ Blocks when the queue is full
    async command BLOCK(a: U8, b: bool) opcode 0x10 priority 3 block
    @ Asserts when the queue is full
    async command ASSERT_FULL(s: string size 12) assert
    async command DROP priority 0xFFFF drop
    async command HOOK(c: Config, t: Triple, m: Mode) hook
    async command PLAIN
    guarded command GUARDED(f: F32, d: F64) opcode 0x40
    sync command SYNC(i: I64)

    event E_FATAL severity fatal format "fatal"
    event E_COMMAND(op: FwOpcodeType) severity command format "command {x}"
    event E_DIAGNOSTIC(s: string, t: Triple) severity diagnostic id 0x20 format "{} {}"
    event E_WARNING_HI(c: Config) severity warning high format "{}" throttle 1
    event E_WARNING_LO(m: Mode) severity warning low format "{}" throttle 0xFFFF every { seconds = 1, useconds = 500000 }
    event E_ACTIVITY_LO(f: F32) severity activity low format "{.3e} percent: {{ }}" throttle 5 every { useconds = 10 }
    event E_ACTIVITY_HI severity activity high format "plain"

    telemetry T_ALWAYS: U8 id 0x30 update always format "{d} units"
    telemetry T_ON_CHANGE: Config update on change
    telemetry T_PARTIAL_LIMITS: I16 low { red -10 } high { orange 20 }
    telemetry T_INT_LIMITS: U32 low { yellow 0 } high { yellow 1, orange 2, red 3 }
    telemetry T_FLOAT_LIMITS: F32 format "{.4g}" low { orange -1.0e-3, yellow 1 }
    telemetry T_STRING: string size 3
    telemetry T_ARRAY: Triple
    telemetry T_BOOL: bool

    param P_DEFAULT: U32 default 0xFFFFFFFF
    param P_STRUCT: Config default { gain = 1.0e-9, modes = Mode.ON, name = "" } id 0x50 set opcode 0x60 save opcode 0x61
    param P_ARRAY: Triple default [ 1, 2, 3 ]
    param P_ENUM: Mode default Mode.ON
    param P_STRING: string default "a \"quoted\" string"
    param P_BOOL: bool default true
    param P_FLOAT: F64 default -0.0
    external param P_EXTERNAL: I8 default -128
    param P_NONE: Config

    product record R_SCALAR: U8 id 0x70
    product record R_STRUCT_ARRAY: Config array
    product record R_STRING: string size 5
    product container C_PLAIN
    product container C_PRIORITY id 0x80 default priority 0xFFFFFFFF

    command reg port cmdRegOut
    command recv port cmdIn
    command resp port cmdResponseOut
    param get port prmGetOut
    param set port prmSetOut
    event port logOut
    text event port logTextOut
    telemetry port tlmOut
    time get port timeGetOut
    product get port productGetOut
    product request port productRequestOut
    async product recv port productRecvIn
    product send port productSendOut
  }

  instance worker2: Worker base id 0x2000 queue size 10
  instance worker1: Worker base id 0x1000 queue size 10

  deployment topology Deployment {
    instance worker2
    instance worker1

    @ The packet set
    telemetry packets Main {
      @ First packet
      packet Second id 7 group 2 {
        worker2.T_ALWAYS
        worker1.T_ALWAYS
      }
      packet First id 3 group 0xFF {
        worker1.T_STRING
      }
    } omit {
      worker1.T_ON_CHANGE
      worker1.T_PARTIAL_LIMITS
      worker1.T_INT_LIMITS
      worker1.T_FLOAT_LIMITS
      worker1.T_ARRAY
      worker1.T_BOOL
      worker2.T_ON_CHANGE
      worker2.T_PARTIAL_LIMITS
      worker2.T_INT_LIMITS
      worker2.T_FLOAT_LIMITS
      worker2.T_STRING
      worker2.T_ARRAY
      worker2.T_BOOL
    }

    telemetry packets Alternate {
      packet Only group 1 {
        worker1.T_BOOL
      }
    } omit {
      worker1.T_ALWAYS
      worker1.T_STRING
      worker1.T_ON_CHANGE
      worker1.T_PARTIAL_LIMITS
      worker1.T_INT_LIMITS
      worker1.T_FLOAT_LIMITS
      worker1.T_ARRAY
      worker2.T_ALWAYS
      worker2.T_ON_CHANGE
      worker2.T_PARTIAL_LIMITS
      worker2.T_INT_LIMITS
      worker2.T_FLOAT_LIMITS
      worker2.T_STRING
      worker2.T_ARRAY
      worker2.T_BOOL
    }
  }

  system Flight: Deployment
}
