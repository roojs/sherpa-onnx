# Offline packaging: use debian/vendor trees instead of FetchContent.
# Selected when debian/rules prepends debian/cmake to CMAKE_MODULE_PATH.

include_guard(GLOBAL)

if(NOT SHERPA_DEBIAN_VENDOR_DIR)
  set(SHERPA_DEBIAN_VENDOR_DIR "${CMAKE_SOURCE_DIR}/debian/vendor")
endif()

set(_src "${SHERPA_DEBIAN_VENDOR_DIR}/kaldi-hmm-gmm")
if(NOT EXISTS "${_src}/CMakeLists.txt")
  message(FATAL_ERROR
    "Missing ${_src} — run debian/vendor-fetch.sh before configuring")
endif()

set(KHG_ENABLE_TESTS OFF CACHE BOOL "" FORCE)
set(KHG_BUILD_PYTHON OFF CACHE BOOL "" FORCE)
set(KHG_INSTALL_CORE_LIB OFF CACHE BOOL "" FORCE)

set(kaldi_hmm_gmm_SOURCE_DIR "${_src}")
set(kaldi_hmm_gmm_BINARY_DIR "${CMAKE_BINARY_DIR}/debian-vendor/kaldi-hmm-gmm-build")

message(STATUS "debian vendor kaldi-hmm-gmm: ${kaldi_hmm_gmm_SOURCE_DIR}")

include_directories(${kaldi_hmm_gmm_SOURCE_DIR})

set(_build_shared_libs_bak ${BUILD_SHARED_LIBS})
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS OFF)

add_subdirectory(${kaldi_hmm_gmm_SOURCE_DIR} ${kaldi_hmm_gmm_BINARY_DIR} EXCLUDE_FROM_ALL)

set_target_properties(
    kaldi-hmm-gmm-core
  PROPERTIES
    POSITION_INDEPENDENT_CODE ON
)

if(_build_shared_libs_bak)
  set(BUILD_SHARED_LIBS ON CACHE BOOL "" FORCE)
  set(BUILD_SHARED_LIBS ON)
endif()
