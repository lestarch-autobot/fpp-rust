// ======================================================================
// \title  QSerializableAc.hpp
// \brief  hpp file for Q struct
// ======================================================================

#ifndef QSerializableAc_HPP
#define QSerializableAc_HPP

#include "AVectorAc.hpp"
#include "BVectorAc.hpp"
#include "Fw/FPrimeBasicTypes.hpp"
#include "Fw/Types/ExternalString.hpp"
#include "Fw/Types/Serializable.hpp"
#include "Fw/Types/String.hpp"
#include "VVVectorAc.hpp"

class Q :
  public Fw::Serializable
{

  public:

    // ----------------------------------------------------------------------
    // Types
    // ----------------------------------------------------------------------

    //! The type of w
    using Type_of_w = B[3];

  public:

    // ----------------------------------------------------------------------
    // Constants
    // ----------------------------------------------------------------------

    enum {
      //! The size of the serial representation
      SERIALIZED_SIZE =
        VV::SERIALIZED_SIZE +
        B::SERIALIZED_SIZE * 3 +
        A::SERIALIZED_SIZE
    };

  public:

    // ----------------------------------------------------------------------
    // Constructors
    // ----------------------------------------------------------------------

    //! Constructor (default value)
    Q();

    //! Member constructor
    Q(
        const VV& v,
        const Type_of_w& w,
        const A& x
    );

    //! Copy constructor
    Q(
        const Q& obj //!< The source object
    );

    //! Member constructor (scalar values for arrays)
    Q(
        const VV& v,
        const B& w,
        const A& x
    );

  public:

    // ----------------------------------------------------------------------
    // Operators
    // ----------------------------------------------------------------------

    //! Copy assignment operator
    Q& operator=(
        const Q& obj //!< The source object
    );

    //! Equality operator
    bool operator==(
        const Q& obj //!< The other object
    ) const;

    //! Inequality operator
    bool operator!=(
        const Q& obj //!< The other object
    ) const;

#ifdef BUILD_UT

    //! Ostream operator
    friend std::ostream& operator<<(
        std::ostream& os, //!< The ostream
        const Q& obj //!< The object
    );

#endif

  public:

    // ----------------------------------------------------------------------
    // Member functions
    // ----------------------------------------------------------------------

    //! Serialization
    Fw::SerializeStatus serializeTo(
        Fw::SerialBufferBase& buffer, //!< The serial buffer
        Fw::Endianness mode = Fw::Endianness::BIG //!< Endianness of serialized buffer
    ) const;

    //! Deserialization
    Fw::SerializeStatus deserializeFrom(
        Fw::SerialBufferBase& buffer, //!< The serial buffer
        Fw::Endianness mode = Fw::Endianness::BIG //!< Endianness of serialized buffer
    );

    //! Get the dynamic serialized size of the struct
    FwSizeType serializedSize() const;

#if FW_SERIALIZABLE_TO_STRING

    //! Convert struct to string
    void toString(
        Fw::StringBase& sb //!< The StringBase object to hold the result
    ) const;

#endif

    // ----------------------------------------------------------------------
    // Getter functions
    // ----------------------------------------------------------------------

    //! Get member v
    VV& get_v()
    {
      return this->m_v;
    }

    //! Get member v (const)
    const VV& get_v() const
    {
      return this->m_v;
    }

    //! Get member w
    Type_of_w& get_w()
    {
      return this->m_w;
    }

    //! Get member w (const)
    const Type_of_w& get_w() const
    {
      return this->m_w;
    }

    //! Get member x
    A& get_x()
    {
      return this->m_x;
    }

    //! Get member x (const)
    const A& get_x() const
    {
      return this->m_x;
    }

    // ----------------------------------------------------------------------
    // Setter functions
    // ----------------------------------------------------------------------

    //! Set all members
    void set(
        const VV& v,
        const Type_of_w& w,
        const A& x
    );

    //! Set member v
    void set_v(const VV& v);

    //! Set member w
    void set_w(const Type_of_w& w);

    //! Set member x
    void set_x(const A& x);

  protected:

    // ----------------------------------------------------------------------
    // Member variables
    // ----------------------------------------------------------------------

    VV m_v;
    B m_w[3];
    A m_x;

};

#endif
