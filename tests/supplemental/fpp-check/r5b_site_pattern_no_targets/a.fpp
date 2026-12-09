module Fw { port Time }
passive component C { time get port t }
instance c: C base id 1
topology T { instance c
 time connections instance c }
