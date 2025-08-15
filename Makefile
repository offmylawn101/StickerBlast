.PHONY: all clean build-deps build run xcode test install format lint

# Default target
all: build-deps build

# Build external dependencies
build-deps: build-tdlib build-libwebp

build-tdlib:
	@echo "Building TDLib..."
	@chmod +x scripts/build_tdlib_macos.sh
	@scripts/build_tdlib_macos.sh

build-libwebp:
	@echo "Building libwebp..."
	@chmod +x scripts/build_libwebp_macos.sh
	@scripts/build_libwebp_macos.sh

# Build the Swift package
build: build-deps
	@echo "Building StickerBlast..."
	@swift build -c release

# Run the app
run: build
	@echo "Running StickerBlast..."
	@.build/release/StickerBlast

# Generate Xcode project
xcode: build-deps
	@echo "Generating Xcode project..."
	@swift package generate-xcodeproj

# Run tests
test: build-deps
	@echo "Running tests..."
	@swift test

# Install app to Applications folder
install: build
	@echo "Installing StickerBlast to Applications..."
	@cp -f .build/release/StickerBlast /Applications/

# Format code
format:
	@echo "Formatting Swift code..."
	@find Sources -name "*.swift" -exec swift-format --in-place {} \;

# Lint code
lint:
	@echo "Linting Swift code..."
	@swiftlint lint Sources || echo "swiftlint not installed, skipping"

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@swift package clean
	@rm -rf .build
	@rm -rf *.xcodeproj

# Clean everything including dependencies
clean-all: clean
	@echo "Cleaning dependencies..."
	@rm -rf Vendor

# V2 dependencies (stubbed for future)
build-rlottie:
	@echo "Building rlottie (V2)..."
	@chmod +x scripts/build_rlottie_macos.sh || echo "Script not ready yet"

build-ffmpeg:
	@echo "Building ffmpeg (V2)..."
	@chmod +x scripts/build_ffmpeg_macos.sh || echo "Script not ready yet"

# Help
help:
	@echo "Available targets:"
	@echo "  all         - Build dependencies and app"
	@echo "  build-deps  - Build TDLib and libwebp"
	@echo "  build       - Build the Swift app"
	@echo "  run         - Run the app"
	@echo "  xcode       - Generate Xcode project"
	@echo "  test        - Run tests"
	@echo "  install     - Install to Applications"
	@echo "  format      - Format Swift code"
	@echo "  lint        - Lint Swift code"
	@echo "  clean       - Clean build artifacts"
	@echo "  clean-all   - Clean everything including deps"
	@echo "  help        - Show this help"