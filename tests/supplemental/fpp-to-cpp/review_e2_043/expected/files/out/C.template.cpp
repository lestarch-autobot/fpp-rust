// ======================================================================
// \title  C.cpp
// \author [user name]
// \brief  cpp file for C component implementation class
// ======================================================================

#include "My Lib/Comp One/C.hpp"

namespace MyLib {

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

  void C ::
    g_handler(
        FwIndexType portNum,
        const MyLib::S& s,
        MyLib::Vec& v,
        const Fw::StringBase& str
    )
  {
    // TODO
  }

  void C ::
    pin_handler(
        FwIndexType portNum,
        const MyLib::S& s,
        MyLib::Vec& v,
        const Fw::StringBase& str
    )
  {
    // TODO
  }

  // ----------------------------------------------------------------------
  // Handler implementations for commands
  // ----------------------------------------------------------------------

  void C ::
    DO_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        const MyLib::S& a,
        const Fw::CmdStringArg& b
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

  void C ::
    SET_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        const MyLib::Mode& m
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

}
