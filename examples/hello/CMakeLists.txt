# An app built against the installed library, as any app is
cmake_minimum_required(VERSION 3.21)
project(rmlib-hello LANGUAGES CXX)

find_package(rMlib-Paper-Pro REQUIRED)

add_executable(rmlib-hello main.cpp)
target_link_libraries(rmlib-hello PRIVATE rMlib::rMlib)
install(TARGETS rmlib-hello)
