// ======================================================================
// \title  C.hpp
// \author [user name]
// \brief  hpp file for C component implementation class
// ======================================================================

#ifndef C_HPP
#define C_HPP

#include "[ local path prefix ]/CComponentAc.hpp"

class C final :
  public CComponentBase
{

  public:

    // ----------------------------------------------------------------------
    // Component construction and destruction
    // ----------------------------------------------------------------------

    //! Construct C object
    C(
        const char* const compName //!< The component name
    );

    //! Destroy C object
    ~C();

  private:

    // ----------------------------------------------------------------------
    // Handler implementations for typed input ports
    // ----------------------------------------------------------------------

    //! Handler implementation for p
    //!
    //! port
    //! post port
    void p_handler(
        FwIndexType portNum, //!< The port number
        U32 a //!< post
    ) override;

};

#endif
