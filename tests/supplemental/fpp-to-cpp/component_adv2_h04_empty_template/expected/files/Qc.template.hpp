// ======================================================================
// \title  Qc.hpp
// \author [user name]
// \brief  hpp file for Qc component implementation class
// ======================================================================

#ifndef Qc_HPP
#define Qc_HPP

#include "[ local path prefix ]/QcComponentAc.hpp"

class Qc final :
  public QcComponentBase
{

  public:

    // ----------------------------------------------------------------------
    // Component construction and destruction
    // ----------------------------------------------------------------------

    //! Construct Qc object
    Qc(
        const char* const compName //!< The component name
    );

    //! Destroy Qc object
    ~Qc();

  private:

    // ----------------------------------------------------------------------
    // Handler implementations for typed input ports
    // ----------------------------------------------------------------------

    //! Handler implementation for p
    void p_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for q
    void q_handler(
        FwIndexType portNum //!< The port number
    ) override;

};

#endif
