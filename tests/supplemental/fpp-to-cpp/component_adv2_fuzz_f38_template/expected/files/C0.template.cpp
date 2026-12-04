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

}
