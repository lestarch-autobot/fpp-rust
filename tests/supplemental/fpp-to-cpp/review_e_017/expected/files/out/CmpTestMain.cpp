// ======================================================================
// \title  CmpTestMain.cpp
// \author [user name]
// \brief  cpp file for Cmp component test main function
// ======================================================================

#include "CmpTester.hpp"

TEST(Nominal, toDo) {
  Ete::CmpTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
