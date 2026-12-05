type Q1
type Q2
type Q3
constant q4 = -(-1) + 2 * 3
constant q5 = (((1)))
constant q6 = {a=1}.a
port P
passive component C { sync input port i: [17] P
 output port o: [17] P
 match o with i }
instance Aa0x: C base id 256
instance n1x: C base id 512
instance BBBB2x: C base id 768
instance n3x: C base id 1024
instance AaAa4x: C base id 1280
instance BBBB5x: C base id 1536
instance n6x: C base id 1792
topology T {
 instance Aa0x
 instance n1x
 instance BBBB2x
 instance n3x
 instance AaAa4x
 instance BBBB5x
 instance n6x
 connections X {
  unmatched n1x.o[3] -> AaAa4x.i[5]
  unmatched AaAa4x.o[8] -> AaAa4x.i
  n3x.o -> n6x.i
  unmatched BBBB2x.o -> n6x.i[7]
  n6x.o -> n3x.i
  n3x.o -> BBBB2x.i
  BBBB2x.o -> BBBB5x.i
  AaAa4x.o -> BBBB5x.i
  n1x.o -> BBBB2x.i
  AaAa4x.o -> BBBB2x.i
  n6x.o -> BBBB5x.i
 }
}
constant q7 = [ 1 , 2 ]
module E8 {}
constant q9 = -(-1) + 2 * 3
constant q10 = {a=1}.a
