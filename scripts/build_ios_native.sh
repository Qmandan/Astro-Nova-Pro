#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${SWE_SOURCE_DIR:?Set Swiss Ephemeris source path}"
SWE_SOURCE_DIR=$(cd "$SWE_SOURCE_DIR" && pwd)
command -v xcrun >/dev/null
mkdir -p build/swe/ios
files=(swecl swedate swehel swehouse swejpl swemmoon swemplan sweph swephlib)
for file in "${files[@]}"; do
 xcrun --sdk iphoneos clang -arch arm64 -miphoneos-version-min=13.0 -O2 -I "$SWE_SOURCE_DIR" -c "$SWE_SOURCE_DIR/$file.c" -o "build/swe/ios/$file.o"
done
xcrun --sdk iphoneos clang -arch arm64 -miphoneos-version-min=13.0 -O2 -c vendor/sweph/native/astro_gate.c -o build/swe/ios/astro_gate.o
xcrun libtool -static -o build/swe/ios/libswe.a build/swe/ios/*.o
