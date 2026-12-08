port P
interface I { sync input port i: P  output port o: P }
interface J { import I  guarded input port i: P }
passive component A { import I  import I }
