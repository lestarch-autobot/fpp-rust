// ======================================================================
// \title  C0TestMain.cpp
// \author [user name]
// \brief  cpp file for C0 component test main function
// ======================================================================

#include "C0Tester.hpp"

TEST(Nominal, toDo) {
  FzM::C0Tester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
