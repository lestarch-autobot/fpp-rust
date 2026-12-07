// ======================================================================
// \title  C.hpp
// \author [user name]
// \brief  hpp file for C component implementation class
// ======================================================================

#ifndef M_C_HPP
#define M_C_HPP

#include "[ local path prefix ]/CComponentAc.hpp"

namespace M {

  class C final :
    public CComponentBase
  {

    public:

      // ----------------------------------------------------------------------
      // Component construction and destruction
      // ----------------------------------------------------------------------

      //! Construct C object
      C(
          const char* const compName //!< The component name
      );

      //! Destroy C object
      ~C();

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for typed input ports
      // ----------------------------------------------------------------------

      //! Handler implementation for pIn
      M::E pIn_handler(
          FwIndexType portNum, //!< The port number
          U32 a,
          M::S& b,
          const Fw::StringBase& c
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for commands
      // ----------------------------------------------------------------------

      //! Handler implementation for command CMD
      void CMD_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          U32 a,
          const Fw::CmdStringArg& s
      ) override;

  };

}

#endif
