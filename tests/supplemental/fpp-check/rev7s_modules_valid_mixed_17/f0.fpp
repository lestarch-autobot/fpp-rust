# valid: one module per name, reopened in reverse order; definitions use each other across modules
module xAaAaAa {
  constant c = q4_long_name_for_ordering.d + 1
  type T = q6_long_name_for_ordering.U
}
module q4_long_name_for_ordering {
  constant c = q6_long_name_for_ordering.d + 1
  type T = q7_long_name_for_ordering.U
}
module q6_long_name_for_ordering {
  constant c = q7_long_name_for_ordering.d + 1
  type T = q3_long_name_for_ordering.U
}
module q7_long_name_for_ordering {
  constant c = q3_long_name_for_ordering.d + 1
  type T = xBBAaAa.U
}
module q3_long_name_for_ordering {
  constant c = xBBAaAa.d + 1
  type T = xBBAaBB.U
}
module xBBAaAa {
  constant c = xBBAaBB.d + 1
  type T = q5_long_name_for_ordering.U
}
module xBBAaBB {
  constant c = q5_long_name_for_ordering.d + 1
  type T = xBBBBAa.U
}
module q5_long_name_for_ordering {
  constant c = xBBBBAa.d + 1
  type T = xBBBBBB.U
}
module xBBBBAa {
  constant c = xBBBBBB.d + 1
  type T = q2_long_name_for_ordering.U
}
module xBBBBBB {
  constant c = q2_long_name_for_ordering.d + 1
  type T = q0_long_name_for_ordering.U
}
module q2_long_name_for_ordering {
  constant c = q0_long_name_for_ordering.d + 1
  type T = q1_long_name_for_ordering.U
}
module q0_long_name_for_ordering {
  constant c = q1_long_name_for_ordering.d + 1
  type T = q8_long_name_for_ordering.U
}
module q1_long_name_for_ordering {
  constant c = q8_long_name_for_ordering.d + 1
  type T = xAaAaBB.U
}
module q8_long_name_for_ordering {
  constant c = xAaAaBB.d + 1
  type T = xAaBBBB.U
}
module xAaAaBB {
  constant c = xAaBBBB.d + 1
  type T = xAaBBAa.U
}
module xAaBBBB {
  constant c = xAaBBAa.d + 1
  type T = xAaAaAa.U
}
module xAaBBAa {
  constant c = xAaAaAa.d + 1
  type T = q4_long_name_for_ordering.U
}
module xAaBBAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xAaBBBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xAaAaBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q8_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q1_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q0_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q2_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xBBBBBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xBBBBAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q5_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xBBAaBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xBBAaAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q3_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q7_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q6_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module q4_long_name_for_ordering {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
module xAaAaAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAa, q4_long_name_for_ordering, q6_long_name_for_ordering, q7_long_name_for_ordering, q3_long_name_for_ordering }
}
