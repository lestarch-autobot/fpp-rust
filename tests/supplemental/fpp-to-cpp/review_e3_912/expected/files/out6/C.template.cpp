// ======================================================================
// \title  C.cpp
// \author [user name]
// \brief  cpp file for C component implementation class
// ======================================================================

#include "[ local path prefix ]/C.hpp"

namespace M {

  // ----------------------------------------------------------------------
  // Component construction and destruction
  // ----------------------------------------------------------------------

  C ::
    C(const char* const compName) :
      CComponentBase(compName)
  {

  }

  C ::
    ~C()
  {

  }

  // ----------------------------------------------------------------------
  // Handler implementations for typed input ports
  // ----------------------------------------------------------------------

  M::E C ::
    pIn_handler(
        FwIndexType portNum,
        U32 a,
        M::S& b,
        const Fw::StringBase& c
    )
  {
    // TODO return
  }

  // ----------------------------------------------------------------------
  // Handler implementations for commands
  // ----------------------------------------------------------------------

  void C ::
    CMD_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        U32 a,
        const Fw::CmdStringArg& s
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

}
