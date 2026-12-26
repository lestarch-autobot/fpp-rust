state machine M_0 { state S_0
 state S_0
 initial enter S_0 }
module R1 {
interface I { sync input port p: IP
 sync input port p: IP }
port IP
}
type Q_2 = string size
passive component C_3 { telemetry port t_3
 time get port g_3
 telemetry ch_3: U32 }
instance i_3: C_3 base id 1
deployment topology T_3 { instance i_3
 telemetry packets P_3 { packet A_3 id 1 group 1 { i_3.ch_3
 i_3.nosuch_3 } } }
