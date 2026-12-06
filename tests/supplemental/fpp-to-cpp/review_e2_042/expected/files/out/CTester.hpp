// ======================================================================
// \title  CTester.hpp
// \author [user name]
// \brief  hpp file for C component test harness implementation class
// ======================================================================

#ifndef MyLib_CTester_HPP
#define MyLib_CTester_HPP

#include "My Lib/Comp One/CGTestBase.hpp"
#include "My Lib/Comp One/C.hpp"

namespace MyLib {

  class CTester final :
    public CGTestBase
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

      //! Construct object CTester
      CTester();

      //! Destroy object CTester
      ~CTester();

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
      C component;

  };

}

#endif
