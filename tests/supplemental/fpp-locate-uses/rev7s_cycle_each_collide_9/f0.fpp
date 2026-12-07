# one use cycle through every constant, and a self cycle per type
constant xAaAaAaAa = xAaAaAaBB + 1
constant xAaAaAaBB = xAaAaBBAa + 1
constant xAaAaBBAa = xAaAaBBBB + 1
constant xAaAaBBBB = xAaBBAaAa + 1
constant xAaBBAaAa = xAaBBAaBB + 1
constant xAaBBAaBB = xAaBBBBAa + 1
constant xAaBBBBAa = xAaBBBBBB + 1
constant xAaBBBBBB = xBBAaAaAa + 1
constant xBBAaAaAa = xAaAaAaAa + 1
