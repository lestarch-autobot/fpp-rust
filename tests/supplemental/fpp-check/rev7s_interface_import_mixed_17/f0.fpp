# a component imports an interface per name; every one duplicates a port
interface IxAaAaAa {
  sync input port pxAaAaAa: P
  sync input port dup: P
}
interface Iq4_long_name_for_ordering {
  sync input port pq4_long_name_for_ordering: P
  sync input port dup: P
}
interface Iq6_long_name_for_ordering {
  sync input port pq6_long_name_for_ordering: P
  sync input port dup: P
}
interface Iq7_long_name_for_ordering {
  sync input port pq7_long_name_for_ordering: P
  sync input port dup: P
}
interface Iq3_long_name_for_ordering {
  sync input port pq3_long_name_for_ordering: P
  sync input port dup: P
}
interface IxBBAaAa {
  sync input port pxBBAaAa: P
  sync input port dup: P
}
interface IxBBAaBB {
  sync input port pxBBAaBB: P
  sync input port dup: P
}
interface Iq5_long_name_for_ordering {
  sync input port pq5_long_name_for_ordering: P
  sync input port dup: P
}
interface IxBBBBAa {
  sync input port pxBBBBAa: P
  sync input port dup: P
}
interface IxBBBBBB {
  sync input port pxBBBBBB: P
  sync input port dup: P
}
interface Iq2_long_name_for_ordering {
  sync input port pq2_long_name_for_ordering: P
  sync input port dup: P
}
interface Iq0_long_name_for_ordering {
  sync input port pq0_long_name_for_ordering: P
  sync input port dup: P
}
interface Iq1_long_name_for_ordering {
  sync input port pq1_long_name_for_ordering: P
  sync input port dup: P
}
interface Iq8_long_name_for_ordering {
  sync input port pq8_long_name_for_ordering: P
  sync input port dup: P
}
interface IxAaAaBB {
  sync input port pxAaAaBB: P
  sync input port dup: P
}
interface IxAaBBBB {
  sync input port pxAaBBBB: P
  sync input port dup: P
}
interface IxAaBBAa {
  sync input port pxAaBBAa: P
  sync input port dup: P
}
passive component C {
  import IxAaAaAa
  import Iq4_long_name_for_ordering
  import Iq6_long_name_for_ordering
  import Iq7_long_name_for_ordering
  import Iq3_long_name_for_ordering
  import IxBBAaAa
  import IxBBAaBB
  import Iq5_long_name_for_ordering
  import IxBBBBAa
  import IxBBBBBB
  import Iq2_long_name_for_ordering
  import Iq0_long_name_for_ordering
  import Iq1_long_name_for_ordering
  import Iq8_long_name_for_ordering
  import IxAaAaBB
  import IxAaBBBB
  import IxAaBBAa
}
