#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_NDK_HOME:?Set Android NDK path}"
: "${SWE_SOURCE_DIR:?Set Swiss Ephemeris source path}"
SWE_SOURCE_DIR=$(cd "$SWE_SOURCE_DIR" && pwd)
command -v flutter >/dev/null
if [[ ! -d android ]]; then flutter create --platforms=android --project-name astro_nova_pro .; fi
for abi in arm64-v8a armeabi-v7a x86_64; do
 cmake -S native -B "build/swe/$abi" -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" -DANDROID_ABI="$abi" -DANDROID_PLATFORM=android-21 -DSWE_SOURCE_DIR="$SWE_SOURCE_DIR" -DCMAKE_BUILD_TYPE=Release
 cmake --build "build/swe/$abi" --config Release
 mkdir -p "android/app/src/main/jniLibs/$abi"
 cp "build/swe/$abi/libswe.so" "android/app/src/main/jniLibs/$abi/"
done
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
