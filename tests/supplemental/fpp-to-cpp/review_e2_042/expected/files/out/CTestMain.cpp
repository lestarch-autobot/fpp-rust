// ======================================================================
// \title  CTestMain.cpp
// \author [user name]
// \brief  cpp file for C component test main function
// ======================================================================

#include "CTester.hpp"

TEST(Nominal, toDo) {
  MyLib::CTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
