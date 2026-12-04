// ======================================================================
// \title  passiveTester.hpp
// \author [user name]
// \brief  hpp file for passive component test harness implementation class
// ======================================================================

#ifndef module_component_passiveTester_HPP
#define module_component_passiveTester_HPP

#include "[ local path prefix ]/passiveGTestBase.hpp"
#include "[ local path prefix ]/passive.hpp"

namespace module {

  namespace component {

    class passiveTester final :
      public passiveGTestBase
    {

      public:

        // ----------------------------------------------------------------------
        // Constants
        // ----------------------------------------------------------------------

        // Maximum size of histories storing events, telemetry, and port outputs
        static const FwSizeType MAX_HISTORY_SIZE = 10;

        // Instance ID supplied to the component instance under test
        static const FwEnumStoreType TEST_INSTANCE_ID = 0;

      public:

        // ----------------------------------------------------------------------
        // Construction and destruction
        // ----------------------------------------------------------------------

        //! Construct object passiveTester
        passiveTester();

        //! Destroy object passiveTester
        ~passiveTester();

      public:

        // ----------------------------------------------------------------------
        // Tests
        // ----------------------------------------------------------------------

        //! To do
        void toDo();

      private:

        // ----------------------------------------------------------------------
        // Helper functions
        // ----------------------------------------------------------------------

        //! Connect ports
        void connectPorts();

        //! Initialize components
        void initComponents();

      private:

        // ----------------------------------------------------------------------
        // Member variables
        // ----------------------------------------------------------------------

        //! The component under test
        passive component;

    };

  }

}

#endif
