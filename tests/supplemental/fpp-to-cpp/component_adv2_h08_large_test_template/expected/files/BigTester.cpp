// ======================================================================
// \title  BigTester.cpp
// \author [user name]
// \brief  cpp file for Big component test harness implementation class
// ======================================================================

#include "BigTester.hpp"

// ----------------------------------------------------------------------
// Construction and destruction
// ----------------------------------------------------------------------

BigTester ::
  BigTester() :
    BigGTestBase("BigTester", BigTester::MAX_HISTORY_SIZE),
    component("Big")
{
  this->initComponents();
  this->connectPorts();
}

BigTester ::
  ~BigTester()
{
  this->component.deinit();
}

// ----------------------------------------------------------------------
// Tests
// ----------------------------------------------------------------------

void BigTester ::
  toDo()
{
  // TODO
}
