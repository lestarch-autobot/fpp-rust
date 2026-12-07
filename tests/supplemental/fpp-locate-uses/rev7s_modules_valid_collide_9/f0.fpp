# valid: one module per name, reopened in reverse order; definitions use each other across modules
module xAaAaAaAa {
  constant c = xAaAaAaBB.d + 1
  type T = xAaAaBBAa.U
}
module xAaAaAaBB {
  constant c = xAaAaBBAa.d + 1
  type T = xAaAaBBBB.U
}
module xAaAaBBAa {
  constant c = xAaAaBBBB.d + 1
  type T = xAaBBAaAa.U
}
module xAaAaBBBB {
  constant c = xAaBBAaAa.d + 1
  type T = xAaBBAaBB.U
}
module xAaBBAaAa {
  constant c = xAaBBAaBB.d + 1
  type T = xAaBBBBAa.U
}
module xAaBBAaBB {
  constant c = xAaBBBBAa.d + 1
  type T = xAaBBBBBB.U
}
module xAaBBBBAa {
  constant c = xAaBBBBBB.d + 1
  type T = xBBAaAaAa.U
}
module xAaBBBBBB {
  constant c = xBBAaAaAa.d + 1
  type T = xAaAaAaAa.U
}
module xBBAaAaAa {
  constant c = xAaAaAaAa.d + 1
  type T = xAaAaAaBB.U
}
module xBBAaAaAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaBBBBBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaBBBBAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaBBAaBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaBBAaAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaAaBBBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaAaBBAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaAaAaBB {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
module xAaAaAaAa {
  constant d = 1
  type U = U32
  enum E { xAaAaAaAa, xAaAaAaBB, xAaAaBBAa, xAaAaBBBB, xAaBBAaAa }
}
