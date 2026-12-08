constant s = { seconds = 4294967295, useconds = 999999 }
struct S { seconds: U32, useconds: U32 }
constant t: S = { seconds = 1 }
passive component C { event E severity warning low format "x" throttle 1 every s
 event F severity warning low format "x" throttle 1 every t
 event G severity warning low format "x" throttle 65536 }
