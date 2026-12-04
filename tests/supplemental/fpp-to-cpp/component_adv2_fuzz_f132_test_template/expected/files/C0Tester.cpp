// ======================================================================
// \title  C0Tester.cpp
// \author [user name]
// \brief  cpp file for C0 component test harness implementation class
// ======================================================================

#include "C0Tester.hpp"

namespace FzM {

  // ----------------------------------------------------------------------
  // Construction and destruction
  // ----------------------------------------------------------------------

  C0Tester ::
    C0Tester() :
      C0GTestBase("C0Tester", C0Tester::MAX_HISTORY_SIZE),
      component("C0")
  {
    this->initComponents();
    this->connectPorts();
  }

  C0Tester ::
    ~C0Tester()
  {
    this->component.deinit();
  }

  // ----------------------------------------------------------------------
  // Tests
  // ----------------------------------------------------------------------

  void C0Tester ::
    toDo()
  {
    // TODO
  }

}
