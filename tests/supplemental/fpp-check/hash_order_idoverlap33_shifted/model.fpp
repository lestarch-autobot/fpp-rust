constant pad = [1, 2, 3]
enum E { A, B }
module Fw { port Cmd
 port CmdReg
 port CmdResponse }
passive component C { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 sync command X
 sync command Y }
instance i0: C base id 768
instance i1: C base id 256
instance i2: C base id 768
instance i3: C base id 256
instance i4: C base id 512
instance i5: C base id 512
instance i6: C base id 768
instance i7: C base id 768
instance i8: C base id 768
instance i9: C base id 256
instance i10: C base id 768
instance i11: C base id 768
instance i12: C base id 768
instance i13: C base id 512
instance i14: C base id 768
instance i15: C base id 768
instance i16: C base id 512
instance i17: C base id 512
instance i18: C base id 512
instance i19: C base id 768
instance i20: C base id 768
instance i21: C base id 256
instance i22: C base id 512
instance i23: C base id 512
instance i24: C base id 512
instance i25: C base id 768
instance i26: C base id 512
instance i27: C base id 256
instance i28: C base id 768
instance i29: C base id 768
instance i30: C base id 768
instance i31: C base id 768
instance i32: C base id 512
