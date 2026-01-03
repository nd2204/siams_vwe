cmake_minimum_required(VERSION 3.15)

project(svwe VERSION 0.0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS TRUE)

set(TARGET_NAME ${PROJECT_NAME})

file(GLOB_RECURSE CORE_SRC "src/*.cpp")
add_library(${TARGET_NAME} SHARED ${CORE_SRC})
target_include_directories(${TARGET_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

# platform specific opts

if (ANDROID)
  # Support Android 15 16k page size
  target_link_options(${TARGET_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
elseif (IOS)
  set_target_properties(${TARGET_NAME} PROPERTIES
    FRAMEWORK TRUE
    MACOSX_FRAMEWORK_INDENTIFIER com.dnqb.svwe
  )
elseif (WIN32)
  # window dll
elseif (APPLE)
  # macOS dylib
else()
  # Linux shared object (.so)
endif()
