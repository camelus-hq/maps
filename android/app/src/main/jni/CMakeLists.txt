# Builds the on-device speech engine for Android.
#
# Two things are built here:
#   * `parakeet` — the Fluid Speech Mini GGUF runtime (parakeet.cpp + ggml, MIT),
#     from the sources `:app:fetchSpeechEngine` downloads into `build/native-deps`
#     at pinned commits. Sources are fetched rather than vendored so the repo
#     carries no third-party C++ tree.
#   * `openmaps_speech` — `speech_jni.cpp`, the JNI bridge SpeechNative.kt calls.
#
# When the fetch did not run (a first build with no network, say) a stub is built
# instead: `System.loadLibrary` still succeeds, the JNI symbols are absent, and
# the app reports the engine as unavailable rather than failing to build.
cmake_minimum_required(VERSION 3.18)
project(openmaps_speech LANGUAGES C CXX)

if(NOT DEFINED PARAKEET_ROOT OR NOT EXISTS "${PARAKEET_ROOT}/CMakeLists.txt")
  message(WARNING
    "parakeet.cpp sources are absent (PARAKEET_ROOT='${PARAKEET_ROOT}'); building the "
    "speech-engine stub. Voice input stays unavailable in this build.")
  add_library(openmaps_speech SHARED stub.c)
  target_link_libraries(openmaps_speech PRIVATE log)
  return()
endif()

# parakeet.cpp's own options. GGML_NATIVE/GGML_LLAMAFILE are forced on by its
# CMakeLists unless defined, and both are wrong for a cross build.
set(PARAKEET_SHARED ON CACHE BOOL "" FORCE)
set(PARAKEET_BUILD_CLI OFF CACHE BOOL "" FORCE)
set(PARAKEET_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(PARAKEET_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(PARAKEET_WITH_CED OFF CACHE BOOL "" FORCE)
set(PARAKEET_WITH_VOICEDETECT OFF CACHE BOOL "" FORCE)
# Pinned off as well as unset: a cache left over from an earlier configure (or a
# caller) must not be able to turn it on — STATIC does not link for Android.
set(GGML_STATIC OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "" FORCE)
set(GGML_LLAMAFILE OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
set(GGML_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(GGML_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(GGML_CCACHE OFF CACHE BOOL "" FORCE)

# parakeet.cpp's own CMakeLists resolves two things against CMAKE_SOURCE_DIR —
# the ggml patch script and its `third_party` include directory. As a subproject
# here, CMAKE_SOURCE_DIR is *this* directory, so the script is run explicitly
# below (idempotent) and `third_party` is put on the include path from here:
# directory-scoped include directories reach every target in the subdirectory, so
# `dr_wav.h` resolves wherever parakeet.cpp built its own (wrong) path from.
include_directories("${PARAKEET_ROOT}/third_party")

# parakeet.cpp applies its in-tree ggml patches (broadcast-fold and friends) from
# its own top-level configure. Run the (idempotent) script explicitly, before ggml
# is configured.
find_program(BASH_EXECUTABLE bash)
if(BASH_EXECUTABLE AND EXISTS "${PARAKEET_ROOT}/scripts/apply_ggml_patches.sh")
  execute_process(
    COMMAND "${BASH_EXECUTABLE}" "${PARAKEET_ROOT}/scripts/apply_ggml_patches.sh"
    WORKING_DIRECTORY "${PARAKEET_ROOT}"
    RESULT_VARIABLE patch_result
    OUTPUT_VARIABLE patch_output
    ERROR_VARIABLE patch_errors
  )
  if(patch_output)
    message(STATUS "${patch_output}")
  endif()
  if(patch_result)
    message(WARNING
      "apply_ggml_patches.sh returned ${patch_result}: ${patch_errors}")
  endif()
endif()

add_subdirectory("${PARAKEET_ROOT}" "${CMAKE_BINARY_DIR}/parakeet")
add_library(openmaps_speech SHARED speech_jni.cpp)
target_include_directories(openmaps_speech PRIVATE "${PARAKEET_ROOT}/include")
# `parakeet` is defined by the subdirectory above; CMake resolves the name at
# generate time. With GGML_STATIC the ggml backends are linked into it, so this
# is the only runtime dependency the APK needs.
target_link_libraries(openmaps_speech PRIVATE parakeet log)
