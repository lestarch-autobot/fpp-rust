type Q1
type Q2
type Q3
constant q4 = -(-1) + 2 * 3
constant q5 = (((1)))
constant q6 = {a=1}.a
state machine SM {
 guard g
 initial enter n0
 choice n0 { if g enter Aa10 else enter n8 }
 choice Aa1 { if g enter n2 else enter n7 }
 choice n2 { if g enter n12 else enter BBBB6 }
 choice BBBB3 { if g enter BB11 else enter n8 }
 choice n4 { if g enter n12 else enter AaAa5 }
 choice AaAa5 { if g enter n12 else enter n9 }
 choice BBBB6 { if g enter AaAa5 else enter AaAa5 }
 choice n7 { if g enter n7 else enter n2 }
 choice n8 { if g enter n12 else enter BBBB6 }
 choice n9 { if g enter BB11 else enter BB11 }
 choice Aa10 { if g enter n7 else enter Aa10 }
 choice BB11 { if g enter n8 else enter BBBB3 }
 choice n12 { if g enter n7 else enter n4 }
}
constant q7 = [ 1 , 2 ]
constant q8 = [ 1 , 2 ]
constant q9 = -(-1) + 2 * 3
