#!/usr/bin/env bash
project_dir=$(pwd)

if [[ ! -d "$project_dir/core" || ! -f "$project_dir/build.ps1" ]]; then
  echo "core directory not found in the project root. Please ensure you are in the correct directory."
  exit 1
fi

if ! cmake --version > /dev/null 2>&1 ; then
  echo "CMake is not installed. Please install CMake to proceed."
  echo "Refer to the CMake installation guide: https://cmake.org/install/"
  exit 1
fi

uname_output=$(uname -s)
is_win=0
is_mac=0
if [[ "$uname_output" == "Linux" ]]; then
  # We're building on Linux
  nop
elif [[ "$uname_output" == "Darwin" ]]; then
  # We're building on macOS
  is_mac=1
elif [[ "$uname_output" == "MINGW64_NT"* || "$uname_output" == "MSYS_NT"* ]]; then
  is_win=1
  cmake_flags=(
    -DCMAKE_C_COMPILER="x86_64-w64-mingw32-gcc.exe"
    -DCMAKE_CXX_COMPILER="x86_64-w64-mingw32-g++.exe"
  )
else
  echo "Unsupported operating system: $uname_output"
  exit 1
fi

if ! ninja --version > /dev/null 2>&1; then
  echo "Ninja is not installed. Please install Ninja to proceed."
  echo "Refer to the Ninja installation guide: https://ninja-build.org/"
fi

build_dir="${project_dir}/build"
build_type=RelWithDebInfo

program_args=()
while [[ $# -gt 0 ]]; do
  if [[ ! $record_args ]]; then
    case $1 in
      "--norun") norun=1; shift ;;
      "--debug") build_type=Debug; shift ;;
      "--release") build_type=Release; shift ;;
      "--rebuild") rebuild=1; shift ;;
      "--force" | "-f") force=1; shift ;;
      "--args")
        record_args=1
        shift
        ;;
      *)
        echo "Unknown option: $1"
        shift
        ;;
      esac
  else
    # Everything after -- goes into program_args
    program_args+=("$1")
    shift
  fi
done

if [[ -d "$build_dir" && ! $force ]]; then
  echo "Build directory already exists: $build_dir"
  echo "Skipping CMake configuration..."
else
  echo "================================================================================"
  echo "Configuring"
  echo "================================================================================"

  echo "Build directory: $build_dir"
  echo "Build type: $build_type"

  if cmake -B "$build_dir" -S "$project_dir"  -G "Ninja" \
    -DCMAKE_BUILD_TYPE=$build_type \
    ; then
    echo "CMake configuration successful."
  else
    echo "CMake configuration failed."
    exit 1
  fi
fi


echo "================================================================================"
echo "Building..."
echo "================================================================================"

if [[ $rebuild ]]; then
  cmake --build "$build_dir" -- clean;
fi

if cmake --build "$build_dir"; then
  echo "Build successful."
else
  echo "Build failed."
  exit 1
fi
