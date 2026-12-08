// ======================================================================
// \title  C.cpp
// \author [user name]
// \brief  cpp file for C component implementation class
// ======================================================================

#include "[ local path prefix ]/C.hpp"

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
  p_handler(
      FwIndexType portNum,
      U32& a
  )
{
  // TODO
}
