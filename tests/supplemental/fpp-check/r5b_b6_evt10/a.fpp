enum E { A }
passive component C { event E severity warning low format "x" throttle E.A every { seconds = E.A } }
