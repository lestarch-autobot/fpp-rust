// ======================================================================
// \title  D.hpp
// \author [user name]
// \brief  hpp file for D component implementation class
// ======================================================================

#ifndef AA_B_C_D_HPP
#define AA_B_C_D_HPP

#include "[ local path prefix ]/DComponentAc.hpp"

namespace AA {

  namespace B {

    namespace C {

      class D final :
        public DComponentBase
      {

        public:

          // ----------------------------------------------------------------------
          // Component construction and destruction
          // ----------------------------------------------------------------------

          //! Construct D object
          D(
              const char* const compName //!< The component name
          );

          //! Destroy D object
          ~D();

      };

    }

  }

}

#endif
