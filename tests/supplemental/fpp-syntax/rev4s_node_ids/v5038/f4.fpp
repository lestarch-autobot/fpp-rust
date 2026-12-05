module M {
array A5 = [1] string size 6
}
module M {
instance i32: BBC19 base id 0x90000
}
module K {
instance i40: M.C18 base id 0x110000 queue size 10
}
module M {
module N {
interface If15 {
  sync input port x2i0: M.N.P12
  output port x2o1: [1] M.N.P9
  guarded input port x2i2: [3] M.P7
  output port x2o3: [6] P11
  output port x2o4: [3] M.N.P9
  output port x2o5: [2] M.N.P9
  guarded input port x2i6: [2] M.P7
}
}
}
module M {
deployment topology Top58 {
  instance i30
  instance M.N.i48
  instance M.i34
  instance K.i40
  instance M.Aai49
  instance K.i46
  instance M.i32
  instance M.i25
  instance i31
  instance M.N.i56
  instance BBi52
  instance i28
  instance M.i43
  instance M.i33
  instance M.i26
  instance M.i44
  instance i57
  instance M.N.i41
  instance K.i39
  instance M.N.i54
  instance M.i36
  instance K.i35
  instance M.Aai38
  instance M.i29
  instance i47
  instance M.BBi50
  instance K.i55
  instance K.i51
  instance M.i27
  instance i37
  instance K.BBi24
  instance M.i45
  instance M.i53
  instance K.i42
  connections G0 {
    M.Aai38.po3 -> M.i43.pi22
    M.N.i56.po2 -> K.i35.pi15[0]
    M.N.i48.po0 -> K.i55.pi1[1]
    K.i55.po3[0] -> M.N.i56.pi3
    M.BBi50.po2 -> M.N.i54.pi25
    BBi52.po1 -> M.N.i54.pi33[1]
    M.i26.po2 -> M.N.i48.x2i0
    M.i25.po6 -> M.N.i54.pi15
    K.i46.po1 -> i31.pi33[1]
    M.i25.po1[0] -> K.i42.pi24[0]
    M.i43.po25[0] -> K.i39.pi3
    K.i39.po2 -> M.i36.pi2
  }
  telemetry packets PS0 {
    packet Pk0 group 2 {
      M.i43.ch7
      i57.ch27
      M.N.i41.ch25
      i31.ch27
      K.i51.ch16
      K.i46.ch15
      i37.ch1
      M.i53.ch2
      K.i46.ch25
      M.Aai38.ch28
      M.i29.ch9
      M.Aai49.ch2
      M.Aai49.ch1
      M.i29.ch23
      i47.ch13
      M.BBi50.ch18
      K.i40.ch25
      K.i51.ch26
      i30.ch25
      i30.ch23
      i28.ch1
      i37.ch4
      i37.ch19
      M.N.i54.ch8
      K.i46.ch11
      i30.ch3
      i30.ch18
      K.i55.ch25
      M.i43.ch28
      M.N.i56.ch10
      M.i25.ch0
      M.i29.ch18
      K.i46.ch6
      M.i44.ch17
      i57.ch17
      M.i44.ch28
      M.i29.ch27
      K.i42.ch25
      M.N.i56.ch27
      K.i40.ch28
      M.i27.ch20
      M.i45.ch3
      i37.ch25
      i57.ch21
      K.i55.ch30
      M.Aai49.ch31
      M.N.i41.ch4
      M.Aai49.ch15
      i47.ch8
      M.i44.ch30
      M.N.i54.ch13
      M.Aai49.ch19
      K.i39.ch29
      M.i44.ch23
      M.BBi50.ch15
      K.i55.ch31
      i57.ch11
      M.i44.ch5
      K.i39.ch11
      M.i26.ch30
      M.i44.ch24
      M.i43.ch24
      K.i51.ch32
      M.N.i56.ch28
      i57.ch15
      K.i46.ch12
      i47.ch15
      M.i27.ch8
      M.N.i48.ch3
      K.i51.ch25
      M.i44.ch19
      M.i44.ch18
      i57.ch1
      i37.ch17
      K.i46.ch32
      i28.ch12
      M.N.i48.ch18
      K.i46.ch16
      M.Aai38.ch5
      K.i55.ch9
      M.i26.ch9
      M.N.i54.ch24
      K.i42.ch4
      M.N.i48.ch5
      M.i33.ch23
      K.i55.ch10
      i47.ch9
      M.i26.ch22
      M.Aai38.ch4
      K.i39.ch21
      M.N.i41.ch12
      K.i39.ch7
      M.Aai49.ch0
      BBi52.ch31
      M.N.i48.ch26
      M.i44.ch2
      K.BBi24.ch11
      M.i44.ch21
      M.BBi50.ch30
      M.i29.ch29
      M.i29.ch10
      i57.ch18
      M.i27.ch21
      i28.ch17
      M.i45.ch15
      i28.ch4
      M.N.i56.ch26
    }
    packet Pk1 group 3 {
      K.i51.ch2
      M.N.i56.ch6
      M.i34.ch0
      M.BBi50.ch13
      M.i43.ch16
      M.i27.ch30
      M.i27.ch6
      i57.ch9
      M.N.i56.ch9
      K.BBi24.ch16
      M.i45.ch12
      M.i43.ch1
      K.BBi24.ch1
      BBi52.ch3
      i31.ch19
      M.N.i56.ch22
      i28.ch33
      K.i55.ch5
      M.i43.ch6
      M.i43.ch26
      i37.ch24
      M.N.i48.ch12
      M.i36.ch3
      M.N.i41.ch0
      K.i42.ch5
      M.i33.ch3
      K.i46.ch27
      i57.ch24
      M.i45.ch8
      M.i29.ch3
      i28.ch0
      M.N.i41.ch15
      K.i51.ch3
      M.N.i56.ch16
      K.i46.ch13
      K.i55.ch0
      M.Aai49.ch25
      i31.ch17
      i47.ch30
      M.i33.ch14
      BBi52.ch29
      K.i46.ch21
      M.Aai38.ch12
      K.i46.ch1
      K.i39.ch17
      M.i33.ch6
      M.i27.ch19
      M.N.i56.ch33
      K.i40.ch14
      M.N.i48.ch14
      i47.ch17
      M.i29.ch14
      M.N.i56.ch0
      M.N.i56.ch2
      K.i39.ch28
      M.BBi50.ch20
      i57.ch30
      M.N.i48.ch1
      K.i40.ch0
      M.i26.ch12
      K.i40.ch33
      M.BBi50.ch23
      M.i29.ch24
      M.Aai49.ch10
      M.i29.ch25
      M.N.i54.ch29
      K.i51.ch12
      M.i33.ch10
      K.i55.ch19
      K.i42.ch15
      K.i42.ch0
      M.N.i54.ch20
      M.i33.ch4
      i30.ch17
      K.BBi24.ch23
      BBi52.ch15
      i57.ch26
      K.i42.ch28
      i30.ch29
      i31.ch18
      M.i43.ch13
      K.i42.ch1
      K.i40.ch23
      M.N.i41.ch6
      K.BBi24.ch32
      M.i26.ch26
      M.i29.ch2
      i28.ch26
      M.i44.ch12
      K.i55.ch27
      M.N.i56.ch12
      M.i33.ch16
      K.i55.ch29
      i30.ch6
      i47.ch16
      M.i44.ch1
      M.i45.ch10
      M.i43.ch8
      K.i39.ch0
      K.i51.ch29
      M.N.i56.ch20
      K.BBi24.ch18
      K.i40.ch22
      i37.ch31
      i28.ch29
      K.i35.ch3
      i28.ch15
      K.i46.ch1
    }
    packet Pk2 group 3 {
      i57.ch28
      M.i45.ch6
      M.i27.ch26
      M.N.i41.ch13
      K.i51.ch13
      M.i25.ch1
      K.i55.ch14
      K.i39.ch3
      M.i45.ch22
      i47.ch20
      M.N.i41.ch16
      K.i42.ch14
      K.i39.ch2
      K.i39.ch16
      M.BBi50.ch8
      K.i40.ch9
      i30.ch24
      K.i35.ch2
      M.Aai38.ch3
      M.BBi50.ch25
      i31.ch23
      K.i39.ch27
      M.i27.ch24
      M.i29.ch6
      M.Aai49.ch21
      M.i34.ch3
      K.BBi24.ch29
      K.i55.ch22
      M.N.i56.ch31
      M.i33.ch2
      K.BBi24.ch33
      i31.ch31
      M.Aai38.ch2
      K.i51.ch22
      K.BBi24.ch28
      i37.ch27
      M.i44.ch13
      K.i55.ch16
      K.BBi24.ch6
      BBi52.ch5
      K.BBi24.ch0
      i47.ch2
      M.N.i41.ch21
      K.i46.ch9
      M.N.i54.ch28
      K.i46.ch18
      BBi52.ch33
      M.i26.ch33
      K.i40.ch20
      M.i27.ch3
      i47.ch18
      K.i35.ch1
      K.i42.ch2
      K.i39.ch26
      i28.ch24
      M.i32.ch4
      K.i40.ch6
      K.i40.ch11
      M.Aai38.ch23
      i47.ch33
      M.N.i41.ch30
      K.i46.ch28
      M.i26.ch27
      M.i45.ch2
      M.BBi50.ch33
      K.i46.ch22
      i47.ch10
      M.i27.ch0
      M.i26.ch21
      M.i45.ch14
      K.i51.ch9
      M.Aai49.ch24
      M.Aai38.ch8
      M.i29.ch4
      K.i39.ch14
      K.i40.ch32
      i47.ch1
      M.i27.ch1
      M.N.i48.ch32
      M.i33.ch32
      M.N.i48.ch10
      i37.ch33
      BBi52.ch32
      K.i39.ch23
      M.i26.ch1
      M.N.i56.ch5
      M.BBi50.ch17
      M.N.i48.ch33
      M.Aai38.ch19
      i57.ch3
      M.N.i48.ch16
      M.i43.ch20
      i57.ch0
      i28.ch25
      M.BBi50.ch22
      M.i29.ch11
      M.i26.ch32
      M.Aai38.ch7
      M.Aai49.ch30
      i47.ch5
      i30.ch31
      BBi52.ch6
      M.N.i41.ch32
      K.BBi24.ch9
      M.Aai49.ch26
      i31.ch22
      M.N.i54.ch16
    }
    packet Pk3 group 2 {
      M.i43.ch22
      K.i40.ch27
      M.Aai38.ch13
      K.i39.ch6
      M.i43.ch29
      i47.ch0
      i37.ch21
      i47.ch31
      M.Aai38.ch18
      M.i27.ch4
      K.i42.ch19
      K.i42.ch32
      i57.ch16
      i30.ch0
      M.i44.ch9
      M.i44.ch11
      K.i39.ch8
      M.N.i54.ch19
      M.N.i54.ch10
      M.i43.ch31
      i28.ch5
      M.BBi50.ch4
      M.Aai49.ch28
      K.i39.ch30
      i37.ch22
      K.i55.ch33
      M.i43.ch14
      K.i40.ch1
      M.i27.ch7
      M.N.i48.ch24
      M.i43.ch32
      M.i26.ch19
      K.i42.ch30
      K.i51.ch30
      M.i26.ch25
      i28.ch30
      M.Aai49.ch13
      M.i45.ch29
      K.i51.ch5
      M.i27.ch10
      M.Aai38.ch31
      K.i46.ch3
      M.N.i56.ch17
      M.i44.ch20
      M.i33.ch0
      K.i42.ch22
      M.BBi50.ch1
      BBi52.ch16
      M.i29.ch31
      M.i29.ch5
      M.i53.ch3
      M.Aai49.ch7
      i37.ch30
      M.N.i56.ch13
      M.N.i56.ch21
      M.N.i41.ch18
      K.i40.ch8
      i37.ch28
      M.N.i41.ch3
      M.i44.ch15
      M.BBi50.ch16
      i31.ch26
      K.i40.ch24
      M.N.i48.ch4
      i28.ch8
      M.i45.ch28
      i37.ch0
      M.i27.ch11
      K.i51.ch24
      BBi52.ch7
      M.i26.ch7
      M.N.i54.ch30
      i57.ch7
      M.i26.ch4
      K.i42.ch31
      i57.ch6
      M.i26.ch28
      i31.ch16
      M.BBi50.ch10
      M.i26.ch16
      K.BBi24.ch10
      M.i27.ch15
      M.N.i41.ch22
      M.i32.ch3
      K.BBi24.ch14
      i30.ch1
      M.i33.ch8
      K.i42.ch10
      K.i40.ch10
      K.i51.ch23
      M.i33.ch20
      i57.ch32
      K.BBi24.ch2
      M.i44.ch6
      M.N.i41.ch17
      M.BBi50.ch0
      K.i40.ch29
      K.BBi24.ch17
      M.N.i54.ch1
      K.i46.ch20
      M.Aai49.ch6
      i30.ch19
      i37.ch10
      i47.ch22
      i37.ch20
      M.Aai49.ch12
      K.i55.ch8
    }
    packet Pk4 group 2 {
      M.i45.ch27
      M.i43.ch23
      M.Aai49.ch3
      K.i39.ch18
      M.i44.ch25
      M.N.i54.ch14
      i37.ch14
      i47.ch4
      M.i45.ch9
      i30.ch33
      M.i34.ch1
      M.i43.ch3
      K.i40.ch19
      K.i46.ch26
      i28.ch23
      BBi52.ch0
      K.i46.ch33
      M.Aai38.ch10
      M.i43.ch9
      M.i33.ch13
      K.BBi24.ch15
      K.i39.ch12
      i31.ch5
      K.i42.ch21
      M.i45.ch4
      K.i55.ch2
      M.BBi50.ch5
      i47.ch14
      i30.ch32
      i37.ch32
      K.i40.ch2
      M.i27.ch16
      M.i29.ch20
      i30.ch10
      K.BBi24.ch12
      K.i51.ch8
      i30.ch26
      K.BBi24.ch20
      M.i27.ch23
      M.Aai49.ch8
      K.i55.ch21
      M.N.i56.ch23
      M.i44.ch16
      M.BBi50.ch27
      i28.ch27
      M.Aai49.ch27
      M.i29.ch12
      K.i40.ch17
      M.N.i41.ch8
      BBi52.ch24
      M.Aai38.ch11
      M.N.i41.ch10
      M.i44.ch4
      BBi52.ch13
      i47.ch11
      M.i43.ch11
      M.BBi50.ch31
      M.N.i48.ch11
      M.N.i54.ch9
      i47.ch27
      K.i51.ch28
      i28.ch19
      K.i46.ch17
      K.BBi24.ch19
      M.N.i41.ch14
      M.N.i54.ch26
      M.i43.ch19
      i31.ch0
      i37.ch23
      M.i26.ch2
      K.i39.ch31
      M.i43.ch30
      M.N.i41.ch24
      i37.ch12
      i37.ch26
      i47.ch28
      M.i33.ch11
      M.N.i54.ch3
      K.i39.ch33
      i31.ch4
      M.i45.ch30
      M.N.i41.ch9
      M.Aai38.ch17
      M.i33.ch15
      M.Aai49.ch14
      M.i29.ch28
      K.i40.ch3
      M.i25.ch3
      K.i55.ch12
      M.i43.ch18
      K.i51.ch7
      i30.ch2
      M.N.i54.ch31
      K.i46.ch30
      M.Aai49.ch29
      M.N.i48.ch20
      M.i26.ch6
      M.i26.ch5
      M.N.i56.ch4
      i37.ch9
      i30.ch14
      M.Aai38.ch30
      i30.ch13
      i30.ch22
      M.i43.ch15
      M.BBi50.ch28
      M.N.i54.ch6
    }
  } omit {
    i31.ch21
    M.i27.ch31
    i47.ch21
    K.i42.ch11
    M.i29.ch19
    M.Aai49.ch18
    K.i55.ch6
    M.i45.ch11
    i37.ch6
    i31.ch32
    M.N.i56.ch18
    M.i33.ch31
    K.i51.ch19
    M.N.i41.ch2
    M.i29.ch13
    M.i32.ch0
    K.BBi24.ch26
    M.i27.ch2
    K.i42.ch24
    K.BBi24.ch31
    M.N.i48.ch9
    i28.ch21
    i30.ch8
    i37.ch11
    i30.ch4
    M.i27.ch14
    BBi52.ch22
    M.i53.ch0
    i31.ch33
    M.BBi50.ch3
    M.i26.ch24
    M.i43.ch4
    M.i44.ch32
    K.i46.ch31
    M.i29.ch26
    i47.ch12
    K.i39.ch20
    M.N.i48.ch29
    M.i45.ch17
    M.i33.ch7
    M.i27.ch22
    M.i45.ch24
    K.i42.ch12
    M.i45.ch19
    i30.ch5
    K.i55.ch24
    M.i27.ch27
    M.Aai38.ch6
    M.i33.ch24
    K.BBi24.ch8
    K.i55.ch18
    M.i45.ch0
    M.i45.ch23
    M.i27.ch12
    M.i44.ch8
    M.i43.ch17
    BBi52.ch18
    K.i51.ch10
    i37.ch5
    M.Aai38.ch16
    M.N.i48.ch25
    K.i42.ch26
    i31.ch28
    i57.ch4
    BBi52.ch10
    K.i55.ch17
    i28.ch6
    M.i44.ch22
    K.i51.ch14
    i31.ch25
    M.N.i54.ch17
    K.BBi24.ch7
    M.i26.ch31
    K.i40.ch15
    M.i45.ch25
    M.BBi50.ch29
    M.i33.ch33
    M.i29.ch15
    K.i46.ch8
    K.i42.ch29
    K.i51.ch0
    K.i39.ch5
    i30.ch9
    i57.ch14
    i47.ch7
    i57.ch10
    M.i26.ch13
    K.i40.ch18
    M.i36.ch1
    i57.ch5
    M.i32.ch1
    i30.ch12
    M.BBi50.ch21
    K.BBi24.ch24
    M.i29.ch8
    i37.ch15
    M.i33.ch5
    K.i46.ch29
    M.N.i48.ch15
    M.i45.ch32
    M.i26.ch29
    M.i44.ch26
    M.i44.ch33
    M.BBi50.ch14
    M.N.i41.ch27
    i47.ch19
    M.BBi50.ch6
    M.N.i41.ch7
    i57.ch2
    i28.ch3
    M.Aai49.ch11
    M.i45.ch26
    M.N.i54.ch23
    M.Aai49.ch9
    BBi52.ch17
    M.N.i48.ch23
    M.i29.ch17
    M.i43.ch12
    K.i40.ch5
    M.i27.ch32
    M.N.i54.ch4
    M.N.i48.ch31
    K.i42.ch16
    i31.ch29
    M.i44.ch29
    i28.ch28
    M.i29.ch30
    M.i43.ch25
    K.i46.ch24
    K.i40.ch31
    M.i34.ch2
    K.i42.ch33
    i37.ch13
    i37.ch8
    K.i51.ch17
    K.i46.ch0
    M.i34.ch4
    M.i45.ch7
    K.i51.ch15
    i31.ch11
    K.i35.ch4
    K.i51.ch4
    M.i26.ch3
    M.i26.ch14
    i31.ch12
    i28.ch20
    M.N.i56.ch7
    M.Aai38.ch20
    K.i42.ch20
    i47.ch26
    i47.ch32
    BBi52.ch21
    K.BBi24.ch13
    M.Aai38.ch33
    i31.ch2
    M.Aai38.ch0
    M.i36.ch4
    K.BBi24.ch5
    M.i29.ch1
    K.i55.ch32
    K.i42.ch23
    M.i33.ch21
    K.i46.ch14
    i30.ch20
    M.N.i48.ch21
    K.i51.ch31
    K.i35.ch0
    i31.ch6
    K.i42.ch7
    M.Aai49.ch5
    M.N.i56.ch11
    M.i33.ch17
    i28.ch32
    K.i46.ch2
    i28.ch31
    M.Aai38.ch22
    M.i27.ch17
    M.BBi50.ch12
    i28.ch2
    K.i39.ch1
    K.i40.ch16
    K.i40.ch7
    M.i33.ch28
    M.Aai49.ch23
    M.i44.ch7
    K.i55.ch1
    K.i42.ch13
    K.i55.ch28
    M.i36.ch0
    i57.ch19
    BBi52.ch2
    M.i45.ch16
    K.i39.ch4
    M.i26.ch17
    M.i29.ch22
    K.i39.ch24
    M.N.i54.ch2
    BBi52.ch11
    BBi52.ch25
    M.i32.ch2
    M.N.i41.ch28
    i30.ch27
    K.i55.ch11
    K.i40.ch4
    M.i43.ch2
    K.i39.ch25
    M.N.i41.ch33
    M.N.i41.ch26
    K.i42.ch3
    M.Aai38.ch24
    M.BBi50.ch11
    M.N.i56.ch25
    M.i33.ch22
    M.i45.ch5
    K.i51.ch1
    M.i27.ch5
    M.Aai49.ch33
    K.i42.ch9
    M.i53.ch4
    M.N.i48.ch7
    M.i25.ch4
    i47.ch25
    M.N.i41.ch11
    M.i27.ch13
    M.i43.ch10
    i37.ch2
    i47.ch6
    BBi52.ch1
    M.N.i56.ch3
    M.i29.ch21
    i31.ch1
    i31.ch13
    K.i39.ch13
    K.BBi24.ch22
    K.i42.ch8
    i37.ch7
    i37.ch16
    i57.ch25
    M.i26.ch23
    M.N.i56.ch14
    K.i42.ch27
    K.i51.ch6
    M.N.i41.ch23
    i57.ch13
    M.i44.ch10
    K.i55.ch23
    M.Aai38.ch25
    M.N.i48.ch0
    M.i33.ch9
    K.BBi24.ch21
    M.BBi50.ch19
    M.i26.ch10
    BBi52.ch30
    M.N.i48.ch22
    M.BBi50.ch24
    M.i26.ch15
    M.Aai38.ch27
    M.i44.ch27
    M.i36.ch2
    i28.ch16
    i37.ch18
    M.Aai38.ch26
    K.i42.ch18
    M.N.i54.ch25
    M.N.i41.ch31
    M.i44.ch14
    M.i33.ch25
    i30.ch28
    M.N.i48.ch27
    BBi52.ch9
    M.N.i48.ch6
    M.N.i41.ch20
    i28.ch7
    i28.ch11
    M.i44.ch3
    BBi52.ch27
    M.i29.ch0
    M.i43.ch21
    M.BBi50.ch2
    M.N.i48.ch19
    i30.ch7
    M.i43.ch27
    BBi52.ch28
    BBi52.ch14
    i37.ch29
    M.N.i41.ch29
    i47.ch3
    M.i33.ch26
    M.Aai49.ch17
    i47.ch29
    M.i45.ch33
    M.i45.ch20
    M.N.i54.ch27
    M.i26.ch11
    M.Aai38.ch15
    K.BBi24.ch25
    K.i42.ch17
    i30.ch21
    i31.ch30
    K.i46.ch7
    K.i51.ch18
    M.i26.ch0
    i30.ch15
    M.N.i48.ch13
    M.i26.ch18
    K.i51.ch21
    i57.ch12
    M.BBi50.ch26
    K.i55.ch20
    BBi52.ch12
    K.BBi24.ch4
    M.N.i54.ch12
    M.N.i41.ch1
    BBi52.ch19
    M.N.i54.ch18
    M.Aai49.ch32
    M.N.i56.ch24
    K.i55.ch7
    M.i27.ch9
    i31.ch20
    M.N.i41.ch5
    M.N.i56.ch15
    K.BBi24.ch30
    M.i29.ch7
    M.i43.ch5
    BBi52.ch20
    M.BBi50.ch7
    M.Aai38.ch14
    K.i46.ch10
    M.i45.ch31
    i57.ch22
    M.N.i48.ch17
    i28.ch14
    M.i33.ch1
    K.i40.ch26
    M.i45.ch18
    i31.ch7
    M.i45.ch13
    M.N.i48.ch28
    K.i40.ch21
    M.i26.ch8
    M.i44.ch31
    i57.ch29
    M.Aai38.ch29
    M.N.i48.ch8
    M.i33.ch19
    M.N.i54.ch33
    i31.ch8
    K.i39.ch10
    K.i40.ch30
    BBi52.ch4
    i47.ch23
    M.Aai49.ch22
    K.BBi24.ch3
    M.i26.ch20
    K.i55.ch13
    K.i51.ch11
    i31.ch3
    M.Aai38.ch21
    i57.ch23
    M.N.i54.ch11
    M.BBi50.ch32
    M.i27.ch28
    BBi52.ch26
    M.Aai38.ch9
    M.i43.ch0
    BBi52.ch23
    M.i27.ch18
    K.i39.ch15
    M.i33.ch27
    M.N.i41.ch19
    M.N.i54.ch21
    M.i33.ch30
    i57.ch8
    i31.ch14
    K.i40.ch12
    M.N.i54.ch0
    K.i55.ch26
    M.i27.ch29
    i28.ch22
    i31.ch10
    M.N.i48.ch2
    M.Aai38.ch32
    M.N.i54.ch5
    i31.ch24
    K.i51.ch27
    M.i33.ch12
    K.i39.ch19
    K.i46.ch23
    M.N.i56.ch29
    K.i55.ch3
    M.N.i54.ch15
    M.i25.ch2
    K.i55.ch4
    M.BBi50.ch9
    M.N.i54.ch7
    i57.ch20
    i31.ch15
    i30.ch11
    i28.ch10
    M.i27.ch25
    M.i45.ch1
    K.i39.ch9
    i28.ch9
    M.i29.ch32
    M.i53.ch1
    i47.ch24
    i28.ch13
    i31.ch9
    i28.ch18
    K.i46.ch5
    i37.ch3
    K.i40.ch13
    i30.ch30
    M.N.i56.ch8
    K.BBi24.ch27
    M.N.i56.ch19
    M.N.i48.ch30
    M.i29.ch16
    i57.ch31
    M.Aai38.ch1
    M.N.i56.ch1
    M.i45.ch21
    M.N.i54.ch22
    K.i55.ch15
    M.Aai49.ch4
    BBi52.ch8
    M.N.i56.ch32
    M.N.i56.ch30
    M.i33.ch29
    K.i46.ch4
    M.N.i54.ch32
    M.Aai49.ch16
    K.i51.ch20
    K.i39.ch22
    M.i33.ch18
    K.i39.ch32
    K.i42.ch6
    K.i46.ch19
    i30.ch16
    M.i44.ch0
    M.Aai49.ch20
  }
}
}
module M {
topology Top60 {
  instance K.BBi24
  instance K.i51
  instance K.i55
  instance BBi52
  instance M.N.i54
  connections G0 {
    K.BBi24.po3 -> K.i51.pi15[1]
    M.N.i54.po21[0] -> M.N.i54.pi20[0]
    K.i51.po27 -> K.i55.pi1[2]
    K.i55.po3 -> M.N.i54.pi30[0]
    BBi52.po1[0] -> M.N.i54.pi33
    K.i51.po29 -> M.N.i54.pi22[0]
    BBi52.po2 -> M.N.i54.pi25[0]
  }
  connections G1 {

  }
  connections G2 {
    K.i51.po10 -> K.i55.pi0
    BBi52.po2[1] -> M.N.i54.pi25
    BBi52.po1 -> K.BBi24.pi2[0]
    K.i51.po25 -> BBi52.pi4[1]
  }
  connections G3 {
    M.N.i54.po21 -> M.N.i54.pi20
    M.N.i54.po21[2] -> M.N.i54.pi23[0]
    K.i51.po1[0] -> K.i51.pi11[0]
    K.i51.po10 -> M.N.i54.pi31
    M.N.i54.po8[0] -> K.i51.pi16
    K.i51.po28 -> M.N.i54.pi33[0]
  }
  connections G4 {
    M.N.i54.po10 -> M.N.i54.pi17[1]
    K.i51.po33 -> M.N.i54.pi33[1]
    M.N.i54.po19 -> M.N.i54.pi17
    K.i51.po12[0] -> M.N.i54.pi22[0]
    K.i51.po31[0] -> K.i55.pi2[0]
    M.N.i54.po8 -> K.BBi24.pi0[1]
    K.i51.po23[0] -> M.N.i54.pi29[1]
    K.i51.po7[0] -> M.N.i54.pi6
    M.N.i54.po14 -> M.N.i54.pi4[3]
    K.i51.po33[1] -> M.N.i54.pi26
    M.N.i54.po16 -> M.N.i54.pi2[0]
    M.N.i54.po3[0] -> K.i51.pi24
    M.N.i54.po5 -> K.i51.pi11
    M.N.i54.po18[0] -> M.N.i54.pi27[2]
    K.i51.po20[0] -> M.N.i54.pi13
    K.i51.po23[1] -> K.i51.pi26
  }
  connections G5 {
    M.N.i54.po32[0] -> M.N.i54.pi6[0]
    M.N.i54.po9 -> M.N.i54.pi25[1]
    M.N.i54.po1 -> M.N.i54.pi27
    K.i51.po12[1] -> M.N.i54.pi22
    K.i51.po9 -> K.i51.pi3
    K.i51.po19 -> M.N.i54.pi25
    K.i51.po12[2] -> M.N.i54.pi22[0]
    M.N.i54.po9 -> M.N.i54.pi25[1]
    K.i51.po29[1] -> M.N.i54.pi25
    K.i51.po17[0] -> K.i51.pi0
  }
}
}
