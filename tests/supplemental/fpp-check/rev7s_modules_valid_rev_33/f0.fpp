# valid: one module per name, reopened in reverse order; definitions use each other across modules
module z033 {
  constant c = z032.d + 1
  type T = z031.U
}
module z032 {
  constant c = z031.d + 1
  type T = z030.U
}
module z031 {
  constant c = z030.d + 1
  type T = z029.U
}
module z030 {
  constant c = z029.d + 1
  type T = z028.U
}
module z029 {
  constant c = z028.d + 1
  type T = z027.U
}
module z028 {
  constant c = z027.d + 1
  type T = z026.U
}
module z027 {
  constant c = z026.d + 1
  type T = z025.U
}
module z026 {
  constant c = z025.d + 1
  type T = z024.U
}
module z025 {
  constant c = z024.d + 1
  type T = z023.U
}
module z024 {
  constant c = z023.d + 1
  type T = z022.U
}
module z023 {
  constant c = z022.d + 1
  type T = z021.U
}
module z022 {
  constant c = z021.d + 1
  type T = z020.U
}
module z021 {
  constant c = z020.d + 1
  type T = z019.U
}
module z020 {
  constant c = z019.d + 1
  type T = z018.U
}
module z019 {
  constant c = z018.d + 1
  type T = z017.U
}
module z018 {
  constant c = z017.d + 1
  type T = z016.U
}
module z017 {
  constant c = z016.d + 1
  type T = z015.U
}
module z016 {
  constant c = z015.d + 1
  type T = z014.U
}
module z015 {
  constant c = z014.d + 1
  type T = z013.U
}
module z014 {
  constant c = z013.d + 1
  type T = z012.U
}
module z013 {
  constant c = z012.d + 1
  type T = z011.U
}
module z012 {
  constant c = z011.d + 1
  type T = z010.U
}
module z011 {
  constant c = z010.d + 1
  type T = z009.U
}
module z010 {
  constant c = z009.d + 1
  type T = z008.U
}
module z009 {
  constant c = z008.d + 1
  type T = z007.U
}
module z008 {
  constant c = z007.d + 1
  type T = z006.U
}
module z007 {
  constant c = z006.d + 1
  type T = z005.U
}
module z006 {
  constant c = z005.d + 1
  type T = z004.U
}
module z005 {
  constant c = z004.d + 1
  type T = z003.U
}
module z004 {
  constant c = z003.d + 1
  type T = z002.U
}
module z003 {
  constant c = z002.d + 1
  type T = z001.U
}
module z002 {
  constant c = z001.d + 1
  type T = z033.U
}
module z001 {
  constant c = z033.d + 1
  type T = z032.U
}
module z001 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z002 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z003 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z004 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z005 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z006 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z007 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z008 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z009 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z010 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z011 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z012 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z013 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z014 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z015 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z016 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z017 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z018 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z019 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z020 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z021 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z022 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z023 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z024 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z025 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z026 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z027 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z028 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z029 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z030 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z031 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z032 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
module z033 {
  constant d = 1
  type U = U32
  enum E { z033, z032, z031, z030, z029 }
}
