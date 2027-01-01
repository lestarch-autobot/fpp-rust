// ======================================================================
// \title  VTVectorAc.cpp
// \brief  cpp file for VT vector
// ======================================================================

#include "Fw/Types/Assert.hpp"
#include "VTVectorAc.hpp"

// ----------------------------------------------------------------------
// Constructors
// ----------------------------------------------------------------------

VT ::
  VT() :
    Serializable(),
    elements(),
    length(0)
{

}

VT ::
  VT(const std::initializer_list<ElementType>& il) :
    Serializable(),
    elements(),
    length(0)
{
  *this = il;
}

VT ::
  VT(const VT& obj) :
    Serializable(),
    elements(),
    length(0)
{
  *this = obj;
}

// ----------------------------------------------------------------------
// Operators
// ----------------------------------------------------------------------

VT::ElementType& VT ::
  operator[](const FwSizeType i)
{
  FW_ASSERT(i < this->length, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(this->length));
  return this->elements[i];
}

const VT::ElementType& VT ::
  operator[](const FwSizeType i) const
{
  FW_ASSERT(i < this->length, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(this->length));
  return this->elements[i];
}

VT& VT ::
  operator=(const VT& obj)
{
  if (this != &obj) {
    this->length = obj.length;
    for (FwSizeType index = 0; index < this->length; index++) {
      this->elements[index] = obj.elements[index];
    }
  }
  return *this;
}

VT& VT ::
  operator=(const std::initializer_list<ElementType>& il)
{
  // Check that the initializer does not exceed the capacity
  FW_ASSERT(il.size() <= CAPACITY, static_cast<FwAssertArgType>(il.size()), static_cast<FwAssertArgType>(CAPACITY));
  this->length = static_cast<FwSizeType>(il.size());
  FwSizeType i = 0;
  for (const auto& e : il) {
    this->elements[i] = e;
    i++;
  }
  return *this;
}

bool VT ::
  operator==(const VT& obj) const
{
  if (this->length != obj.length) {
    return false;
  }
  for (FwSizeType index = 0; index < this->length; index++) {
    if (!((*this)[index] == obj[index])) {
      return false;
    }
  }
  return true;
}

bool VT ::
  operator!=(const VT& obj) const
{
  return !(*this == obj);
}

#ifdef BUILD_UT

std::ostream& operator<<(std::ostream& os, const VT& obj) {
  Fw::String s;
  obj.toString(s);
  os << s;
  return os;
}

#endif

// ----------------------------------------------------------------------
// Public member functions
// ----------------------------------------------------------------------

FwSizeType VT ::
  getLength() const
{
  return this->length;
}

void VT ::
  setLength(const FwSizeType len)
{
  FW_ASSERT(len <= CAPACITY, static_cast<FwAssertArgType>(len), static_cast<FwAssertArgType>(CAPACITY));
  this->length = len;
}

Fw::Success VT ::
  push(const ElementType& e)
{
  if (this->length >= CAPACITY) {
    return Fw::Success::FAILURE;
  }
  this->elements[this->length] = e;
  this->length++;
  return Fw::Success::SUCCESS;
}

Fw::Success VT ::
  pop(ElementType& e)
{
  if (this->length == 0) {
    return Fw::Success::FAILURE;
  }
  this->length--;
  e = this->elements[this->length];
  return Fw::Success::SUCCESS;
}

Fw::SerializeStatus VT ::
  serializeTo(
      Fw::SerialBufferBase& buffer,
      Fw::Endianness mode
  ) const
{
  Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
  // Serialize the length as a prefix
  status = buffer.serializeFrom(static_cast<FwSizeStoreType>(this->length), mode);
  if (status != Fw::FW_SERIALIZE_OK) {
    return status;
  }
  for (FwSizeType index = 0; index < this->length; index++) {
    status = buffer.serializeFrom((*this)[index], mode);
    if (status != Fw::FW_SERIALIZE_OK) {
      return status;
    }
  }
  return status;
}

Fw::SerializeStatus VT ::
  deserializeFrom(
      Fw::SerialBufferBase& buffer,
      Fw::Endianness mode
  )
{
  Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
  // Deserialize the length prefix
  FwSizeStoreType storedLength = 0;
  status = buffer.deserializeTo(storedLength, mode);
  if (status != Fw::FW_SERIALIZE_OK) {
    return status;
  }
  if (static_cast<FwSizeType>(storedLength) > static_cast<FwSizeType>(CAPACITY)) {
    return Fw::FW_DESERIALIZE_SIZE_MISMATCH;
  }
  this->length = static_cast<FwSizeType>(storedLength);
  for (FwSizeType index = 0; index < this->length; index++) {
    status = buffer.deserializeTo((*this)[index], mode);
    if (status != Fw::FW_SERIALIZE_OK) {
      return status;
    }
  }
  return status;
}

FwSizeType VT ::
  serializedSize() const
{
  return SIZE_PREFIX_SERIALIZED_SIZE + this->length * ELEMENT_SERIALIZED_SIZE;
}

#if FW_SERIALIZABLE_TO_STRING

void VT ::
  toString(Fw::StringBase& sb) const
{
  // Clear the output string
  sb = "";

  // Vector prefix
  sb += "[ ";

  for (FwSizeType index = 0; index < this->length; index++) {
    // Vector data
    Fw::String tmp;
    this->elements[index].toString(tmp);

    if (index > 0) {
      sb += ", ";
    }
    sb += tmp;
  }

  // Vector suffix
  sb += " ]";
}

#endif
