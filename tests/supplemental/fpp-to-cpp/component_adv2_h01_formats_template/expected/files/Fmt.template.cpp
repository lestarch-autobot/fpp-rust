// ======================================================================
// \title  Fmt.cpp
// \author [user name]
// \brief  cpp file for Fmt component implementation class
// ======================================================================

#include "[ local path prefix ]/Fmt.hpp"

namespace M {

  // ----------------------------------------------------------------------
  // Component construction and destruction
  // ----------------------------------------------------------------------

  Fmt ::
    Fmt(const char* const compName)
  {
    // TODO Initialize the ParamExternalDelegate
    // The register function can be called directly here:
    // E.G. this->registerExternalParameters(SomeParamExternalDelegateChild());
    // Or you can call the register function in a public setup method
    // that is called when setting up the component instance.
  }

  Fmt ::
    ~Fmt()
  {

  }

  // ----------------------------------------------------------------------
  // Handler implementations for commands
  // ----------------------------------------------------------------------

  void Fmt ::
    C0_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        const Fw::CmdStringArg& a,
        const Fw::CmdStringArg& b,
        bool c,
        F64 d,
        I64 e,
        const M::S& s,
        const M::A& arr
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

  void Fmt ::
    C1_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

  void Fmt ::
    C2_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        const M::E& e
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

}
