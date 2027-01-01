// ======================================================================
// \title  QSerializableAc.cpp
// \brief  cpp file for Q struct
// ======================================================================

#include "Fw/Types/Assert.hpp"
#include "QSerializableAc.hpp"

// ----------------------------------------------------------------------
// Constructors
// ----------------------------------------------------------------------

Q ::
  Q() :
    Serializable(),
    m_v(),
    m_w(),
    m_x()
{

}

Q ::
  Q(
      const VV& v,
      const Type_of_w& w,
      const A& x
  ) :
    Serializable(),
    m_v(v),
    m_x(x)
{
  for (FwSizeType i = 0; i < 3; i++) {
    this->m_w[i] = w[i];
  }
}

Q ::
  Q(const Q& obj) :
    Serializable(),
    m_v(obj.m_v),
    m_x(obj.m_x)
{
  for (FwSizeType i = 0; i < 3; i++) {
    this->m_w[i] = obj.m_w[i];
  }
}

Q ::
  Q(
      const VV& v,
      const B& w,
      const A& x
  ) :
    Serializable(),
    m_v(v),
    m_x(x)
{
  for (FwSizeType i = 0; i < 3; i++) {
    this->m_w[i] = w;
  }
}

// ----------------------------------------------------------------------
// Operators
// ----------------------------------------------------------------------

Q& Q ::
  operator=(const Q& obj)
{
  if (this == &obj) {
    return *this;
  }

  set(obj.m_v, obj.m_w, obj.m_x);
  return *this;
}

bool Q ::
  operator==(const Q& obj) const
{
  if (this == &obj) { return true; }

  // Compare non-array members
  if (!(
    (this->m_v == obj.m_v) &&
    (this->m_x == obj.m_x)
  )) {
    return false;
  }

  // Compare array members
  for (FwSizeType i = 0; i < 3; i++) {
    if (!(this->m_w[i] == obj.m_w[i])) {
      return false;
    }
  }

  return true;
}

bool Q ::
  operator!=(const Q& obj) const
{
  return !(*this == obj);
}

#ifdef BUILD_UT

std::ostream& operator<<(std::ostream& os, const Q& obj) {
  Fw::String s;
  obj.toString(s);
  os << s.toChar();
  return os;
}

#endif

// ----------------------------------------------------------------------
// Member functions
// ----------------------------------------------------------------------

Fw::SerializeStatus Q ::
  serializeTo(
      Fw::SerialBufferBase& buffer,
      Fw::Endianness mode
  ) const
{
  Fw::SerializeStatus status;

  status = buffer.serializeFrom(this->m_v, mode);
  if (status != Fw::FW_SERIALIZE_OK) {
    return status;
  }
  for (FwSizeType i = 0; i < 3; i++) {
    status = buffer.serializeFrom(this->m_w[i], mode);
    if (status != Fw::FW_SERIALIZE_OK) {
      return status;
    }
  }
  status = buffer.serializeFrom(this->m_x, mode);
  if (status != Fw::FW_SERIALIZE_OK) {
    return status;
  }

  return status;
}

Fw::SerializeStatus Q ::
  deserializeFrom(
      Fw::SerialBufferBase& buffer,
      Fw::Endianness mode
  )
{
  Fw::SerializeStatus status;

  status = buffer.deserializeTo(this->m_v, mode);
  if (status != Fw::FW_SERIALIZE_OK) {
    return status;
  }
  for (FwSizeType i = 0; i < 3; i++) {
    status = buffer.deserializeTo(this->m_w[i], mode);
    if (status != Fw::FW_SERIALIZE_OK) {
      return status;
    }
  }
  status = buffer.deserializeTo(this->m_x, mode);
  if (status != Fw::FW_SERIALIZE_OK) {
    return status;
  }

  return status;
}

FwSizeType Q ::
  serializedSize() const
{
  FwSizeType size = 0;
  size += this->m_v.serializedSize();
  for (U32 index = 0; index < 3; index++) {
    size += this->m_w[index].serializedSize();
  }
  size += this->m_x.serializedSize();
  return size;
}

#if FW_SERIALIZABLE_TO_STRING

void Q ::
  toString(Fw::StringBase& sb) const
{
  Fw::String tmp;
  sb = "( ";

  // Format v
  sb += "v = ";
  this->m_v.toString(tmp);
  sb += tmp;
  sb += ", ";

  // Format w
  sb += "w = ";
  sb += "[ ";
  for (FwSizeType i = 0; i < 3; i++) {
    this->m_w[i].toString(tmp);
    if (i > 0) {
      sb += ", ";
    }
    sb += tmp;
  }
  sb += " ]";
  sb += ", ";

  // Format x
  sb += "x = ";
  this->m_x.toString(tmp);
  sb += tmp;
  sb += " )";
}

#endif

// ----------------------------------------------------------------------
// Setter functions
// ----------------------------------------------------------------------

void Q ::
  set(
      const VV& v,
      const Type_of_w& w,
      const A& x
  )
{
  this->m_v = v;
  this->m_x = x;

  for (FwSizeType i = 0; i < 3; i++) {
    this->m_w[i] = w[i];
  }
}

void Q ::
  set_v(const VV& v)
{
  this->m_v = v;
}

void Q ::
  set_w(const Type_of_w& w)
{
  for (FwSizeType i = 0; i < 3; i++) {
    this->m_w[i] = w[i];
  }
}

void Q ::
  set_x(const A& x)
{
  this->m_x = x;
}
