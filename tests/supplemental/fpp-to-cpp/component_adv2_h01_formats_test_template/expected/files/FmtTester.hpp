// ======================================================================
// \title  FmtTester.hpp
// \author [user name]
// \brief  hpp file for Fmt component test harness implementation class
// ======================================================================

#ifndef M_FmtTester_HPP
#define M_FmtTester_HPP

#include "[ local path prefix ]/FmtGTestBase.hpp"
#include "[ local path prefix ]/Fmt.hpp"

namespace M {

  class FmtTester final :
    public FmtGTestBase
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

      //! Construct object FmtTester
      FmtTester();

      //! Destroy object FmtTester
      ~FmtTester();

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
      Fmt component;

  };

}

#endif
