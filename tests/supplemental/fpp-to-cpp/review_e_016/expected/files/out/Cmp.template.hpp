// ======================================================================
// \title  Cmp.hpp
// \author [user name]
// \brief  hpp file for Cmp component implementation class
// ======================================================================

#ifndef Ete_Cmp_HPP
#define Ete_Cmp_HPP

#include "CmpComponentAc.hpp"

namespace Ete {

  class Cmp final :
    public CmpComponentBase
  {

    public:

      // ----------------------------------------------------------------------
      // Component construction and destruction
      // ----------------------------------------------------------------------

      //! Construct Cmp object
      Cmp(
          const char* const compName //!< The component name
      );

      //! Destroy Cmp object
      ~Cmp();

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for typed input ports
      // ----------------------------------------------------------------------

      //! Handler implementation for pG
      void pG_handler(
          FwIndexType portNum, //!< The port number
          const Ete::Alias& a,
          Fw::StringBase& s
      ) override;

      //! Handler implementation for pIn
      void pIn_handler(
          FwIndexType portNum, //!< The port number
          const Ete::Alias& a,
          Fw::StringBase& s
      ) override;

      //! Handler implementation for pSync
      void pSync_handler(
          FwIndexType portNum, //!< The port number
          const Ete::Alias& a,
          Fw::StringBase& s
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for commands
      // ----------------------------------------------------------------------

      //! Handler implementation for command Opcode
      void Opcode_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq, //!< The command sequence number
          U32 Opcode,
          const Ete::Couleur& EventId
      ) override;

      //! Handler implementation for command C2
      void C2_cmdHandler(
          FwOpcodeType opCode, //!< The opcode
          U32 cmdSeq //!< The command sequence number
      ) override;

    private:

      // ----------------------------------------------------------------------
      // Handler implementations for user-defined internal interfaces
      // ----------------------------------------------------------------------

      //! Handler implementation for ip
      void ip_internalInterfaceHandler(U8 a) override;

    private:

      // ----------------------------------------------------------------------
      // Overflow hook implementations for external state machines
      // ----------------------------------------------------------------------

      //! Overflow hook implementation for sm
      void sm_stateMachineOverflowHook(
          const Ete::Cmp_SM_Interface::Cmp_SM_Signals signal, //!< The state machine signal
          const Fw::SmSignalBuffer& data //!< The state machine data
      ) override;

  };

}

#endif
