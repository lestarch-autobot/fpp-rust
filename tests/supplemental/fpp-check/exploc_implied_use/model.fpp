module template T(constant baseId: U32) {
  passive component C {
    sync command DoIt
    command reg port cmdRegOut
    command recv port cmdIn
    command resp port cmdResponseOut
  }
  instance c: C base id baseId
}
expand T(constant 0x100)
