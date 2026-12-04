// ======================================================================
// \title  C0.cpp
// \author [user name]
// \brief  cpp file for C0 component implementation class
// ======================================================================

#include "[ local path prefix ]/C0.hpp"

namespace FzM {

  // ----------------------------------------------------------------------
  // Component construction and destruction
  // ----------------------------------------------------------------------

  C0 ::
    C0(const char* const compName) :
      C0ComponentBase(compName)
  {

  }

  C0 ::
    ~C0()
  {

  }

  // ----------------------------------------------------------------------
  // Handler implementations for typed input ports
  // ----------------------------------------------------------------------

  void C0 ::
    i1_handler(
        FwIndexType portNum,
        Fw::StringBase& p0,
        const FzM::TAb& p1
    )
  {
    // TODO
  }

  void C0 ::
    i2_handler(
        FwIndexType portNum,
        U16 p0,
        const Fw::StringBase& p1,
        const FzM::En2& p2,
        const FzM::St& p3,
        FzM::TF& p4
    )
  {
    // TODO
  }

  // ----------------------------------------------------------------------
  // Handler implementations for serial input ports
  // ----------------------------------------------------------------------

  void C0 ::
    i0_handler(
        FwIndexType portNum,
        Fw::LinearBufferBase& buffer
    )
  {
    // TODO
  }

  // ----------------------------------------------------------------------
  // Handler implementations for user-defined internal interfaces
  // ----------------------------------------------------------------------

  void C0 ::
    ip0_internalInterfaceHandler()
  {
    // TODO
  }

}
