// ======================================================================
// \title  CmpTester.cpp
// \author [user name]
// \brief  cpp file for Cmp component test harness implementation class
// ======================================================================

#include "CmpTester.hpp"

namespace Ete {

  // ----------------------------------------------------------------------
  // Construction and destruction
  // ----------------------------------------------------------------------

  CmpTester ::
    CmpTester() :
      CmpGTestBase("CmpTester", CmpTester::MAX_HISTORY_SIZE),
      component("Cmp")
  {
    this->initComponents();
    this->connectPorts();
  }

  CmpTester ::
    ~CmpTester()
  {
    this->component.deinit();
  }

  // ----------------------------------------------------------------------
  // Tests
  // ----------------------------------------------------------------------

  void CmpTester ::
    toDo()
  {
    // TODO
  }

}
