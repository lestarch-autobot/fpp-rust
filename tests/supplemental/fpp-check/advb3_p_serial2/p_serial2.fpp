active component C {
  async input port a: serial priority 3 hook
  output port c: serial
  guarded input port b: serial drop
}
