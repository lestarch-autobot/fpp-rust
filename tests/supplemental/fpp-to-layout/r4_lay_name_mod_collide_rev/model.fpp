module M { module N { topology T { instance a
 instance b
 connections H { a.pOut[1] -> b.pIn[1] } } } }
module M_N { topology T { instance a
 instance b
 connections G { a.pOut[2] -> b.pIn[2] } } }
