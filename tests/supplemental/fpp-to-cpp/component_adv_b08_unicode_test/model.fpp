@ Ünïcödé annotation — “quotes” 日本語 😀
@ tab	inside, backslash \ and */ comment closer and trigraph ??/
passive component Uni {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  @ événement 😀 */ 
  event E(
    a: U8 @< paramètre α
  ) severity activity low format "日本語 {} \" \\ %d %% %s 😀"
  @ télémétrie
  telemetry T: F32 format "{.3f} µm"
  telemetry T2: U32 format "{x} {{x}}"
  telemetry T3: I8 format "{c}{{"
  telemetry T4: U64 format "{o}%"
  telemetry T5: F64 format "{e} {{}} }}"
  telemetry T6: F64 format "{g}"
}
