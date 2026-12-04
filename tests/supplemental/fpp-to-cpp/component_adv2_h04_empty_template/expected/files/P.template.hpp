// ======================================================================
// \title  P.hpp
// \author [user name]
// \brief  hpp file for P component implementation class
// ======================================================================

#ifndef P_HPP
#define P_HPP

#include "[ local path prefix ]/PComponentAc.hpp"

class P final :
  public PComponentBase
{

  public:

    // ----------------------------------------------------------------------
    // Component construction and destruction
    // ----------------------------------------------------------------------

    //! Construct P object
    P(
        const char* const compName //!< The component name
    );

    //! Destroy P object
    ~P();

};

#endif
