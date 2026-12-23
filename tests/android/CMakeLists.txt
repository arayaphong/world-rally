# Command line programs that qemu-aarch64-static runs on a PC, see verify_arm64.py.
cmake_minimum_required(VERSION 3.31)
project(rally_tests C CXX)
include(${CMAKE_CURRENT_SOURCE_DIR}/../../src/android/game.cmake)
add_link_options(-static)

add_executable(race_trace race_trace.cpp)
target_link_libraries(race_trace PRIVATE game)
target_include_directories(race_trace PRIVATE ${src}/scenes/road)
foreach(test simd_blit race_progress road_input controller_input resource_cache)
    add_executable(${test} ${repository}/tests/native/unit/${test}.cpp)
    target_link_libraries(${test} PRIVATE game)
    target_include_directories(${test} PRIVATE ${src}/scenes/road)
endforeach()
