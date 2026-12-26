module A { passive component C {
 event port logOut
 text event port logTextOut
 time get port timeGet
 event E(n: U32) severity activity low format "n {f"
 } }
