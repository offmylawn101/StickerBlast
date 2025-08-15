#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
VENDOR_DIR="$PROJECT_ROOT/Vendor"
TDLIB_DIR="$VENDOR_DIR/tdlib"
BUILD_DIR="/tmp/tdlib_build"

TDLIB_VERSION="1.8.29"
TDLIB_URL="https://github.com/tdlib/td/archive/v${TDLIB_VERSION}.tar.gz"

echo "Building TDLib $TDLIB_VERSION for macOS..."

# Clean up
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$TDLIB_DIR"/{include,lib}

cd "$BUILD_DIR"

# Download and extract TDLib source
echo "Downloading TDLib source..."
curl -L "$TDLIB_URL" -o "tdlib-${TDLIB_VERSION}.tar.gz"
tar -xzf "tdlib-${TDLIB_VERSION}.tar.gz"
cd "td-${TDLIB_VERSION}"

# Build for arm64
echo "Building for arm64..."
mkdir build_arm64
cd build_arm64

cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
    -DCMAKE_INSTALL_PREFIX="$BUILD_DIR/install_arm64" \
    -DTD_ENABLE_LTO=ON \
    -DTD_ENABLE_JNI=OFF \
    -DTD_ENABLE_DOTNET=OFF

make -j$(sysctl -n hw.ncpu)
make install

cd ..

# Build for x86_64
echo "Building for x86_64..."
mkdir build_x86_64
cd build_x86_64

cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES=x86_64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
    -DCMAKE_INSTALL_PREFIX="$BUILD_DIR/install_x86_64" \
    -DTD_ENABLE_LTO=ON \
    -DTD_ENABLE_JNI=OFF \
    -DTD_ENABLE_DOTNET=OFF

make -j$(sysctl -n hw.ncpu)
make install

cd ..

# Copy headers (same for both architectures)
echo "Copying headers..."
cp -r "$BUILD_DIR/install_arm64/include/" "$TDLIB_DIR/include/"

# Create universal static libraries
echo "Creating universal static libraries..."
ARM64_LIB_DIR="$BUILD_DIR/install_arm64/lib"
X86_64_LIB_DIR="$BUILD_DIR/install_x86_64/lib"
OUTPUT_LIB_DIR="$TDLIB_DIR/lib"

for lib in libtdclient.a libtdjson_static.a libtdcore.a libtdutils.a libtdapi.a libtdactor.a libtddb.a libtdsqlite.a; do
    if [[ -f "$ARM64_LIB_DIR/$lib" && -f "$X86_64_LIB_DIR/$lib" ]]; then
        echo "Creating universal $lib..."
        lipo -create \
            "$ARM64_LIB_DIR/$lib" \
            "$X86_64_LIB_DIR/$lib" \
            -output "$OUTPUT_LIB_DIR/$lib"
    else
        echo "Warning: $lib not found in one or both architectures"
    fi
done

# Clean up
rm -rf "$BUILD_DIR"

echo "TDLib build completed successfully!"
echo "Headers: $TDLIB_DIR/include"
echo "Libraries: $TDLIB_DIR/lib"

# Verify the build
echo ""
echo "Library info:"
for lib in "$OUTPUT_LIB_DIR"/*.a; do
    if [[ -f "$lib" ]]; then
        echo "$(basename "$lib"): $(lipo -info "$lib")"
    fi
done