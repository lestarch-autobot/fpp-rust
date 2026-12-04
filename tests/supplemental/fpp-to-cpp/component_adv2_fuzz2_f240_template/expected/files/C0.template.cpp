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
    i0_handler(FwIndexType portNum)
  {
    // TODO
  }

  void C0 ::
    i3_handler(
        FwIndexType portNum,
        FzM::TU p0,
        FzM::TAb& p1,
        bool p2,
        U32 p3,
        const FzM::En2& p4
    )
  {
    // TODO
  }

  void C0 ::
    i4_handler(FwIndexType portNum)
  {
    // TODO
  }

}
