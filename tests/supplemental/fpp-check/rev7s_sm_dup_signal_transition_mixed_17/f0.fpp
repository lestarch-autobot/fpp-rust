# every state handles the same signal twice
state machine M {
  signal s
  initial enter xAaAaAa
  state xAaAaAa {
    on s enter q4_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q4_long_name_for_ordering {
    on s enter q6_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q6_long_name_for_ordering {
    on s enter q7_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q7_long_name_for_ordering {
    on s enter q3_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q3_long_name_for_ordering {
    on s enter xBBAaAa
    on s enter xAaAaAa
  }
  state xBBAaAa {
    on s enter xBBAaBB
    on s enter xAaAaAa
  }
  state xBBAaBB {
    on s enter q5_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q5_long_name_for_ordering {
    on s enter xBBBBAa
    on s enter xAaAaAa
  }
  state xBBBBAa {
    on s enter xBBBBBB
    on s enter xAaAaAa
  }
  state xBBBBBB {
    on s enter q2_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q2_long_name_for_ordering {
    on s enter q0_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q0_long_name_for_ordering {
    on s enter q1_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q1_long_name_for_ordering {
    on s enter q8_long_name_for_ordering
    on s enter xAaAaAa
  }
  state q8_long_name_for_ordering {
    on s enter xAaAaBB
    on s enter xAaAaAa
  }
  state xAaAaBB {
    on s enter xAaBBBB
    on s enter xAaAaAa
  }
  state xAaBBBB {
    on s enter xAaBBAa
    on s enter xAaAaAa
  }
  state xAaBBAa {
    on s enter xAaAaAa
    on s enter xAaAaAa
  }
}
