#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PACKAGE_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
BUILD_DIR="${TMPDIR:-/tmp}/camerawesome-exif-tests"
TEST_BIN="$BUILD_DIR/exif_metadata_merge_tests"

mkdir -p "$BUILD_DIR"

xcrun clang \
  -fobjc-arc \
  -ObjC \
  -framework Foundation \
  -framework ImageIO \
  -framework CoreLocation \
  -I"$PACKAGE_DIR/Sources/camerawesome/include" \
  "$SCRIPT_DIR/ExifMetadataMergeTests.m" \
  "$PACKAGE_DIR/Sources/camerawesome/Controllers/Exif/NSData+Exif.m" \
  "$PACKAGE_DIR/Sources/camerawesome/Controllers/Exif/ExifContainer.m" \
  -o "$TEST_BIN"

"$TEST_BIN"
