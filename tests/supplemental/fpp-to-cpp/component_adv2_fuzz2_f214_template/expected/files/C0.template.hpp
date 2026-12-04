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
      // Handler implementations for typed input ports
      // ----------------------------------------------------------------------

      //! Handler implementation for i1
      void i1_handler(
          FwIndexType portNum, //!< The port number
          Fw::StringBase& p0,
          const FzM::TAb& p1
      ) override;

      //! Handler implementation for i2
      void i2_handler(
          FwIndexType portNum, //!< The port number
          U16 p0,
          const Fw::StringBase& p1,
          const FzM::En2& p2,
          const FzM::St& p3,
          FzM::TF& p4
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for serial input ports
      // ----------------------------------------------------------------------

      //! Handler implementation for i0
      void i0_handler(
          FwIndexType portNum, //!< The port number
          Fw::LinearBufferBase& buffer //!< The serialization buffer
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for user-defined internal interfaces
      // ----------------------------------------------------------------------

      //! Handler implementation for ip0
      //!
      //! unicode é ☃ 𝄞
      void ip0_internalInterfaceHandler() override;

  };

}

#endif
