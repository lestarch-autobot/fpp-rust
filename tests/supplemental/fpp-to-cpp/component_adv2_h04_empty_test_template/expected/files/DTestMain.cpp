// ======================================================================
// \title  DTestMain.cpp
// \author [user name]
// \brief  cpp file for D component test main function
// ======================================================================

#include "DTester.hpp"

TEST(Nominal, toDo) {
  AA::B::C::DTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
