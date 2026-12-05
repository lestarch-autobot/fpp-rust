@ pre
constant a = {x = 1, y = [ 1, 2 ], z = { q = "s" }}.x @< post
locate constant b at "b.fpp"; locate instance M.i at "c.fpp"
type T; type U = M.N.T
module M { instance i: C base id 0x100 \
  queue size 10 stack size 1 priority 2 cpu 3 {
    phase 1 """
    code
    """
  }
}
