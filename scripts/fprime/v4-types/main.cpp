#include <cstdio>
#include <cstring>
#include "TSerializableAc.hpp"
#include "StVectorAc.hpp"
#include "VSVectorAc.hpp"
#include "VEVectorAc.hpp"
#include "VBVectorAc.hpp"
#include "VrVectorAc.hpp"
#include "V1VectorAc.hpp"
#include "FArrayAc.hpp"
#include "RAArrayAc.hpp"
#include "RSSerializableAc.hpp"
#include "Fw/Types/Serializable.hpp"
using namespace VT;
static int bad = 0;
#define CK(c) do { if (!(c)) { printf("FAIL %d %s\n", __LINE__, #c); bad++; } } while (0)
template <class V> void rt(const V& v) {
  U8 raw[4096]; Fw::ExternalSerializeBuffer b(raw, sizeof raw);
  CK(b.serializeFrom(v) == Fw::FW_SERIALIZE_OK);
  CK(b.getSize() == v.serializedSize());
  CK(b.getSize() <= V::SERIALIZED_SIZE);
  V w; CK(b.deserializeTo(w) == Fw::FW_SERIALIZE_OK); CK(w == v);
}
int main() {
  Fw::String s;
  C c; CK(c.getLength() == 2); CK(c[1] == 2.0f); c.toString(s); CK(s == "[ 1.0, 2.0 ]");
  C e({}); CK(e.getLength() == 0); e.toString(s); CK(s == "[  ]");
  F f; CK(f[0].getLength() == 1); CK(f[1].getLength() == 0); rt(f);
  VV vv; CK(vv.getLength() == 2); CK(vv[0].getLength() == 1); CK(vv[1].getLength() == 0); rt(vv);
  vv.toString(s); CK(s == "[ [ 1.0 ], [  ] ]");
  V1 v1; CK(v1.getLength() == 1); CK(v1[0].getLength() == 1); CK(v1[0][0] == 1.0f); rt(v1);
  B b; CK(b.getLength() == 0); CK(B::SERIALIZED_SIZE == 5); CK(b.serializedSize() == 2);
  CK(b.push(5) == Fw::Success::SUCCESS); CK(b.push(6) == Fw::Success::SUCCESS); CK(b.push(7) == Fw::Success::SUCCESS);
  CK(b.push(8) == Fw::Success::FAILURE); CK(b.serializedSize() == 5); rt(b);
  U8 raw[16]; Fw::ExternalSerializeBuffer sb(raw, sizeof raw); sb.serializeFrom(b);
  CK(raw[0] == 0 && raw[1] == 3 && raw[2] == 5 && raw[4] == 7);
  raw[1] = 4; CK(sb.deserializeTo(b) == Fw::FW_DESERIALIZE_SIZE_MISMATCH);
  U8 x = 0; CK(b.pop(x) == Fw::Success::SUCCESS); CK(x == 7); CK(b.getLength() == 2);
  b = {1, 2}; B b2(b); CK(b2 == b); b2.setLength(1); CK(b2 != b);
  St st; CK(st.getLength() == 2); CK(st[1] == "b\"c"); rt(st); St st2(st); CK(st2 == st);
  CK(st.push(Fw::String("zz")) == Fw::Success::SUCCESS); CK(st[2] == "zz"); Fw::String p; CK(st.pop(p) == Fw::Success::SUCCESS); CK(p == "zz");
  VS vs; CK(vs[0].get_a() == 1); CK(vs[1].get_b() == 2.0f); rt(vs);
  VE ve; CK(ve[1] == E::Y); rt(ve);
  VB vb; CK(vb[0] == true); rt(vb);
  Vr vr; CK(vr[0] == 4); rt(vr);
  T t; CK(t.get_x()[0] == 7); CK(t.get_v().getLength() == 2); rt(t);
  RA ra; CK(ra[0] == 1); ra.toString(s); CK(s == "[ 1, 1, 1 ]"); rt(ra);
  RS rs; CK(rs.get_w() == -3); rt(rs);
  printf("bad=%d\n", bad); return bad;
}
