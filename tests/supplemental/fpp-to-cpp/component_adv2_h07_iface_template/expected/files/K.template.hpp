// ======================================================================
// \title  K.hpp
// \author [user name]
// \brief  hpp file for K component implementation class
// ======================================================================

#ifndef I_K_HPP
#define I_K_HPP

#include "[ local path prefix ]/KComponentAc.hpp"

namespace I {

  class K final :
    public KComponentBase
  {

    public:

      // ----------------------------------------------------------------------
      // Component construction and destruction
      // ----------------------------------------------------------------------

      //! Construct K object
      K(
          const char* const compName //!< The component name
      );

      //! Destroy K object
      ~K();

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for typed input ports
      // ----------------------------------------------------------------------

      //! Handler implementation for asyncA
      void asyncA_handler(
          FwIndexType portNum, //!< The port number
          I::A2 a,
          Fw::StringBase& b,
          const I::AAbs& c,
          I::AEn& d,
          const I::AArr& e,
          I::ASt& f,
          const Fw::StringBase& g
      ) override;

      //! Handler implementation for baseIn
      void baseIn_handler(
          FwIndexType portNum, //!< The port number
          I::A2 a,
          Fw::StringBase& b,
          const I::AAbs& c,
          I::AEn& d,
          const I::AArr& e,
          I::ASt& f,
          const Fw::StringBase& g
      ) override;

      //! Handler implementation for gRA
      I::AArr gRA_handler(
          FwIndexType portNum //!< The port number
      ) override;

      //! Handler implementation for midR
      I::AAbs midR_handler(
          FwIndexType portNum, //!< The port number
          const I::AAbs& a
      ) override;

      //! Handler implementation for syncRS
      I::AEn syncRS_handler(
          FwIndexType portNum //!< The port number
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for commands
      // ----------------------------------------------------------------------

      //! Handler implementation for command C
      void C_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          I::A2 a,
          const Fw::CmdStringArg& b,
          const I::AEn& c,
          const I::AArr& d,
          const I::ASt& e,
          const Fw::CmdStringArg& f
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for user-defined internal interfaces
      // ----------------------------------------------------------------------

      //! Handler implementation for ip
      void ip_internalInterfaceHandler(
          I::A2 a,
          const Fw::InternalInterfaceString& b,
          const I::AEn& c,
          const I::AArr& d,
          const I::ASt& e,
          const I::AAbs& f
      ) override;

      //! Handler implementation for ip2
      void ip2_internalInterfaceHandler() override;

  };

}

#endif
