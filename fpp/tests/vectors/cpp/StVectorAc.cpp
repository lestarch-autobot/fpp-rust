// ======================================================================
// \title  StVectorAc.cpp
// \brief  cpp file for St vector
// ======================================================================

#include "Fw/Types/Assert.hpp"
#include "StVectorAc.hpp"

// ----------------------------------------------------------------------
// Constructors
// ----------------------------------------------------------------------

St ::
  St() :
    Serializable(),
    elements(),
    length(0)
{
  this->initElements();
}

St ::
  St(const std::initializer_list<Fw::String>& il) :
    Serializable(),
    elements(),
    length(0)
{
  this->initElements();
  *this = il;
}

St ::
  St(const St& obj) :
    Serializable(),
    elements(),
    length(0)
{
  this->initElements();
  *this = obj;
}

// ----------------------------------------------------------------------
// Operators
// ----------------------------------------------------------------------

St::ElementType& St ::
  operator[](const FwSizeType i)
{
  FW_ASSERT(i < this->length, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(this->length));
  return this->elements[i];
}

const St::ElementType& St ::
  operator[](const FwSizeType i) const
{
  FW_ASSERT(i < this->length, static_cast<FwAssertArgType>(i), static_cast<FwAssertArgType>(this->length));
  return this->elements[i];
}

St& St ::
  operator=(const St& obj)
{
  if (this != &obj) {
    this->length = obj.length;
    for (FwSizeType index = 0; index < this->length; index++) {
      this->elements[index] = obj.elements[index];
    }
  }
  return *this;
}

St& St ::
  operator=(const std::initializer_list<Fw::String>& il)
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

bool St ::
  operator==(const St& obj) const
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

bool St ::
  operator!=(const St& obj) const
{
  return !(*this == obj);
}

#ifdef BUILD_UT

std::ostream& operator<<(std::ostream& os, const St& obj) {
  Fw::String s;
  obj.toString(s);
  os << s;
  return os;
}

#endif

// ----------------------------------------------------------------------
// Public member functions
// ----------------------------------------------------------------------

FwSizeType St ::
  getLength() const
{
  return this->length;
}

void St ::
  setLength(const FwSizeType len)
{
  FW_ASSERT(len <= CAPACITY, static_cast<FwAssertArgType>(len), static_cast<FwAssertArgType>(CAPACITY));
  this->length = len;
}

Fw::Success St ::
  push(const Fw::StringBase& e)
{
  if (this->length >= CAPACITY) {
    return Fw::Success::FAILURE;
  }
  this->elements[this->length] = e;
  this->length++;
  return Fw::Success::SUCCESS;
}

Fw::Success St ::
  pop(Fw::StringBase& e)
{
  if (this->length == 0) {
    return Fw::Success::FAILURE;
  }
  this->length--;
  e = this->elements[this->length];
  return Fw::Success::SUCCESS;
}

Fw::SerializeStatus St ::
  serializeTo(
      Fw::SerialBufferBase& buffer,
      Fw::Endianness mode
  ) const
{
  Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
  // Serialize the length as a prefix
  status = buffer.serializeFrom(static_cast<U32>(this->length), mode);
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

Fw::SerializeStatus St ::
  deserializeFrom(
      Fw::SerialBufferBase& buffer,
      Fw::Endianness mode
  )
{
  Fw::SerializeStatus status = Fw::FW_SERIALIZE_OK;
  // Deserialize the length prefix
  U32 storedLength = 0;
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

FwSizeType St ::
  serializedSize() const
{
  FwSizeType size = SIZE_PREFIX_SERIALIZED_SIZE;
  for (FwSizeType index = 0; index < this->length; index++) {
    size += this->elements[index].serializedSize();
  }
  return size;
}

#if FW_SERIALIZABLE_TO_STRING

void St ::
  toString(Fw::StringBase& sb) const
{
  // Clear the output string
  sb = "";

  // Vector prefix
  sb += "[ ";

  for (FwSizeType index = 0; index < this->length; index++) {
    // Vector data
    Fw::String tmp;
    tmp = this->elements[index];

    if (index > 0) {
      sb += ", ";
    }
    sb += tmp;
  }

  // Vector suffix
  sb += " ]";
}

#endif

// ----------------------------------------------------------------------
// Private member functions
// ----------------------------------------------------------------------

void St ::
  initElements()
{
  for (FwSizeType index = 0; index < CAPACITY; index++) {
    this->elements[index].setBuffer(&this->buffers[index][0], sizeof this->buffers[index]);
  }
}
