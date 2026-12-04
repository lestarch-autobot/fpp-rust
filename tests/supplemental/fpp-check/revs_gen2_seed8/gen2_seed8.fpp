module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Time}
constant K0 = 5
module M { constant K1 = 0x100
 module N { constant K2 = 3 }
 enum E2 { B = 2, C = 3 } }
enum E { A, B }
@ /"
passive component C0 { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 sync command X

}
#SPLIT
@ 𝔘𝔫𝔦;]^:日本語^éZ|
@ ~
instance i0: C0 base id 256 at ")@(λ→∀ß<-@>>" @< ,
@<  *{}
@< b9a^9.λ→∀*日本語 тест􏿿8>8Y//' $ác_{}Z.]^λ→∀1>]$X{}𝔘𝔫𝔦b(>'.^-λ→∀Z&,﻿$?@, /q!&|@$-|ZY;0;;>*/>/|$ ^😀(1𝔘𝔫𝔦Zá,ZßYcZ$Yc?@Y0@9^日本語𝔘𝔫𝔦😀-é😀`,>'Z1+9áá,($<|/q];>>+&<0cß,b8a😀1( >λ→∀$@ß]/'$(c?𝔘𝔫𝔦]`//b,:,<Z) ['~_>Z!&-a𝔘𝔫𝔦bb'!𝔘𝔫𝔦Za -*(Yтест(:-,á9&!|b++	</qZ>`[$9.#9.-1;ß8&?!﻿)a`-é>] 0á`𝔘𝔫𝔦Yß?9;X[/~X>)9'>9,&)!/qX;𝔘𝔫𝔦]-Y,﻿日本語	'-^ß|'日本語$ á)😀😀#(^*Y/;8|ß$😀`*!﻿ .😀<~)Y<
#SPLIT
@ c
instance i1: C0 base id K0*0+768 at "( $" {
  @ 
@ >X@|%d!	b,!
  phase 2 """
  XX /$@~Z-;
  line2 "quoted"
  """ @< |
@< )
@< !1)

} @< ~'a
@< 0a&
@< a
#SPLIT
@ `.`
@ ,
@  |<X-`{}:> 
instance i2: C0 base id 0x100 @< '@9-^.  8Z >01X@;тест'тест9aá$X[`;Yß%d)!;aé.Z1{}
#SPLIT
instance i3: C0 base id 512 at "ß!." {
} 
#SPLIT
@ 
instance i4: C0 base id (768) 
#SPLIT
@ ^<&
instance i5: C0 base id 256+0 {
  phase 10 "日本語"
  phase 11 ""
    phase 2 """
  
  line2 "quoted"
  """ @< 􏿿
@< ):_

} @< 
@< 
#SPLIT
instance i6: C0 base id 2*M.K1 at " " {
  phase 10 "/"
  @ 1)á^?#😀_ á
@ )
@ `
  phase M.K1 """
  9[😀) 日本語_**>
  line2 "quoted"
  """ @< '*9

} @< Z
@< +
