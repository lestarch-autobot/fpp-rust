passive component P {}
active component A { async input port p: Q }
queued component Qc { async input port p: [2] Q drop; sync input port q: Q }
port Q
module AA { module B { module C { passive component D { } } } }
