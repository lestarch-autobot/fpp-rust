// ======================================================================
// \title  DTester.hpp
// \author [user name]
// \brief  hpp file for D component test harness implementation class
// ======================================================================

#ifndef AA_B_C_DTester_HPP
#define AA_B_C_DTester_HPP

#include "[ local path prefix ]/DGTestBase.hpp"
#include "[ local path prefix ]/D.hpp"

namespace AA {

  namespace B {

    namespace C {

      class DTester final :
        public DGTestBase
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

          //! Construct object DTester
          DTester();

          //! Destroy object DTester
          ~DTester();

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
          D component;

      };

    }

  }

}

#endif
