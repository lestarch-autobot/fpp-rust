port P
passive component A { output port o: [300] P
 sync input port i: [300] P }
instance i0: A base id 0
instance i1: A base id 256
instance i2: A base id 512
instance i3: A base id 768
instance i4: A base id 1024
instance i5: A base id 1280
instance i6: A base id 1536
instance i7: A base id 1792
instance i8: A base id 2048
instance i9: A base id 2304
instance i10: A base id 2560
instance i11: A base id 2816
instance i12: A base id 3072
instance i13: A base id 3328
instance i14: A base id 3584
instance i15: A base id 3840
instance i16: A base id 4096
instance i17: A base id 4352
instance i18: A base id 4608
instance i19: A base id 4864
instance i20: A base id 5120
instance i21: A base id 5376
instance i22: A base id 5632
instance i23: A base id 5888
instance i24: A base id 6144
instance i25: A base id 6400
instance i26: A base id 6656
instance i27: A base id 6912
instance i28: A base id 7168
instance i29: A base id 7424
instance i30: A base id 7680
instance i31: A base id 7936
instance i32: A base id 8192
instance i33: A base id 8448
instance i34: A base id 8704
instance i35: A base id 8960
instance i36: A base id 9216
instance i37: A base id 9472
instance i38: A base id 9728
instance i39: A base id 9984
topology T {
 instance i0
 instance i1
 instance i2
 instance i3
 instance i4
 instance i5
 instance i6
 instance i7
 instance i8
 instance i9
 instance i10
 instance i11
 instance i12
 instance i13
 instance i14
 instance i15
 instance i16
 instance i17
 instance i18
 instance i19
 instance i20
 instance i21
 instance i22
 instance i23
 instance i24
 instance i25
 instance i26
 instance i27
 instance i28
 instance i29
 instance i30
 instance i31
 instance i32
 instance i33
 instance i34
 instance i35
 instance i36
 instance i37
 instance i38
 instance i39
 connections G {
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i
  i20.o -> i23.i
  i27.o -> i34.i
  i34.o -> i5.i
  i1.o -> i16.i
  i8.o -> i27.i
  i15.o -> i38.i
  i22.o -> i9.i
  i29.o -> i20.i
  i36.o -> i31.i
  i3.o -> i2.i
  i10.o -> i13.i
  i17.o -> i24.i
  i24.o -> i35.i
  i31.o -> i6.i
  i38.o -> i17.i
  i5.o -> i28.i
  i12.o -> i39.i
  i19.o -> i10.i
  i26.o -> i21.i
  i33.o -> i32.i
  i0.o -> i3.i
  i7.o -> i14.i
  i14.o -> i25.i
  i21.o -> i36.i
  i28.o -> i7.i
  i35.o -> i18.i
  i2.o -> i29.i
  i9.o -> i0.i
  i16.o -> i11.i
  i23.o -> i22.i
  i30.o -> i33.i
  i37.o -> i4.i
  i4.o -> i15.i
  i11.o -> i26.i
  i18.o -> i37.i
  i25.o -> i8.i
  i32.o -> i19.i
  i39.o -> i30.i
  i6.o -> i1.i
  i13.o -> i12.i } }
