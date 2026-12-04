// ======================================================================
// \title  ATester.cpp
// \author [user name]
// \brief  cpp file for A component test harness implementation class
// ======================================================================

#include "ATester.hpp"

// ----------------------------------------------------------------------
// Construction and destruction
// ----------------------------------------------------------------------

ATester ::
  ATester() :
    AGTestBase("ATester", ATester::MAX_HISTORY_SIZE),
    component("A")
{
  this->initComponents();
  this->connectPorts();
}

ATester ::
  ~ATester()
{
  this->component.deinit();
}

// ----------------------------------------------------------------------
// Tests
// ----------------------------------------------------------------------

void ATester ::
  toDo()
{
  // TODO
}
