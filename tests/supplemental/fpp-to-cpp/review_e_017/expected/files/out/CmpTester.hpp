// ======================================================================
// \title  CmpTester.hpp
// \author [user name]
// \brief  hpp file for Cmp component test harness implementation class
// ======================================================================

#ifndef Ete_CmpTester_HPP
#define Ete_CmpTester_HPP

#include "CmpGTestBase.hpp"
#include "Cmp.hpp"

namespace Ete {

  class CmpTester final :
    public CmpGTestBase
  {

    public:

      // ----------------------------------------------------------------------
      // Constants
      // ----------------------------------------------------------------------

      // Maximum size of histories storing events, telemetry, and port outputs
      static const FwSizeType MAX_HISTORY_SIZE = 10;

      // Instance ID supplied to the component instance under test
      static const FwEnumStoreType TEST_INSTANCE_ID = 0;

      // Queue depth supplied to the component instance under test
      static const FwSizeType TEST_INSTANCE_QUEUE_DEPTH = 10;

    public:

      // ----------------------------------------------------------------------
      // Construction and destruction
      // ----------------------------------------------------------------------

      //! Construct object CmpTester
      CmpTester();

      //! Destroy object CmpTester
      ~CmpTester();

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
      Cmp component;

  };

}

#endif
