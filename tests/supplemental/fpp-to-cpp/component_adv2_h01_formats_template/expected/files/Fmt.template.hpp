// ======================================================================
// \title  Fmt.hpp
// \author [user name]
// \brief  hpp file for Fmt component implementation class
// ======================================================================

#ifndef M_Fmt_HPP
#define M_Fmt_HPP

#include "[ local path prefix ]/FmtComponentAc.hpp"

namespace M {

  class Fmt final :
    public FmtComponentBase
  {

    public:

      // ----------------------------------------------------------------------
      // Component construction and destruction
      // ----------------------------------------------------------------------

      //! Construct Fmt object
      Fmt(
          const char* const compName //!< The component name
      );

      //! Destroy Fmt object
      ~Fmt();

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for commands
      // ----------------------------------------------------------------------

      //! Handler implementation for command C0
      void C0_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          const Fw::CmdStringArg& a,
          const Fw::CmdStringArg& b,
          bool c,
          F64 d,
          I64 e,
          const M::S& s,
          const M::A& arr
      ) override;

      //! Handler implementation for command C1
      //!
      //! trailing "anno"
      void C1_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq //!< The command sequence number
      ) override;

      //! Handler implementation for command C2
      void C2_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          const M::E& e //!< pre anno
                        //!< post anno
      ) override;

  };

}

#endif
