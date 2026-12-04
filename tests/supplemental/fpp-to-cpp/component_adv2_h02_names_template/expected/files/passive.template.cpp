// ======================================================================
// \title  passive.cpp
// \author [user name]
// \brief  cpp file for passive component implementation class
// ======================================================================

#include "[ local path prefix ]/passive.hpp"

namespace module {

  namespace component {

    // ----------------------------------------------------------------------
    // Component construction and destruction
    // ----------------------------------------------------------------------

    passive ::
      passive(const char* const compName) :
        passiveComponentBase(compName)
    {

    }

    passive ::
      ~passive()
    {

    }

    // ----------------------------------------------------------------------
    // Handler implementations for typed input ports
    // ----------------------------------------------------------------------

    void passive ::
      class_handler(FwIndexType portNum)
    {
      // TODO
    }

    U32 passive ::
      guarded_handler(
          FwIndexType portNum,
          U32 a,
          Fw::StringBase& b,
          const Fw::StringBase& c
      )
    {
      // TODO return
    }

    void passive ::
      input_handler(FwIndexType portNum)
    {
      // TODO
    }

    void passive ::
      m_first_handler(FwIndexType portNum)
    {
      // TODO
    }

    U32 passive ::
      sync_handler(
          FwIndexType portNum,
          U32 a,
          Fw::StringBase& b,
          const Fw::StringBase& c
      )
    {
      // TODO return
    }

    void passive ::
      this_handler(FwIndexType portNum)
    {
      // TODO
    }

  }

}
