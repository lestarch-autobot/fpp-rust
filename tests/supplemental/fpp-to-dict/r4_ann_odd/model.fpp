@ 
@
@  two lead
@ trail   
@ tab	here
@ é 😀  
@ "q" \ \n
@ @ nested @< x
dictionary constant a = 1 @< post 
@< more post
@<
@< 

@ pre only blank follows

dictionary constant b = 2
dictionary constant c = 3 @<
dictionary enum E { @ x
 A @< y
 @< z
 B @< w
 }
 dictionary struct S { @ m1
 x: U8 @< p1
 y: U8 @< p2
}

passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut


}
instance c: C base id 0x100
deployment topology T {
  instance c

}
