@ An integer on the left of a floating-point number is not rounded to F32:
@ 16777217 + 0.0 is 16777217, so the two enumerated constants are equal.
enum E {
  A = 16777217 + 0.0
  B = 16777217
}
