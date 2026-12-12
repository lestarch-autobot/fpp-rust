module M { module template T() { constant a = 1 } }
module M2 { module M {} 
 expand M { constant k = 1 } }
