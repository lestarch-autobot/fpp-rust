// ======================================================================
// \title  passiveTester.cpp
// \author [user name]
// \brief  cpp file for passive component test harness implementation class
// ======================================================================

#include "passiveTester.hpp"

namespace module {

  namespace component {

    // ----------------------------------------------------------------------
    // Construction and destruction
    // ----------------------------------------------------------------------

    passiveTester ::
      passiveTester() :
        passiveGTestBase("passiveTester", passiveTester::MAX_HISTORY_SIZE),
        component("passive")
    {
      this->initComponents();
      this->connectPorts();
    }

    passiveTester ::
      ~passiveTester()
    {
      this->component.deinit();
    }

    // ----------------------------------------------------------------------
    // Tests
    // ----------------------------------------------------------------------

    void passiveTester ::
      toDo()
    {
      // TODO
    }

  }

}
