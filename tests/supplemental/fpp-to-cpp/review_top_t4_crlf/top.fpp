# Init specifiers: odd formatting, phases as arbitrary expressions, passive instances, empty code
module Svc { passive component Hub2 { output port o: [2] serial
  sync input port i: [2] serial } }
instance h: Svc.Hub2 base id 0x10 type "Odd::Type<int, 3>" at "weird path/Hub 2.hpp" {
  phase 0 """
      deep indent
    less
  tab	here
  """
  phase 25+25 """"""
  phase 100 """one line"""
  phase Phases.instances "single \"quoted\" string"
  phase -1 """
  negative phase
  """
  phase Phases.startTasks """


  blank lines around


  """
  phase 0x7FFFFFFF """
  // trailing spaces   
  if (x) { \\ backslash \" quote
    y("é");
  }
  """
}
instance h2: Svc.Hub2 base id 0x20 at "/~abs/path.hpp"
instance h3: Svc.Hub2 base id 0x30 type "T" {
  phase Phases.tearDownComponents """
  h3 teardown
  """
  phase Phases.freeThreads """
  h3 free
  """
}
instance a: N.Active base id 0x1000 queue size 3 stack size queueSize * 100 priority queueSize - 10 cpu queueSize / 5 {
  phase Phases.stopTasks """
  a stop
  """
  phase Phases.deinitComponents """
  a deinit
  """
}
module Deep { module Er {
deployment topology $topology {
  instance h3
  instance a
  instance h
  instance h2
  connections $connections {
    h.o -> h2.i
    h.o -> h3.i[1]
    h3.o[1] -> h.i[1]
    h2.o -> h2.i
  }
}
} }
