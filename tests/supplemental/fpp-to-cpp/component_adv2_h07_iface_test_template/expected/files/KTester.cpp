// ======================================================================
// \title  KTester.cpp
// \author [user name]
// \brief  cpp file for K component test harness implementation class
// ======================================================================

#include "KTester.hpp"

namespace I {

  // ----------------------------------------------------------------------
  // Construction and destruction
  // ----------------------------------------------------------------------

  KTester ::
    KTester() :
      KGTestBase("KTester", KTester::MAX_HISTORY_SIZE),
      component("K")
  {
    this->initComponents();
    this->connectPorts();
    this->component.registerExternalParameters(&this->paramTesterDelegate);
  }

  KTester ::
    ~KTester()
  {
    this->component.deinit();
  }

  // ----------------------------------------------------------------------
  // Tests
  // ----------------------------------------------------------------------

  void KTester ::
    toDo()
  {
    // TODO
  }

}
