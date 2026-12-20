find_package(Catch2 3 REQUIRED)

add_executable(unit-tests TestUnistdpp.cpp TestRMLib.cpp)

find_program(CAT_EXE cat REQUIRED)
target_compile_definitions(
  unit-tests PRIVATE ASSETS_PATH="${CMAKE_CURRENT_SOURCE_DIR}/assets"
                     CAT_EXE="${CAT_EXE}")
target_link_libraries(unit-tests PRIVATE Catch2::Catch2WithMain rMlib
                                         unistdpp)

include("${Catch2_DIR}/Catch.cmake")
catch_discover_tests(unit-tests)
