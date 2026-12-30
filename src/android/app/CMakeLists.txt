cmake_minimum_required(VERSION 3.31)
project(rally C CXX)
include(${CMAKE_CURRENT_SOURCE_DIR}/../game.cmake)

find_package(game-activity REQUIRED CONFIG)
file(GLOB sources CONFIGURE_DEPENDS ${src}/android/*.cpp)
add_library(rally SHARED ${sources})
target_sources(rally PRIVATE ${src}/host/gl_world.cpp)
target_compile_options(rally PRIVATE -Wall -Wextra)
# nativewindow comes before android: phones find ANativeWindow_setFrameRate only there, and
# because that call is optional on old versions, a missing library shows up as a null call.
target_link_libraries(rally PRIVATE game game-activity::game-activity_static nativewindow android aaudio log EGL GLESv3)
# The Java class looks this symbol up by name.
target_link_options(rally PRIVATE -u Java_com_google_androidgamesdk_GameActivity_initializeNativeCode -Wl,--no-undefined)
