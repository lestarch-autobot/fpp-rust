
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  telemetry t0: U8
  telemetry t1: U8
  telemetry t2: U8
  telemetry t3: U8
  telemetry t4: U8
  telemetry t5: U8
  telemetry t6: U8
  telemetry t7: U8
  telemetry t8: U8
  telemetry t9: U8
  telemetry t10: U8
  telemetry t11: U8
  telemetry t12: U8
  telemetry t13: U8
  telemetry t14: U8
  telemetry t15: U8
  telemetry t16: U8
  telemetry t17: U8
  telemetry t18: U8
  telemetry t19: U8
  telemetry t20: U8
  telemetry t21: U8
  telemetry t22: U8
  telemetry t23: U8
  telemetry t24: U8
  telemetry t25: U8
  telemetry t26: U8
  telemetry t27: U8
  telemetry t28: U8
  telemetry t29: U8
}
instance c: C base id 0x100
deployment topology T {
 instance c
 telemetry packets Aa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets AaAa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets AaBB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BBAa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BBBB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets AaAaAa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets AaAaBB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets AaBBAa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets AaBBBB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BBAaAa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BBAaBB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BBBBAa {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
 telemetry packets BBBBBB {
  packet Aa id 0 group 0 { c.t0 }
  packet BB id 2053 group 1 { c.t1 }
  packet AaAa id 4106 group 2 { c.t2 }
  packet AaBB id 6159 group 0 { c.t3 }
  packet BBAa id 8212 group 1 { c.t4 }
  packet BBBB id 10265 group 2 { c.t5 }
  packet AaAaAa id 12318 group 0 { c.t6 }
  packet AaAaBB id 14371 group 1 { c.t7 }
  packet AaBBAa id 16424 group 2 { c.t8 }
  packet AaBBBB id 18477 group 0 { c.t9 }
  packet BBAaAa id 20530 group 1 { c.t10 }
  packet BBAaBB id 22583 group 2 { c.t11 }
  packet BBBBAa id 24636 group 0 { c.t12 }
  packet BBBBBB id 26689 group 1 { c.t13 }
  packet AaAaAaAa id 28742 group 2 { c.t14 }
  packet AaAaAaBB id 30795 group 0 { c.t15 }
  packet AaAaBBAa id 32848 group 1 { c.t16 }
  packet AaAaBBBB id 34901 group 2 { c.t17 }
  packet AaBBAaAa id 36954 group 0 { c.t18 }
  packet AaBBAaBB id 39007 group 1 { c.t19 }
  packet AaBBBBAa id 41060 group 2 { c.t20 }
  packet AaBBBBBB id 43113 group 0 { c.t21 }
  packet BBAaAaAa id 45166 group 1 { c.t22 }
  packet BBAaAaBB id 47219 group 2 { c.t23 }
  packet BBAaBBAa id 49272 group 0 { c.t24 }
  packet BBAaBBBB id 51325 group 1 { c.t25 }
  packet BBBBAaAa id 53378 group 2 { c.t26 }
  packet BBBBAaBB id 55431 group 0 { c.t27 }
  packet BBBBBBAa id 57484 group 1 { c.t28 }
  packet BBBBBBBB id 59537 group 2 { c.t29 }
 }
}
