# Compiled into rMlib, whose headers it uses
add_library(thick OBJECT thick.cpp)
target_include_directories(thick PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}
                                 PRIVATE ${PROJECT_SOURCE_DIR}/libs/rMlib/include)
target_link_libraries(thick PRIVATE tl::expected unistdpp)
