module template T(type Ty) {
  dictionary type D = Ty
  locate constant zz at "zz.fpp"
}
expand T(type U8)
