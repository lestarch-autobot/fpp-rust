// ======================================================================
// \title  BigTestMain.cpp
// \author [user name]
// \brief  cpp file for Big component test main function
// ======================================================================

#include "BigTester.hpp"

TEST(Nominal, toDo) {
  BigTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
