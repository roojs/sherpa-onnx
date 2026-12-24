# Offline packaging: use debian/vendor trees instead of FetchContent.
# Selected when debian/rules prepends debian/cmake to CMAKE_MODULE_PATH.

include_guard(GLOBAL)

if(NOT SHERPA_DEBIAN_VENDOR_DIR)
  set(SHERPA_DEBIAN_VENDOR_DIR "${CMAKE_SOURCE_DIR}/debian/vendor")
endif()

set(_src "${SHERPA_DEBIAN_VENDOR_DIR}/utf8proc")
if(NOT EXISTS "${_src}/CMakeLists.txt")
  message(FATAL_ERROR
    "Missing ${_src} — run debian/vendor-fetch.sh before configuring")
endif()

set(UTF8PROC_INSTALL OFF CACHE BOOL "" FORCE)
set(UTF8PROC_ENABLE_TESTING OFF CACHE BOOL "" FORCE)

set(utf8proc_SOURCE_DIR "${_src}")
set(utf8proc_BINARY_DIR "${CMAKE_BINARY_DIR}/debian-vendor/utf8proc-build")

message(STATUS "debian vendor utf8proc: ${utf8proc_SOURCE_DIR}")

set(_build_shared_libs_bak ${BUILD_SHARED_LIBS})
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS OFF)

add_subdirectory(${utf8proc_SOURCE_DIR} ${utf8proc_BINARY_DIR} EXCLUDE_FROM_ALL)

# utf8proc's C symbols (utf8proc_map, utf8proc_free, ...) are generic enough
# that the host application may link its own copy of utf8proc. Rename every
# public C symbol with a sherpa_onnx_ prefix, matching cmake/utf8proc.cmake.
target_compile_definitions(utf8proc PUBLIC
  utf8proc_category=sherpa_onnx_utf8proc_category
  utf8proc_category_string=sherpa_onnx_utf8proc_category_string
  utf8proc_charwidth=sherpa_onnx_utf8proc_charwidth
  utf8proc_charwidth_ambiguous=sherpa_onnx_utf8proc_charwidth_ambiguous
  utf8proc_codepoint_valid=sherpa_onnx_utf8proc_codepoint_valid
  utf8proc_decompose=sherpa_onnx_utf8proc_decompose
  utf8proc_decompose_char=sherpa_onnx_utf8proc_decompose_char
  utf8proc_decompose_custom=sherpa_onnx_utf8proc_decompose_custom
  utf8proc_encode_char=sherpa_onnx_utf8proc_encode_char
  utf8proc_errmsg=sherpa_onnx_utf8proc_errmsg
  utf8proc_free=sherpa_onnx_utf8proc_free
  utf8proc_get_property=sherpa_onnx_utf8proc_get_property
  utf8proc_grapheme_break=sherpa_onnx_utf8proc_grapheme_break
  utf8proc_grapheme_break_stateful=sherpa_onnx_utf8proc_grapheme_break_stateful
  utf8proc_islower=sherpa_onnx_utf8proc_islower
  utf8proc_isupper=sherpa_onnx_utf8proc_isupper
  utf8proc_iterate=sherpa_onnx_utf8proc_iterate
  utf8proc_map=sherpa_onnx_utf8proc_map
  utf8proc_map_custom=sherpa_onnx_utf8proc_map_custom
  utf8proc_NFC=sherpa_onnx_utf8proc_NFC
  utf8proc_NFD=sherpa_onnx_utf8proc_NFD
  utf8proc_NFKC=sherpa_onnx_utf8proc_NFKC
  utf8proc_NFKC_Casefold=sherpa_onnx_utf8proc_NFKC_Casefold
  utf8proc_NFKD=sherpa_onnx_utf8proc_NFKD
  utf8proc_normalize_utf32=sherpa_onnx_utf8proc_normalize_utf32
  utf8proc_reencode=sherpa_onnx_utf8proc_reencode
  utf8proc_tolower=sherpa_onnx_utf8proc_tolower
  utf8proc_totitle=sherpa_onnx_utf8proc_totitle
  utf8proc_toupper=sherpa_onnx_utf8proc_toupper
  utf8proc_unicode_version=sherpa_onnx_utf8proc_unicode_version
  utf8proc_version=sherpa_onnx_utf8proc_version
)

set_target_properties(utf8proc PROPERTIES OUTPUT_NAME utf8proc)

set_target_properties(utf8proc
  PROPERTIES
    POSITION_INDEPENDENT_CODE ON
)

if(_build_shared_libs_bak)
  set(BUILD_SHARED_LIBS ON CACHE BOOL "" FORCE)
  set(BUILD_SHARED_LIBS ON)
endif()
