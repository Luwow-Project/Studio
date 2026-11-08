cmake_minimum_required(VERSION 3.16)
project(LuwowStudio VERSION 0.1.0 LANGUAGES CXX)
if(APPLE)
    enable_language(OBJCXX)
endif()

# Set C++ standard
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Set output directories
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib_archive)

if(WIN32)
    # Define WIN32_LEAN_AND_MEAN to exclude rarely-used APIs.
    add_compile_definitions(
        WIN32_LEAN_AND_MEAN
    )
endif()

set(LUWOW_LIBRARY_MODE "STATIC" CACHE STRING "STATIC binds the libraries into runscript, SHARED builds them as DLLs runscript loads through .config.luau")
set_property(CACHE LUWOW_LIBRARY_MODE PROPERTY STRINGS STATIC SHARED)
set(LUWOW_EXECUTABLE_TARGET "LuwowStudio" CACHE STRING "Target name of the Luwow host executable")

# Luau
set(LUAU_ROOT ${CMAKE_SOURCE_DIR}/extern/luau)

# Core engine + executables
set(CORE_ROOT ${CMAKE_SOURCE_DIR}/extern/core)
set(CORE_CMAKE_ROOT ${CORE_ROOT}/cmake)
set(ENGINE_ROOT ${CORE_ROOT}/src/Engine)
set(LUWOW_STUDIO_ROOT ${CMAKE_SOURCE_DIR}/src/App)
set(LUWOW_SCRIPTS_ROOT ${CMAKE_SOURCE_DIR}/src/scripts)

include(${CORE_CMAKE_ROOT}/LuwowModules.cmake)

# Needed for StaticModules
set(RUN_SCRIPT_ROOT ${CORE_ROOT}/src/RunScript)
# set(RUN_PACKAGE_ROOT ${CORE_ROOT}/src/RunPackage)
set(COMPILE_ROOT ${CORE_ROOT}/src/Compile)

# Libraries
set(LIBRARY_ROOT ${CMAKE_SOURCE_DIR}/libraries)
set(GUI_ROOT ${LIBRARY_ROOT}/gui)
set(TASK_ROOT ${LIBRARY_ROOT}/task)
set(FS_ROOT ${LIBRARY_ROOT}/fs)
set(NET_ROOT ${LIBRARY_ROOT}/net)
set(SIGNAL_ROOT ${LIBRARY_ROOT}/signal)

# Libuv
set(LIBUV_ROOT ${CMAKE_SOURCE_DIR}/extern/libuv)

# Luau build
option(LUAU_BUILD_CLI "Build CLI" OFF)
option(LUAU_BUILD_TESTS "Build tests" OFF)
add_subdirectory(${LUAU_ROOT})

luwow_export_luau_api()

# Core engine
add_subdirectory(${ENGINE_ROOT})

# Libraries
if(WIN32 OR APPLE)
    add_subdirectory(${GUI_ROOT}/src)
endif()

add_subdirectory(${TASK_ROOT}/src)
add_subdirectory(${FS_ROOT}/src)
add_subdirectory(${SIGNAL_ROOT}/src)
add_subdirectory(${NET_ROOT}/src)

# Copy the LSP types from the libraries to the build/generated types folder
function(copy_library_types)
    set(TYPES_DIRECTORY "${CMAKE_BINARY_DIR}/generated/types")
    foreach(library_name IN LISTS ARGN)
        configure_file("${LIBRARY_ROOT}/${library_name}/scripts/${library_name}.luau" "${TYPES_DIRECTORY}/${library_name}.luau" COPYONLY)
    endforeach()
endfunction()
copy_library_types(fs gui net signal task)

# Only the static uv_a is linked, skip building uv.dll
set(LIBUV_BUILD_SHARED OFF CACHE BOOL "" FORCE)
add_subdirectory(${LIBUV_ROOT})

luwow_generate_static_modules()

# Executables
add_subdirectory(${COMPILE_ROOT})
# add_subdirectory(${RUN_SCRIPT_ROOT})
# add_subdirectory(${RUN_PACKAGE_ROOT})
add_subdirectory(${LUWOW_STUDIO_ROOT})
