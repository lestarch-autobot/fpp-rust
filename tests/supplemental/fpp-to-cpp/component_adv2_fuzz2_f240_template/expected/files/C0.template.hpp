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

      //! Handler implementation for i0
      //!
      //!
      //! trailing
      void i0_handler(
          FwIndexType portNum //!< The port number
      ) override;

      //! Handler implementation for i3
      void i3_handler(
          FwIndexType portNum, //!< The port number
          FzM::TU p0,
          FzM::TAb& p1,
          bool p2,
          U32 p3,
          const FzM::En2& p4
      ) override;

      //! Handler implementation for i4
      //!
      //! unicode é ☃ 𝄞
      //! with "quotes" and \ backslash
      void i4_handler(
          FwIndexType portNum //!< The port number
      ) override;

  };

}

#endif
