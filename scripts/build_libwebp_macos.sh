#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
VENDOR_DIR="$PROJECT_ROOT/Vendor"
LIBWEBP_DIR="$VENDOR_DIR/libwebp"
BUILD_DIR="/tmp/libwebp_build"

LIBWEBP_VERSION="1.3.2"
LIBWEBP_URL="https://github.com/webmproject/libwebp/archive/v${LIBWEBP_VERSION}.tar.gz"

echo "Building libwebp $LIBWEBP_VERSION for macOS..."

# Clean up
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$LIBWEBP_DIR"/{include,lib}

cd "$BUILD_DIR"

# Download and extract libwebp source
echo "Downloading libwebp source..."
curl -L "$LIBWEBP_URL" -o "libwebp-${LIBWEBP_VERSION}.tar.gz"
tar -xzf "libwebp-${LIBWEBP_VERSION}.tar.gz"
cd "libwebp-${LIBWEBP_VERSION}"

# Build for arm64
echo "Building for arm64..."
mkdir build_arm64
cd build_arm64

cmake .. \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 \
    -DCMAKE_INSTALL_PREFIX="$BUILD_DIR/install_arm64" \
    -DWEBP_BUILD_ANIM_UTILS=OFF \
    -DWEBP_BUILD_CWEBP=OFF \
    -DWEBP_BUILD_DWEBP=OFF \
    -DWEBP_BUILD_GIF2WEBP=OFF \
    -DWEBP_BUILD_IMG2WEBP=OFF \
    -DWEBP_BUILD_VWEBP=OFF \
    -DWEBP_BUILD_WEBPINFO=OFF \
    -DWEBP_BUILD_WEBPMUX=ON \
    -DWEBP_BUILD_EXTRAS=OFF \
    -DBUILD_SHARED_LIBS=OFF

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
    -DWEBP_BUILD_ANIM_UTILS=OFF \
    -DWEBP_BUILD_CWEBP=OFF \
    -DWEBP_BUILD_DWEBP=OFF \
    -DWEBP_BUILD_GIF2WEBP=OFF \
    -DWEBP_BUILD_IMG2WEBP=OFF \
    -DWEBP_BUILD_VWEBP=OFF \
    -DWEBP_BUILD_WEBPINFO=OFF \
    -DWEBP_BUILD_WEBPMUX=ON \
    -DWEBP_BUILD_EXTRAS=OFF \
    -DBUILD_SHARED_LIBS=OFF

make -j$(sysctl -n hw.ncpu)
make install

cd ..

# Copy headers (same for both architectures)
echo "Copying headers..."
cp -r "$BUILD_DIR/install_arm64/include/" "$LIBWEBP_DIR/include/"

# Create universal static libraries
echo "Creating universal static libraries..."
ARM64_LIB_DIR="$BUILD_DIR/install_arm64/lib"
X86_64_LIB_DIR="$BUILD_DIR/install_x86_64/lib"
OUTPUT_LIB_DIR="$LIBWEBP_DIR/lib"

for lib in libwebp.a libwebpdemux.a libwebpmux.a libsharpyuv.a; do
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

echo "libwebp build completed successfully!"
echo "Headers: $LIBWEBP_DIR/include"
echo "Libraries: $LIBWEBP_DIR/lib"

# Verify the build
echo ""
echo "Library info:"
for lib in "$OUTPUT_LIB_DIR"/*.a; do
    if [[ -f "$lib" ]]; then
        echo "$(basename "$lib"): $(lipo -info "$lib")"
    fi
done