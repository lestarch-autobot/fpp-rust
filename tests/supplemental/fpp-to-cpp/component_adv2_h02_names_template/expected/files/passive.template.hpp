// ======================================================================
// \title  passive.hpp
// \author [user name]
// \brief  hpp file for passive component implementation class
// ======================================================================

#ifndef module_component_passive_HPP
#define module_component_passive_HPP

#include "[ local path prefix ]/passiveComponentAc.hpp"

namespace module {

  namespace component {

    class passive final :
      public passiveComponentBase
    {

      public:

        // ----------------------------------------------------------------------
        // Component construction and destruction
        // ----------------------------------------------------------------------

        //! Construct passive object
        passive(
            const char* const compName //!< The component name
        );

        //! Destroy passive object
        ~passive();

      private:

        // ----------------------------------------------------------------------
        // Handler implementations for typed input ports
        // ----------------------------------------------------------------------

        //! Handler implementation for class
        void class_handler(
            FwIndexType portNum //!< The port number
        ) override;

        //! Handler implementation for guarded
        U32 guarded_handler(
            FwIndexType portNum, //!< The port number
            U32 a,
            Fw::StringBase& b,
            const Fw::StringBase& c
        ) override;

        //! Handler implementation for input
        void input_handler(
            FwIndexType portNum //!< The port number
        ) override;

        //! Handler implementation for m_first
        void m_first_handler(
            FwIndexType portNum //!< The port number
        ) override;

        //! Handler implementation for sync
        U32 sync_handler(
            FwIndexType portNum, //!< The port number
            U32 a,
            Fw::StringBase& b,
            const Fw::StringBase& c
        ) override;

        //! Handler implementation for this
        void this_handler(
            FwIndexType portNum //!< The port number
        ) override;

    };

  }

}

#endif
