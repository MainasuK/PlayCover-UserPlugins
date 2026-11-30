#!/bin/sh
set -eu
cd "$(dirname "$0")"

SDK="$(xcrun --sdk macosx --show-sdk-path)"
mkdir -p build
xcrun clang -dynamiclib -fobjc-arc -target arm64-apple-ios14.0-macabi \
    -isysroot "$SDK" -framework Foundation -Wall -Wextra -Werror \
    -o build/CloudStarRail.dylib CloudStarRail.m
codesign --force --sign - build/CloudStarRail.dylib
printf '%s\n' "Built: $(pwd)/build/CloudStarRail.dylib"
