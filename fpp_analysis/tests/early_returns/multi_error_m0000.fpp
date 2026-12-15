module W0 {
locate instance i at "incorrect.fpp"

passive component C {

}

instance i: C base id 0x100

}
module W1 {
module M {

  topology T {

    instance M

  }

}

}
