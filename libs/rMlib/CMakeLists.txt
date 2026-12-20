set(RMLIB_SOURCES Device.cpp Canvas.cpp Qtfb.cpp)
if(EMULATE)
  list(APPEND RMLIB_SOURCES EmulatedFramebuffer.cpp EmulatedInput.cpp)
else()
  list(APPEND RMLIB_SOURCES FrameBuffer.cpp Input.cpp)
endif()

add_library(rMlib SHARED ${RMLIB_SOURCES} $<TARGET_OBJECTS:thick>
                         $<TARGET_OBJECTS:stb>)
set_target_properties(rMlib PROPERTIES VERSION ${PROJECT_VERSION}
                                       SOVERSION ${PROJECT_VERSION_MAJOR})

target_include_directories(
  rMlib
  PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
         $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/rmlib>
  PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}
          $<TARGET_PROPERTY:thick,INTERFACE_INCLUDE_DIRECTORIES>
          $<TARGET_PROPERTY:stb,INTERFACE_INCLUDE_DIRECTORIES>)

target_link_libraries(
  rMlib
  PUBLIC tl::expected unistdpp
  PRIVATE utf8cpp::utf8cpp)
target_compile_features(rMlib PUBLIC cxx_std_17)

if(EMULATE)
  find_package(SDL2 REQUIRED)
  find_package(Threads REQUIRED)
  # SDL in the public headers too (its key codes): apps build against the
  # emulator's API
  target_link_libraries(rMlib PUBLIC SDL2::SDL2 PRIVATE Threads::Threads)
  target_compile_definitions(rMlib PUBLIC EMULATE EMULATE_SCALE=2)
else()
  pkg_check_modules(EVDEV REQUIRED IMPORTED_TARGET libevdev)
  pkg_check_modules(UDEV REQUIRED IMPORTED_TARGET libudev)
  target_link_libraries(rMlib PRIVATE PkgConfig::EVDEV PkgConfig::UDEV)
endif()

if(BUILTIN_FONT)
  target_compile_definitions(rMlib PRIVATE BUILTIN_FONT)
  target_include_directories(
    rMlib PRIVATE $<TARGET_PROPERTY:NotoFont,INTERFACE_INCLUDE_DIRECTORIES>)
  add_dependencies(rMlib NotoFontHeader)
endif()

install(TARGETS rMlib EXPORT rMlibTargets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/rmlib)
