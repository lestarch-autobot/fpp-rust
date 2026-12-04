// ======================================================================
// \title  QcTester.cpp
// \author [user name]
// \brief  cpp file for Qc component test harness implementation class
// ======================================================================

#include "QcTester.hpp"

// ----------------------------------------------------------------------
// Construction and destruction
// ----------------------------------------------------------------------

QcTester ::
  QcTester() :
    QcGTestBase("QcTester", QcTester::MAX_HISTORY_SIZE),
    component("Qc")
{
  this->initComponents();
  this->connectPorts();
}

QcTester ::
  ~QcTester()
{
  this->component.deinit();
}

// ----------------------------------------------------------------------
// Tests
// ----------------------------------------------------------------------

void QcTester ::
  toDo()
{
  // TODO
}
