# a component imports an interface per name; every one duplicates a port
interface IxAaAaAaAa {
  sync input port pxAaAaAaAa: P
  sync input port dup: P
}
interface IxAaAaAaBB {
  sync input port pxAaAaAaBB: P
  sync input port dup: P
}
interface IxAaAaBBAa {
  sync input port pxAaAaBBAa: P
  sync input port dup: P
}
interface IxAaAaBBBB {
  sync input port pxAaAaBBBB: P
  sync input port dup: P
}
interface IxAaBBAaAa {
  sync input port pxAaBBAaAa: P
  sync input port dup: P
}
interface IxAaBBAaBB {
  sync input port pxAaBBAaBB: P
  sync input port dup: P
}
interface IxAaBBBBAa {
  sync input port pxAaBBBBAa: P
  sync input port dup: P
}
interface IxAaBBBBBB {
  sync input port pxAaBBBBBB: P
  sync input port dup: P
}
interface IxBBAaAaAa {
  sync input port pxBBAaAaAa: P
  sync input port dup: P
}
passive component C {
  import IxAaAaAaAa
  import IxAaAaAaBB
  import IxAaAaBBAa
  import IxAaAaBBBB
  import IxAaBBAaAa
  import IxAaBBAaBB
  import IxAaBBBBAa
  import IxAaBBBBBB
  import IxBBAaAaAa
}
