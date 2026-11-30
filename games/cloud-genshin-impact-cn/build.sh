#!/bin/sh
set -eu
cd "$(dirname "$0")"

SDK="$(xcrun --sdk macosx --show-sdk-path)"
mkdir -p build
xcrun clang -dynamiclib -fobjc-arc -target arm64-apple-ios14.0-macabi \
    -isysroot "$SDK" -framework Foundation -Wall -Wextra -Werror \
    -o build/CloudGenshinImpactCN.dylib CloudGenshinImpactCN.m
codesign --force --sign - build/CloudGenshinImpactCN.dylib
printf '%s\n' "Built: $(pwd)/build/CloudGenshinImpactCN.dylib"
