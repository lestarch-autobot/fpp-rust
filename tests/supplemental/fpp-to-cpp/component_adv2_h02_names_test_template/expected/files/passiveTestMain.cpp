// ======================================================================
// \title  passiveTestMain.cpp
// \author [user name]
// \brief  cpp file for passive component test main function
// ======================================================================

#include "passiveTester.hpp"

TEST(Nominal, toDo) {
  module::component::passiveTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
