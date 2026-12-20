# Compiled into rMlib
add_library(stb OBJECT stb.c)
target_include_directories(stb PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
