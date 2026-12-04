// ======================================================================
// \title  FmtTestMain.cpp
// \author [user name]
// \brief  cpp file for Fmt component test main function
// ======================================================================

#include "FmtTester.hpp"

TEST(Nominal, toDo) {
  M::FmtTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
