# every state handles the same signal twice
state machine M {
  signal s
  initial enter xAaAaAaAa
  state xAaAaAaAa {
    on s enter xAaAaAaBB
    on s enter xAaAaAaAa
  }
  state xAaAaAaBB {
    on s enter xAaAaBBAa
    on s enter xAaAaAaAa
  }
  state xAaAaBBAa {
    on s enter xAaAaBBBB
    on s enter xAaAaAaAa
  }
  state xAaAaBBBB {
    on s enter xAaBBAaAa
    on s enter xAaAaAaAa
  }
  state xAaBBAaAa {
    on s enter xAaBBAaBB
    on s enter xAaAaAaAa
  }
  state xAaBBAaBB {
    on s enter xAaBBBBAa
    on s enter xAaAaAaAa
  }
  state xAaBBBBAa {
    on s enter xAaBBBBBB
    on s enter xAaAaAaAa
  }
  state xAaBBBBBB {
    on s enter xBBAaAaAa
    on s enter xAaAaAaAa
  }
  state xBBAaAaAa {
    on s enter xAaAaAaAa
    on s enter xAaAaAaAa
  }
}
