// ======================================================================
// \title  C.hpp
// \author [user name]
// \brief  hpp file for C component implementation class
// ======================================================================

#ifndef MyLib_C_HPP
#define MyLib_C_HPP

#include "My Lib/Comp One/CComponentAc.hpp"

namespace MyLib {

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

      //! Handler implementation for g
      void g_handler(
          FwIndexType portNum, //!< The port number
          const MyLib::S& s,
          MyLib::Vec& v,
          const Fw::StringBase& str
      ) override;

      //! Handler implementation for pin
      void pin_handler(
          FwIndexType portNum, //!< The port number
          const MyLib::S& s,
          MyLib::Vec& v,
          const Fw::StringBase& str
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for commands
      // ----------------------------------------------------------------------

      //! Handler implementation for command DO
      void DO_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          const MyLib::S& a,
          const Fw::CmdStringArg& b
      ) override;

      //! Handler implementation for command SET
      void SET_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          const MyLib::Mode& m
      ) override;

  };

}

#endif
