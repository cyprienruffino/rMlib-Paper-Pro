add_library(unistdpp SHARED unistdpp.cpp file.cpp pipe.cpp poll.cpp socket.cpp
                            mmap.cpp process.cpp)
set_target_properties(unistdpp PROPERTIES VERSION ${PROJECT_VERSION}
                                          SOVERSION ${PROJECT_VERSION_MAJOR})

target_include_directories(
  unistdpp
  PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
         $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
  PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(unistdpp PUBLIC tl::expected)
target_compile_features(unistdpp PUBLIC cxx_std_17)

install(TARGETS unistdpp EXPORT rMlibTargets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
