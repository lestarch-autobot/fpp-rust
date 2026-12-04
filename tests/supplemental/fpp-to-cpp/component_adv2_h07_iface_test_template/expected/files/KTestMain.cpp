// ======================================================================
// \title  KTestMain.cpp
// \author [user name]
// \brief  cpp file for K component test main function
// ======================================================================

#include "KTester.hpp"

TEST(Nominal, toDo) {
  I::KTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
