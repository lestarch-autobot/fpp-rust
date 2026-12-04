type FwSizeStoreType = U16
constant FW_FIXED_LENGTH_STRING_SIZE = 4+4
constant a = "a" + "b"
constant b = a + a + "\"\\"
constant c = "" + ""
constant d = "é" + "日本" + "\q"
array A = [2] string size 3 default [a, b]
array B = [2] string default d + c
