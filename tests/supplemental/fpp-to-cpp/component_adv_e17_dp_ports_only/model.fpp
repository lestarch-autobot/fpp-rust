passive component C { 
 product get port productGetOut
 product send port productSendOut
 time get port timeGetOut }
active component D { 
 product request port productRequestOut
 async product recv port productRecvIn
 product send port productSendOut
 time get port timeGetOut }
queued component F { 
 product request port productRequestOut
 sync product recv port productRecvIn
 async command X
 command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
}
