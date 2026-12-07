# every state handles the same signal twice
state machine M {
  signal s
  initial enter z033
  state z033 {
    on s enter z032
    on s enter z033
  }
  state z032 {
    on s enter z031
    on s enter z033
  }
  state z031 {
    on s enter z030
    on s enter z033
  }
  state z030 {
    on s enter z029
    on s enter z033
  }
  state z029 {
    on s enter z028
    on s enter z033
  }
  state z028 {
    on s enter z027
    on s enter z033
  }
  state z027 {
    on s enter z026
    on s enter z033
  }
  state z026 {
    on s enter z025
    on s enter z033
  }
  state z025 {
    on s enter z024
    on s enter z033
  }
  state z024 {
    on s enter z023
    on s enter z033
  }
  state z023 {
    on s enter z022
    on s enter z033
  }
  state z022 {
    on s enter z021
    on s enter z033
  }
  state z021 {
    on s enter z020
    on s enter z033
  }
  state z020 {
    on s enter z019
    on s enter z033
  }
  state z019 {
    on s enter z018
    on s enter z033
  }
  state z018 {
    on s enter z017
    on s enter z033
  }
  state z017 {
    on s enter z016
    on s enter z033
  }
  state z016 {
    on s enter z015
    on s enter z033
  }
  state z015 {
    on s enter z014
    on s enter z033
  }
  state z014 {
    on s enter z013
    on s enter z033
  }
  state z013 {
    on s enter z012
    on s enter z033
  }
  state z012 {
    on s enter z011
    on s enter z033
  }
  state z011 {
    on s enter z010
    on s enter z033
  }
  state z010 {
    on s enter z009
    on s enter z033
  }
  state z009 {
    on s enter z008
    on s enter z033
  }
  state z008 {
    on s enter z007
    on s enter z033
  }
  state z007 {
    on s enter z006
    on s enter z033
  }
  state z006 {
    on s enter z005
    on s enter z033
  }
  state z005 {
    on s enter z004
    on s enter z033
  }
  state z004 {
    on s enter z003
    on s enter z033
  }
  state z003 {
    on s enter z002
    on s enter z033
  }
  state z002 {
    on s enter z001
    on s enter z033
  }
  state z001 {
    on s enter z033
    on s enter z033
  }
}
