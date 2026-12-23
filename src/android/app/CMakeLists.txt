cmake_minimum_required(VERSION 3.31)
project(rally C CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
get_filename_component(src "${CMAKE_CURRENT_SOURCE_DIR}/../.." ABSOLUTE)

# Fused multiply-add would round race physics differently from the Linux and web builds,
# and char is unsigned on Android unless told otherwise.
add_compile_options(-O2 -ffp-contract=off -fsigned-char -Wall -Wextra)

find_package(game-activity REQUIRED CONFIG)
add_library(rally SHARED "${src}/android/android_main.cpp")
# nativewindow comes before android: phones find ANativeWindow_setFrameRate only there, and
# because that call is optional on old versions, a missing library shows up as a null call.
target_link_libraries(rally PRIVATE game-activity::game-activity_static nativewindow android log EGL GLESv3)
# The Java class looks this symbol up by name.
target_link_options(rally PRIVATE -u Java_com_google_androidgamesdk_GameActivity_initializeNativeCode -Wl,--no-undefined)
