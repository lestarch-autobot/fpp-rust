port P

queued component C {

  async input port p: P

}

instance c: C base id 0x100 \
  queue size 99999999999999999999999999999999999999999999 \
  priority 10
