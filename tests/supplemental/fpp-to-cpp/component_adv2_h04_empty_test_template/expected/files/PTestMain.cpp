// ======================================================================
// \title  PTestMain.cpp
// \author [user name]
// \brief  cpp file for P component test main function
// ======================================================================

#include "PTester.hpp"

TEST(Nominal, toDo) {
  PTester tester;
  tester.toDo();
}

int main(int argc, char** argv) {
  ::testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
