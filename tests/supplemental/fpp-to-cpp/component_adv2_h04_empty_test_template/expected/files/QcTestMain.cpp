// ======================================================================
// \title  QcTestMain.cpp
// \author [user name]
// \brief  cpp file for Qc component test main function
// ======================================================================

#include "QcTester.hpp"

TEST(Nominal, toDo) {
  QcTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
