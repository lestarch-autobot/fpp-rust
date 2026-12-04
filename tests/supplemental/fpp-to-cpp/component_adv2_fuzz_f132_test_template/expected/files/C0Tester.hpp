// ======================================================================
// \title  C0Tester.hpp
// \author [user name]
// \brief  hpp file for C0 component test harness implementation class
// ======================================================================

#ifndef FzM_C0Tester_HPP
#define FzM_C0Tester_HPP

#include "[ local path prefix ]/C0GTestBase.hpp"
#include "[ local path prefix ]/C0.hpp"

namespace FzM {

  class C0Tester final :
    public C0GTestBase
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

      //! Construct object C0Tester
      C0Tester();

      //! Destroy object C0Tester
      ~C0Tester();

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
      C0 component;

  };

}

#endif
