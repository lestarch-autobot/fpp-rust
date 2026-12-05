constant q1 = [ 1 , 2 ]
module Fw { port Time; port Log }
passive component C { event port eventOut
 time get port timeGetOut
 event E severity activity low format "x"
 event E2 severity activity low format "x" }
instance BBBB0: C base id 512
instance n1: C base id 256
instance BBAa2: C base id 512
instance Aa3: C base id 257
