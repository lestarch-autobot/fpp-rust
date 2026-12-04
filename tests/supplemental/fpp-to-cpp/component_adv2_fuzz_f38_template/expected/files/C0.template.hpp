// ======================================================================
// \title  C0.hpp
// \author [user name]
// \brief  hpp file for C0 component implementation class
// ======================================================================

#ifndef FzM_C0_HPP
#define FzM_C0_HPP

#include "[ local path prefix ]/C0ComponentAc.hpp"

namespace FzM {

  class C0 final :
    public C0ComponentBase
  {

    public:

      // ----------------------------------------------------------------------
      // Component construction and destruction
      // ----------------------------------------------------------------------

      //! Construct C0 object
      C0(
          const char* const compName //!< The component name
      );

      //! Destroy C0 object
      ~C0();

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for serial input ports
      // ----------------------------------------------------------------------

      //! Handler implementation for i0
      //!
      //! */ comment end
      void i0_handler(
          FwIndexType portNum, //!< The port number
          Fw::LinearBufferBase& buffer //!< The serialization buffer
      ) override;

  };

}

#endif
