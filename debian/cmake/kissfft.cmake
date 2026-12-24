# Offline: debian/vendor/kissfft instead of FetchContent.

include_guard(GLOBAL)

if(NOT SHERPA_DEBIAN_VENDOR_DIR)
  set(SHERPA_DEBIAN_VENDOR_DIR "${CMAKE_SOURCE_DIR}/debian/vendor")
endif()

set(_src "${SHERPA_DEBIAN_VENDOR_DIR}/kissfft")
if(NOT EXISTS "${_src}/CMakeLists.txt")
  message(FATAL_ERROR
    "Missing ${_src} — run debian/vendor-fetch.sh before configuring")
endif()

set(KISSFFT_PKGCONFIG OFF CACHE BOOL "" FORCE)
set(KISSFFT_STATIC ON CACHE BOOL "" FORCE)
set(KISSFFT_TEST OFF CACHE BOOL "" FORCE)
set(KISSFFT_TOOLS OFF CACHE BOOL "" FORCE)

set(kissfft_SOURCE_DIR "${_src}")
set(kissfft_BINARY_DIR "${CMAKE_BINARY_DIR}/debian-vendor/kissfft-build")

message(STATUS "debian vendor kissfft: ${kissfft_SOURCE_DIR}")

# When included from kaldi-native-fbank, do not flip BUILD_SHARED_LIBS back ON
# before fbank's own add_library runs.
set(_kissfft_shared_bak ${BUILD_SHARED_LIBS})
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS OFF)

add_subdirectory(${kissfft_SOURCE_DIR} ${kissfft_BINARY_DIR} EXCLUDE_FROM_ALL)

# kissfft exports very generic C symbol names (kiss_fft, kiss_fftr_alloc, ...).
# Rename every public C symbol with a knf_ prefix, matching cmake/kissfft.cmake.
# PUBLIC is required so kaldi-native-fbank-core sees the renamed declarations.
target_compile_definitions(kissfft PUBLIC
  kiss_fft=knf_kiss_fft
  kiss_fft_alloc=knf_kiss_fft_alloc
  kiss_fft_cleanup=knf_kiss_fft_cleanup
  kiss_fft_next_fast_size=knf_kiss_fft_next_fast_size
  kiss_fft_stride=knf_kiss_fft_stride
  kiss_fftnd=knf_kiss_fftnd
  kiss_fftnd_alloc=knf_kiss_fftnd_alloc
  kiss_fftndr=knf_kiss_fftndr
  kiss_fftndr_alloc=knf_kiss_fftndr_alloc
  kiss_fftndri=knf_kiss_fftndri
  kiss_fftr=knf_kiss_fftr
  kiss_fftr_alloc=knf_kiss_fftr_alloc
  kiss_fftri=knf_kiss_fftri
  kfc_fft=knf_kfc_fft
  kfc_ifft=knf_kfc_ifft
  kfc_cleanup=knf_kfc_cleanup
)

set_target_properties(kissfft
  PROPERTIES
    POSITION_INDEPENDENT_CODE ON
)

if(_kissfft_shared_bak)
  set(BUILD_SHARED_LIBS ON CACHE BOOL "" FORCE)
  set(BUILD_SHARED_LIBS ON)
endif()

set(kissfft_SOURCE_DIR ${kissfft_SOURCE_DIR} PARENT_SCOPE)

include_directories(${kissfft_SOURCE_DIR})
