// ======================================================================
// \title  FmtTester.cpp
// \author [user name]
// \brief  cpp file for Fmt component test harness implementation class
// ======================================================================

#include "FmtTester.hpp"

namespace M {

  // ----------------------------------------------------------------------
  // Construction and destruction
  // ----------------------------------------------------------------------

  FmtTester ::
    FmtTester() :
      FmtGTestBase("FmtTester", FmtTester::MAX_HISTORY_SIZE),
      component("Fmt")
  {
    this->initComponents();
    this->connectPorts();
    this->component.registerExternalParameters(&this->paramTesterDelegate);
  }

  FmtTester ::
    ~FmtTester()
  {
    this->component.deinit();
  }

  // ----------------------------------------------------------------------
  // Tests
  // ----------------------------------------------------------------------

  void FmtTester ::
    toDo()
  {
    // TODO
  }

}
