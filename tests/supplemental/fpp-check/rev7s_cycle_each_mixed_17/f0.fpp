# one use cycle through every constant, and a self cycle per type
constant xAaAaAa = q4_long_name_for_ordering + 1
constant q4_long_name_for_ordering = q6_long_name_for_ordering + 1
constant q6_long_name_for_ordering = q7_long_name_for_ordering + 1
constant q7_long_name_for_ordering = q3_long_name_for_ordering + 1
constant q3_long_name_for_ordering = xBBAaAa + 1
constant xBBAaAa = xBBAaBB + 1
constant xBBAaBB = q5_long_name_for_ordering + 1
constant q5_long_name_for_ordering = xBBBBAa + 1
constant xBBBBAa = xBBBBBB + 1
constant xBBBBBB = q2_long_name_for_ordering + 1
constant q2_long_name_for_ordering = q0_long_name_for_ordering + 1
constant q0_long_name_for_ordering = q1_long_name_for_ordering + 1
constant q1_long_name_for_ordering = q8_long_name_for_ordering + 1
constant q8_long_name_for_ordering = xAaAaBB + 1
constant xAaAaBB = xAaBBBB + 1
constant xAaBBBB = xAaBBAa + 1
constant xAaBBAa = xAaAaAa + 1
