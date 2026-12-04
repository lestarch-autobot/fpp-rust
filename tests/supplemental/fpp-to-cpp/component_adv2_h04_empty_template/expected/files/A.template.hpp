// ======================================================================
// \title  A.hpp
// \author [user name]
// \brief  hpp file for A component implementation class
// ======================================================================

#ifndef A_HPP
#define A_HPP

#include "[ local path prefix ]/AComponentAc.hpp"

class A final :
  public AComponentBase
{

  public:

    // ----------------------------------------------------------------------
    // Component construction and destruction
    // ----------------------------------------------------------------------

    //! Construct A object
    A(
        const char* const compName //!< The component name
    );

    //! Destroy A object
    ~A();

  private:

    // ----------------------------------------------------------------------
    // Handler implementations for typed input ports
    // ----------------------------------------------------------------------

    //! Handler implementation for p
    void p_handler(
        FwIndexType portNum //!< The port number
    ) override;

};

#endif
