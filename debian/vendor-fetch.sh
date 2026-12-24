#!/usr/bin/env bash
# Download and unpack pinned cmake deps into debian/vendor/ for an offline
# dpkg-buildpackage. Network is allowed here only — not inside debian/rules.
#
# Includes nested deps pulled by kaldi-native-fbank / kaldi-decoder /
# kaldi-hmm-gmm (kissfft, kaldifst, eigen).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENDOR_DIR="${SCRIPT_DIR}/vendor"
CACHE_DIR="${VENDOR_DIR}/.cache"
mkdir -p "$VENDOR_DIR" "$CACHE_DIR"

# name version url sha256 [extension=tar.gz]
fetch_one() {
  local name="$1"
  local version="$2"
  local url="$3"
  local sha256="$4"
  local ext="${5:-tar.gz}"
  local dest="${VENDOR_DIR}/${name}"
  local tarball="${CACHE_DIR}/${name}-${version}.${ext}"
  local stamp="${dest}/.sherpa-vendor-ok"
  local want="${version} ${sha256}"

  # Stamp records version + hash so a restored cache from an older pin is
  # discarded. A bare stamp file from earlier packaging is treated as stale.
  if [ -f "$stamp" ] && [ -f "${dest}/CMakeLists.txt" ] &&
     [ "$(cat "$stamp")" = "$want" ]; then
    echo "Using existing ${dest}" >&2
    return 0
  fi

  if [ ! -f "$tarball" ]; then
    echo "Downloading ${name} ${version}" >&2
    curl -fL --retry 3 --retry-delay 2 -o "${tarball}.partial" "$url"
    mv "${tarball}.partial" "$tarball"
  else
    echo "Using cached tarball ${tarball}" >&2
  fi

  echo "${sha256}  ${tarball}" | sha256sum -c -

  rm -rf "$dest"
  mkdir -p "$dest"
  case "$ext" in
    zip) unzip -q "$tarball" -d "${dest}.extract"
         # zip lays out <dirname>/... — move inner tree to dest
         local inner
         inner="$(find "${dest}.extract" -mindepth 1 -maxdepth 1 -type d | head -n1)"
         if [ -z "$inner" ]; then
           echo "zip had no top-level directory: ${tarball}" >&2
           exit 1
         fi
         # move contents including hidden
         shopt -s dotglob
         mv "$inner"/* "$dest"/
         shopt -u dotglob
         rm -rf "${dest}.extract"
         ;;
    *) tar -xzf "$tarball" -C "$dest" --strip-components=1 ;;
  esac
  printf '%s\n' "$want" > "$stamp"
  echo "Ready ${dest}" >&2
}

# Top-level sherpa FetchContent pins (cmake/*.cmake)
fetch_one \
  kaldi-native-fbank \
  1.24.0 \
  "https://github.com/csukuangfj/kaldi-native-fbank/archive/refs/tags/v1.24.0.tar.gz" \
  "ac3dd6f752a26833bbd64039ef2e96c3bbbc3499f34e97436523fac755aff6f9"

fetch_one \
  kaldi-native-io \
  1.23.2 \
  "https://github.com/csukuangfj/kaldi_native_io/archive/refs/tags/v1.23.2.tar.gz" \
  "8c0eadd3aa2d9cafe62e82c2e3075a57bc41cac7e83f9553671413f07b070426"

fetch_one \
  utf8proc \
  2.12.0 \
  "https://github.com/JuliaStrings/utf8proc/archive/refs/tags/v2.12.0.tar.gz" \
  "f564011d38b2888d583d510b08e69ffa15aa117155db1b9b49ef1dfe1fa25111"

fetch_one \
  kaldi-decoder \
  0.6.5 \
  "https://github.com/k2-fsa/kaldi-decoder/archive/refs/tags/v0.6.5.tar.gz" \
  "05ff4b0350eb6e18f670d0c78903b3c5dab436e4321dffd90ef14f26ea6d7c85"

fetch_one \
  kaldi-hmm-gmm \
  1.4.0 \
  "https://github.com/csukuangfj/kaldi-hmm-gmm/archive/refs/tags/v1.4.0.tar.gz" \
  "8bf0e2e13fe9f2a8d24ac6cc8ec74baba2e7d97dbe75da6b2733b0733b02d59b"

fetch_one \
  simple-sentencepiece \
  0.7 \
  "https://github.com/pkufool/simple-sentencepiece/archive/refs/tags/v0.7.tar.gz" \
  "1748a822060a35baa9f6609f84efc8eb54dc0e74b9ece3d82367b7119fdc75af"

# Nested: kaldi-native-fbank → kissfft
fetch_one \
  kissfft \
  febd4caeed32e33ad8b2e0bb5ea77542c40f18ec \
  "https://github.com/mborgerding/kissfft/archive/febd4caeed32e33ad8b2e0bb5ea77542c40f18ec.zip" \
  "497103e664168ebe39580b757adbe616f6cf85a16572af581ca7bc42d0ab13fd" \
  zip

# Nested: kaldi-decoder / kaldi-hmm-gmm → kaldifst
fetch_one \
  kaldifst \
  1.9.2 \
  "https://github.com/k2-fsa/kaldifst/archive/refs/tags/v1.9.2.tar.gz" \
  "8007cfde794f6c5e287d0e5e22753c1cf3503c9b02512fbcd6dc5d75e5b41fa2"

# Nested: kaldi-native-fbank / kaldi-decoder / kaldi-hmm-gmm → eigen
# (pin 5.0.1; distro eigen is older)
fetch_one \
  eigen \
  5.0.1 \
  "https://gitlab.com/libeigen/eigen/-/archive/5.0.1/eigen-5.0.1.tar.gz" \
  "e9c326dc8c05cd1e044c71f30f1b2e34a6161a3b6ecf445d56b53ff1669e3dec"

# Nested: kaldifst / sherpa → openfst (sherpa cmake pin)
fetch_one \
  openfst \
  1.8.5-2026-11-21 \
  "https://github.com/csukuangfj/openfst/archive/refs/tags/v1.8.5-2026-11-21.tar.gz" \
  "9ea090fd9b17cf4edfbc47ab49f0645d1b70eb48cd21047c1897509c379a9ef1"

echo "All vendor trees ready under ${VENDOR_DIR}" >&2
