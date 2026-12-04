port P
interface Top {
  import J4
  import J2
  import J3
  import J1
  import J0
}
interface J0_a { sync input port qJ0: P }
interface J0 {
  sync input port qJ0: P
  import J0_a
}
interface J1_a { sync input port qJ1: P }
interface J1 {
  sync input port qJ1: P
  import J1_a
}
interface J2_a { sync input port qJ2: P }
interface J2 {
  sync input port qJ2: P
  import J2_a
}
interface J3_a { sync input port qJ3: P }
interface J3 {
  sync input port qJ3: P
  import J3_a
}
interface J4_a { sync input port qJ4: P }
interface J4 {
  sync input port qJ4: P
  import J4_a
}
