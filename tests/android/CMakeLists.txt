# Command line programs for a PC. The ones for ARM64 run in qemu-aarch64-static, see verify_arm64.py.
cmake_minimum_required(VERSION 3.31)
project(rally_tests C CXX)
include(${CMAKE_CURRENT_SOURCE_DIR}/../../src/android/game.cmake)

if(NOT ANDROID)
    # The C libraries may come from an older gcc, whose libstdc++ must not be found first.
    set(CMAKE_C_IMPLICIT_LINK_DIRECTORIES "")
    # Real OpenGL ES from Mesa, see verify_renderer.py.
    add_executable(start_screen start_screen.cpp ${src}/android/gl_renderer.cpp
        ${src}/android/android_frontend.cpp)
    target_include_directories(start_screen PRIVATE ${src}/android)
    target_link_libraries(start_screen PRIVATE game EGL GLESv2)
    return()
endif()
add_link_options(-static)

add_executable(race_trace race_trace.cpp)
target_link_libraries(race_trace PRIVATE game)
target_include_directories(race_trace PRIVATE ${src}/scenes/road)
foreach(test simd_blit race_progress road_input road_pause controller_input resource_cache touch_layout
        image scene_host scene_module setup json_reader track_files road_picture world_view road_ai road_collision road_driving road_height road_weapons)
    add_executable(${test} ${repository}/tests/native/unit/${test}.cpp)
    target_link_libraries(${test} PRIVATE game)
    target_include_directories(${test} PRIVATE ${src}/scenes/road)
endforeach()
add_executable(frame_stats frame_stats.cpp)
target_include_directories(frame_stats PRIVATE ${src}/android ${repository}/tests/native/unit)
add_executable(sound_queue sound_queue.cpp)
target_include_directories(sound_queue PRIVATE ${src}/android ${repository}/tests/native/unit)
# android_audio.cpp and the mixer play into the pretend AAudio device inside this test.
add_executable(android_audio android_audio.cpp ${src}/android/android_audio.cpp)
target_include_directories(android_audio PRIVATE ${src}/android ${repository}/tests/native/unit)
target_link_libraries(android_audio PRIVATE game)
add_executable(saves saves.cpp ${src}/android/asset_files.cpp ${src}/android/android_frontend.cpp
    ${src}/android/android_audio.cpp)
target_include_directories(saves PRIVATE ${src}/android ${repository}/tests/native/unit)
target_link_libraries(saves PRIVATE game)
