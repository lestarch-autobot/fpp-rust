module template T(type X) {
  passive component C { telemetry port tlmOut
    time get port timeGetOut
    telemetry ch: X
    telemetry ch2: [3] X
    telemetry ch3: Undefined }
}
