# The game without its platform parts: scenes, mixer, services and the libraries they use.
# The app and tests/android both link this "game" target, so the tests run the shipped code.
get_filename_component(repository "${CMAKE_CURRENT_LIST_DIR}/../.." ABSOLUTE)
set(src "${repository}/src")
set(libs "${repository}/build/android-libs")
set(highway "${repository}/build/highway")
if(NOT EXISTS "${libs}/vorbis" OR NOT EXISTS "${highway}")
    message(FATAL_ERROR "Run scripts/setup_android_sdk.sh first")
endif()
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Fused multiply-add would round race physics differently from the Linux and web builds,
# and char is unsigned on Android unless told otherwise.
add_compile_options(-O2 -ffp-contract=off -fsigned-char)

add_library(png STATIC
    ${libs}/png/png.c ${libs}/png/pngerror.c ${libs}/png/pngget.c ${libs}/png/pngmem.c ${libs}/png/pngpread.c
    ${libs}/png/pngread.c ${libs}/png/pngrio.c ${libs}/png/pngrtran.c ${libs}/png/pngrutil.c ${libs}/png/pngset.c
    ${libs}/png/pngtrans.c ${libs}/png/pngwio.c ${libs}/png/pngwrite.c ${libs}/png/pngwtran.c ${libs}/png/pngwutil.c)
if(ANDROID_ABI STREQUAL "arm64-v8a")
    target_sources(png PRIVATE ${libs}/png/arm/arm_init.c ${libs}/png/arm/filter_neon_intrinsics.c
        ${libs}/png/arm/palette_neon_intrinsics.c)
endif()
configure_file(${libs}/png/scripts/pnglibconf.h.prebuilt png/pnglibconf.h COPYONLY)
target_include_directories(png SYSTEM PUBLIC ${libs}/png ${CMAKE_CURRENT_BINARY_DIR}/png)
target_link_libraries(png PUBLIC z m)

set(INCLUDE_INTTYPES_H 1)
set(INCLUDE_STDINT_H 1)
set(INCLUDE_SYS_TYPES_H 1)
foreach(bits 16 32 64)
    set(SIZE${bits} int${bits}_t)
    set(USIZE${bits} uint${bits}_t)
endforeach()
configure_file(${libs}/ogg/include/ogg/config_types.h.in ogg/ogg/config_types.h @ONLY)
set(vorbis_parts analysis bitrate block codebook envelope floor0 floor1 info lookup lpc lsp mapping0 mdct psy
    registry res0 sharedbook smallft synthesis vorbisfile window)
list(TRANSFORM vorbis_parts PREPEND ${libs}/vorbis/lib/)
list(TRANSFORM vorbis_parts APPEND .c)
add_library(vorbis STATIC ${libs}/ogg/src/bitwise.c ${libs}/ogg/src/framing.c ${vorbis_parts})
target_include_directories(vorbis SYSTEM PUBLIC ${libs}/ogg/include ${CMAKE_CURRENT_BINARY_DIR}/ogg ${libs}/vorbis/include)
target_include_directories(vorbis PRIVATE ${libs}/vorbis/lib)

add_library(hwy STATIC ${highway}/hwy/aligned_allocator.cc ${highway}/hwy/per_target.cc ${highway}/hwy/print.cc
    ${highway}/hwy/targets.cc)
target_include_directories(hwy SYSTEM PUBLIC ${highway})
target_compile_definitions(hwy PUBLIC HWY_STATIC_DEFINE)
foreach(library png vorbis hwy)
    target_compile_options(${library} PRIVATE -w)
endforeach()

# The three modules export the same entry point, so each gets its own name in the single library.
add_library(game INTERFACE)
function(add_game_part name)
    add_library(${name} STATIC ${ARGN})
    target_compile_options(${name} PRIVATE -Wall -Wextra)
    target_compile_definitions(${name} PRIVATE $<$<COMPILE_LANGUAGE:C>:_POSIX_C_SOURCE=200809L>)
    target_include_directories(${name} PRIVATE ${src}/abi ${src}/compat ${src}/scenes/common ${src}/host)
    target_link_libraries(${name} PRIVATE png vorbis hwy)
    target_link_libraries(game INTERFACE ${name})
endfunction()
foreach(scene front selection road)
    file(GLOB sources CONFIGURE_DEPENDS ${src}/scenes/${scene}/*.c ${src}/scenes/${scene}/*.cpp)
    add_game_part(${scene} ${sources})
    target_compile_definitions(${scene} PRIVATE wrf_get_scene=${scene}_get_scene)
endforeach()
file(GLOB common CONFIGURE_DEPENDS ${src}/scenes/common/*.c ${src}/scenes/common/*.cpp ${src}/compat/*.c)
add_game_part(shared ${common} ${src}/host/controller_input.cpp ${src}/host/game_files.cpp
    ${src}/host/module_services.cpp ${src}/host/native_mixer.cpp ${src}/host/scene_runner.cpp ${src}/host/touch_layout.cpp)
target_include_directories(game INTERFACE ${src}/abi ${src}/compat ${src}/scenes/common ${src}/host)
target_link_libraries(game INTERFACE png vorbis hwy)
