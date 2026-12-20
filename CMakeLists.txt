cmake_minimum_required(VERSION 3.21)

project(
  rMlib-Paper-Pro
  VERSION 0.1.0
  LANGUAGES CXX C)

set(CMAKE_DISABLE_IN_SOURCE_BUILD ON)
set(CMAKE_MODULE_PATH "${PROJECT_SOURCE_DIR}/cmake")
include(BuildTypes)
include(GNUInstallDirs)

set(CMAKE_CXX_STANDARD 17)

option(EMULATE "Run on a PC: the screen and input in an SDL window" OFF)
option(BUILTIN_FONT "Use the built-in Noto font instead of a system font" ON)
option(BUILD_TESTS "Build the unit tests (with EMULATE)" OFF)

find_package(tl-expected REQUIRED)
find_package(utf8cpp REQUIRED)
find_package(PkgConfig REQUIRED)

add_subdirectory(vendor EXCLUDE_FROM_ALL)
add_subdirectory(libs)

if(BUILD_TESTS)
  if(NOT EMULATE)
    message(FATAL_ERROR "The unit tests need EMULATE")
  endif()
  include(CTest)
  add_subdirectory(test)
endif()

# find_package(rMlib-Paper-Pro): rMlib::rMlib and rMlib::unistdpp
include(CMakePackageConfigHelpers)
set(CONFIG_DIR "${CMAKE_INSTALL_LIBDIR}/cmake/${PROJECT_NAME}")
install(
  EXPORT rMlibTargets
  NAMESPACE rMlib::
  DESTINATION "${CONFIG_DIR}")
configure_package_config_file(
  cmake/Config.cmake.in "${PROJECT_BINARY_DIR}/${PROJECT_NAME}Config.cmake"
  INSTALL_DESTINATION "${CONFIG_DIR}")
write_basic_package_version_file(
  "${PROJECT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake"
  COMPATIBILITY SameMinorVersion)
install(FILES "${PROJECT_BINARY_DIR}/${PROJECT_NAME}Config.cmake"
              "${PROJECT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake"
        DESTINATION "${CONFIG_DIR}")
