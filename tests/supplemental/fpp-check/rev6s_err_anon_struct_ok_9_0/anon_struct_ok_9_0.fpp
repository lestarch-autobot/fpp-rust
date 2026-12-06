module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Log
 port LogText
 port Tlm
 port Time
 port PrmGet
 port PrmSet
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet }
type FwSizeStoreType = U16
type FwEnumStoreType = I32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U32
type FwTlmPacketizeIdType = U16
type FwIndexType = I32
type FwQueuePriorityType = U32
type FwTaskPriorityType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
constant a = [ { m_TLIe35LQjGx = 2, m_Th3j = 2, m_7us = 1, m_wsoDOqbGW6aj = 2, m_H = 1, m_IwJAYlZiiAB = 2, m_pRpjGS7lTo = 1, m_F7RDZKgrx9J1 = 2, m_8ma39e3HXn = 1.5 }, { m_TLIe35LQjGx = 1, m_pRpjGS7lTo = 1, m_wsoDOqbGW6aj = 1.5, m_H = 1, m_F7RDZKgrx9J1 = 1, m_Th3j = 1.5, qAa = 2, q0 = 2, qBB = 2, q2 = 1.5, q1 = 1 }, { rBB = 1.5, r0 = 1, r1 = 1.5, rAa = 1, r2 = 1.5, m_TLIe35LQjGx = 1, m_pRpjGS7lTo = 2 } ]
struct S { x: U32 } default { x = a[0].m_TLIe35LQjGx }
constant b = a[1].m_TLIe35LQjGx + true
