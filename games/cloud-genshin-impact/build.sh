#!/bin/sh
set -eu
cd "$(dirname "$0")"

SDK="$(xcrun --sdk macosx --show-sdk-path)"
mkdir -p build
xcrun clang -dynamiclib -fobjc-arc -target arm64-apple-ios14.0-macabi \
    -isysroot "$SDK" -framework Foundation -framework Metal -framework QuartzCore -Wall -Wextra -Werror \
    -o build/CloudGenshinImpact.dylib CloudGenshinImpact.m ColorConversion.m
codesign --force --sign - build/CloudGenshinImpact.dylib
printf '%s\n' "Built: $(pwd)/build/CloudGenshinImpact.dylib"
