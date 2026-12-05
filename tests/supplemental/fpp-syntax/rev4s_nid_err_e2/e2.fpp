passive component C {
  async command X(a: U32, b: M.N.T) opcode 0x10 priority 3 drop
  event E(a: U32) severity warning high id 1 format "x {}" throttle 3 every {seconds=1
}
