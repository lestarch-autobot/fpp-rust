// ======================================================================
// \title  ATestMain.cpp
// \author [user name]
// \brief  cpp file for A component test main function
// ======================================================================

#include "ATester.hpp"

TEST(Nominal, toDo) {
  ATester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
