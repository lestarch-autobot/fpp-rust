// ======================================================================
// \title  K.cpp
// \author [user name]
// \brief  cpp file for K component implementation class
// ======================================================================

#include "[ local path prefix ]/K.hpp"

namespace I {

  // ----------------------------------------------------------------------
  // Component construction and destruction
  // ----------------------------------------------------------------------

  K ::
    K(const char* const compName)
  {
    // TODO Initialize the ParamExternalDelegate
    // The register function can be called directly here:
    // E.G. this->registerExternalParameters(SomeParamExternalDelegateChild());
    // Or you can call the register function in a public setup method
    // that is called when setting up the component instance.
  }

  K ::
    ~K()
  {

  }

  // ----------------------------------------------------------------------
  // Handler implementations for typed input ports
  // ----------------------------------------------------------------------

  void K ::
    asyncA_handler(
        FwIndexType portNum,
        I::A2 a,
        Fw::StringBase& b,
        const I::AAbs& c,
        I::AEn& d,
        const I::AArr& e,
        I::ASt& f,
        const Fw::StringBase& g
    )
  {
    // TODO
  }

  void K ::
    baseIn_handler(
        FwIndexType portNum,
        I::A2 a,
        Fw::StringBase& b,
        const I::AAbs& c,
        I::AEn& d,
        const I::AArr& e,
        I::ASt& f,
        const Fw::StringBase& g
    )
  {
    // TODO
  }

  I::AArr K ::
    gRA_handler(FwIndexType portNum)
  {
    // TODO return
  }

  I::AAbs K ::
    midR_handler(
        FwIndexType portNum,
        const I::AAbs& a
    )
  {
    // TODO return
  }

  I::AEn K ::
    syncRS_handler(FwIndexType portNum)
  {
    // TODO return
  }

  // ----------------------------------------------------------------------
  // Handler implementations for commands
  // ----------------------------------------------------------------------

  void K ::
    C_cmdHandler(
        FwOpcodeType opCode,
        U32 cmdSeq,
        I::A2 a,
        const Fw::CmdStringArg& b,
        const I::AEn& c,
        const I::AArr& d,
        const I::ASt& e,
        const Fw::CmdStringArg& f
    )
  {
    // TODO
    this->cmdResponse_out(opCode, cmdSeq, Fw::CmdResponse::OK);
  }

  // ----------------------------------------------------------------------
  // Handler implementations for user-defined internal interfaces
  // ----------------------------------------------------------------------

  void K ::
    ip_internalInterfaceHandler(
        I::A2 a,
        const Fw::InternalInterfaceString& b,
        const I::AEn& c,
        const I::AArr& d,
        const I::ASt& e,
        const I::AAbs& f
    )
  {
    // TODO
  }

  void K ::
    ip2_internalInterfaceHandler()
  {
    // TODO
  }

}
