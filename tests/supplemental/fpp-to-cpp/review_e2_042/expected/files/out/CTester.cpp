// ======================================================================
// \title  CTester.cpp
// \author [user name]
// \brief  cpp file for C component test harness implementation class
// ======================================================================

#include "CTester.hpp"

namespace MyLib {

  // ----------------------------------------------------------------------
  // Construction and destruction
  // ----------------------------------------------------------------------

  CTester ::
    CTester() :
      CGTestBase("CTester", CTester::MAX_HISTORY_SIZE),
      component("C")
  {
    this->initComponents();
    this->connectPorts();
  }

  CTester ::
    ~CTester()
  {
    this->component.deinit();
  }

  // ----------------------------------------------------------------------
  // Tests
  // ----------------------------------------------------------------------

  void CTester ::
    toDo()
  {
    // TODO
  }

}
