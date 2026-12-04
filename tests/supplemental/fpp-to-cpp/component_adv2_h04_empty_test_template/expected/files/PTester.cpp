// ======================================================================
// \title  PTester.cpp
// \author [user name]
// \brief  cpp file for P component test harness implementation class
// ======================================================================

#include "PTester.hpp"

// ----------------------------------------------------------------------
// Construction and destruction
// ----------------------------------------------------------------------

PTester ::
  PTester() :
    PGTestBase("PTester", PTester::MAX_HISTORY_SIZE),
    component("P")
{
  this->initComponents();
  this->connectPorts();
}

PTester ::
  ~PTester()
{
  this->component.deinit();
}

// ----------------------------------------------------------------------
// Tests
// ----------------------------------------------------------------------

void PTester ::
  toDo()
{
  // TODO
}
