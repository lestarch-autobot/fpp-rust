// ======================================================================
// \title  Cmp.cpp
// \author [user name]
// \brief  cpp file for Cmp component implementation class
// ======================================================================

#include "Cmp.hpp"

namespace Ete {

  // ----------------------------------------------------------------------
  // Component construction and destruction
  // ----------------------------------------------------------------------

  Cmp ::
    Cmp(const char* const compName) :
      CmpComponentBase(compName)
  {

  }

  Cmp ::
    ~Cmp()
  {

  }

  // ----------------------------------------------------------------------
  // Handler implementations for typed input ports
  // ----------------------------------------------------------------------

  void Cmp ::
    pG_handler(
        FwIndexType portNum,
        const Ete::Alias& a,
        Fw::StringBase& s
    )
  {
    // TODO
  }

  void Cmp ::
    pIn_handler(
        FwIndexType portNum,
        const Ete::Alias& a,
        Fw::StringBase& s
    )
  {
    // TODO
  }

  void Cmp ::
    pSync_handler(
        FwIndexType portNum,
        const Ete::Alias& a,
        Fw::StringBase& s
    )
  {
    // TODO
  }

  // ----------------------------------------------------------------------
  // Handler implementations for commands
  // ----------------------------------------------------------------------

  void Cmp ::
    Opcode_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        U32 Opcode,
        const Ete::Couleur& EventId
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

  void Cmp ::
    C2_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

  // ----------------------------------------------------------------------
  // Handler implementations for user-defined internal interfaces
  // ----------------------------------------------------------------------

  void Cmp ::
    ip_internalInterfaceHandler(U8 a)
  {
    // TODO
  }

  // ----------------------------------------------------------------------
  // Overflow hook implementations for external state machines
  // ----------------------------------------------------------------------

  void Cmp ::
    sm_stateMachineOverflowHook(
        const Ete::Cmp_SM_Interface::Cmp_SM_Signals signal,
        const Fw::SmSignalBuffer& data
    )
  {
    // TODO
  }

}
