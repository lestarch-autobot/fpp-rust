# fpp-depend: a located file that does not exist, one that includes a file
# that does not exist, and the input file itself
locate constant a at "deps/missing.fpp"
locate constant b at "deps/includes_missing.fpp"
locate constant c at "dependencies.fpp"
constant x = a + b + c
