// ======================================================================
// \title  DTester.cpp
// \author [user name]
// \brief  cpp file for D component test harness implementation class
// ======================================================================

#include "DTester.hpp"

namespace AA {

  namespace B {

    namespace C {

      // ----------------------------------------------------------------------
      // Construction and destruction
      // ----------------------------------------------------------------------

      DTester ::
        DTester() :
          DGTestBase("DTester", DTester::MAX_HISTORY_SIZE),
          component("D")
      {
        this->initComponents();
        this->connectPorts();
      }

      DTester ::
        ~DTester()
      {
        this->component.deinit();
      }

      // ----------------------------------------------------------------------
      // Tests
      // ----------------------------------------------------------------------

      void DTester ::
        toDo()
      {
        // TODO
      }

    }

  }

}
