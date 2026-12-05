port P
active component A {
async input port p: P }
queued component Q {
async input port p: P }
passive component S { }
instance a: A base id 0x100 queue size 10 stack size 1024 priority 5 cpu 1
instance q: Q base id 0x200 queue size 10
instance s: S base id 0x300
instance a2: A base id 0x400 type "Foo" at "foo.hpp" queue size 1 {
phase 0 """ code """
phase 1 "x" }
