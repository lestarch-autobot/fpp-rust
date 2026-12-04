@ annotation with "quotes" \ backslash 	tab é 日本 😀
dictionary constant s00 = "plain" @< post annotation <>&'
dictionary constant s01 = "q\"q"
dictionary constant s02 = "b\\b"
dictionary constant s03 = "é日本😀"
dictionary constant s04 = "\n"
dictionary constant s05 = """
multi
  line "x" \q 	tab
"""
dictionary constant s06 = ""
dictionary constant s07 = "/</script>&'"
dictionary constant s08 = "\q\z"
dictionary constant s09 = "  "
dictionary constant s10 = " "
dictionary constant s11 = "‎‏"
dictionary constant s12 = "𝄞 surrogate pair"
dictionary constant s13 = "a\\\"b"
dictionary constant s14 = "a\tb"
dictionary enum E { A = 1 @< tricky "ann" \n
  B = 2 }
@ struct é
dictionary struct S { @ member ann "q"
  x: string size 3 format "{} \"q\" é"
  y: F32 format "{.3f}"
  z: U8 format "{x}"
  w: [2] I16 format "{c} % %%"
}
deployment topology T {}
