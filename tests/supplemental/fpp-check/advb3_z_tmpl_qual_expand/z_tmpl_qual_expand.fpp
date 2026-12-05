module A { module template T { constant q = 1 } }
module B { expand A.T }
module C { expand B.T }
