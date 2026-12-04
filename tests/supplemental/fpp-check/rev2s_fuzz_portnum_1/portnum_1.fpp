constant q1 = [ 1 , 2 ]
port P
passive component C { sync input port i: [8] P
 output port o: [8] P
 match o with i }
instance BBBB0x: C base id 256
instance n1x: C base id 512
instance BB2x: C base id 768
instance BB3x: C base id 1024
instance Aa4x: C base id 1280
instance n5x: C base id 1536
instance Aa6x: C base id 1792
topology T {
 instance BBBB0x
 instance n1x
 instance BB2x
 instance BB3x
 instance Aa4x
 instance n5x
 instance Aa6x
 connections X {
  n5x.o -> n1x.i
  Aa6x.o -> BB3x.i
  n5x.o -> n1x.i
  unmatched BB3x.o -> Aa6x.i
  n5x.o -> n5x.i[2]
  n5x.o -> Aa4x.i
  n5x.o[3] -> n1x.i
  Aa4x.o[1] -> Aa6x.i
  n5x.o[2] -> n1x.i[0]
 }
}
module E2 {}
constant q3 = -(-1) + 2 * 3
module E4 {}
constant q5 = {a=1}.a
