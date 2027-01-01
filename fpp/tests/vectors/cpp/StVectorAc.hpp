// ======================================================================
// \title  StVectorAc.hpp
// \brief  hpp file for St vector
// ======================================================================

#ifndef StVectorAc_HPP
#define StVectorAc_HPP

#include <initializer_list>

#include "Fw/FPrimeBasicTypes.hpp"
#include "Fw/Types/ExternalString.hpp"
#include "Fw/Types/Serializable.hpp"
#include "Fw/Types/String.hpp"
#include "Fw/Types/SuccessEnumAc.hpp"
#include "FwSizeStoreTypeAliasAc.hpp"

class St :
  public Fw::Serializable
{

  public:

    // ----------------------------------------------------------------------
    // Types
    // ----------------------------------------------------------------------

    //! The element type
    using ElementType = Fw::ExternalString;

  public:

    // ----------------------------------------------------------------------
    // Constants
    // ----------------------------------------------------------------------

    enum {
      //! The maximum size of the vector
      CAPACITY = 3,
      //! The string size of each element
      ELEMENT_STRING_SIZE = 80,
      //! The buffer size of each element
      ELEMENT_BUFFER_SIZE = Fw::StringBase::BUFFER_SIZE(ELEMENT_STRING_SIZE),
      //! The serialized size of each element
      ELEMENT_SERIALIZED_SIZE = Fw::StringBase::STATIC_SERIALIZED_SIZE(ELEMENT_STRING_SIZE),
      //! The serialized size of the length prefix
      SIZE_PREFIX_SERIALIZED_SIZE = sizeof(U32),
      //! The maximum size of the serial representation
      SERIALIZED_SIZE = SIZE_PREFIX_SERIALIZED_SIZE + CAPACITY * ELEMENT_SERIALIZED_SIZE
    };

  public:

    // ----------------------------------------------------------------------
    // Constructors
    // ----------------------------------------------------------------------

    //! Constructor (default value)
    St();

    //! Constructor (initializer list)
    St(
        const std::initializer_list<Fw::String>& il //!< The initializer list
    );

    //! Copy constructor
    St(
        const St& obj //!< The source object
    );

  public:

    // ----------------------------------------------------------------------
    // Operators
    // ----------------------------------------------------------------------

    //! Subscript operator
    ElementType& operator[](
        const FwSizeType i //!< The subscript index
    );

    //! Const subscript operator
    const ElementType& operator[](
        const FwSizeType i //!< The subscript index
    ) const;

    //! Copy assignment operator (object)
    St& operator=(
        const St& obj //!< The source object
    );

    //! Copy assignment operator (initializer list)
    St& operator=(
        const std::initializer_list<Fw::String>& il //!< The initializer list
    );

    //! Equality operator
    bool operator==(
        const St& obj //!< The other object
    ) const;

    //! Inequality operator
    bool operator!=(
        const St& obj //!< The other object
    ) const;

#ifdef BUILD_UT

    //! Ostream operator
    friend std::ostream& operator<<(
        std::ostream& os, //!< The ostream
        const St& obj //!< The object
    );

#endif

  public:

    // ----------------------------------------------------------------------
    // Public member functions
    // ----------------------------------------------------------------------

    //! Get the current length of the vector
    FwSizeType getLength() const;

    //! Set the current length of the vector
    void setLength(
        const FwSizeType len //!< The length
    );

    //! Push an element onto the end of the vector
    Fw::Success push(
        const Fw::StringBase& e //!< The element to push
    );

    //! Pop the last element off the vector
    Fw::Success pop(
        Fw::StringBase& e //!< The popped element
    );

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

    //! Get the dynamic serialized size of the vector
    FwSizeType serializedSize() const;

#if FW_SERIALIZABLE_TO_STRING

    //! Convert vector to string
    void toString(
        Fw::StringBase& sb //!< The StringBase object to hold the result
    ) const;

#endif

  private:

    // ----------------------------------------------------------------------
    // Private member functions
    // ----------------------------------------------------------------------

    //! Initialize elements
    void initElements();

  private:

    // ----------------------------------------------------------------------
    // Member variables
    // ----------------------------------------------------------------------

    //! The char buffers
    char buffers[CAPACITY][ELEMENT_BUFFER_SIZE];

    //! The vector elements
    ElementType elements[CAPACITY];

    //! The current length of the vector
    FwSizeType length;

};

#endif
