type T67 = S30
enum E24: I32 { M25, M26, M27, M28, M29 } default M29
topology Top174 {
}
queued component C127 {
  product send port dpSend
  product request port dpReq
  state machine instance smi165: SM162315 block
  product container ctn163
  state machine instance smi166: SM105 drop
  time get port timeOut
  product record rec162: T63 id 501
  sync product recv port dpRecv
}
type T9 = S30
