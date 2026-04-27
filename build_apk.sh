#!/bin/bash
# ============================================================
#  BusTrackr – APK Build Script
#  Usage: chmod +x build_apk.sh && ./build_apk.sh [debug|release|both]
# ============================================================

set -e

APP_NAME="BusTrackr"
BUILD_DIR="build/outputs"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
MODE=${1:-"debug"}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}  🚌 $APP_NAME APK Builder${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Check Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter not found. Install from: https://flutter.dev${NC}"
    exit 1
fi

FLUTTER_VERSION=$(flutter --version | head -1)
echo -e "${GREEN}✅ $FLUTTER_VERSION${NC}"

# Check google-services.json exists
if [ ! -f "android/app/google-services.json" ]; then
    echo -e "${YELLOW}⚠️  Warning: android/app/google-services.json not found${NC}"
    echo -e "${YELLOW}   Firebase features will not work. See FIREBASE_SETUP.md${NC}"
    echo ""
fi

# Clean previous build
echo -e "\n${BLUE}🧹 Cleaning previous builds...${NC}"
flutter clean

# Get dependencies
echo -e "\n${BLUE}📦 Getting dependencies...${NC}"
flutter pub get

# Run tests
echo -e "\n${BLUE}🧪 Running tests...${NC}"
flutter test || echo -e "${YELLOW}⚠️  Some tests failed. Continuing build...${NC}"

mkdir -p "$BUILD_DIR"

build_debug() {
    echo -e "\n${BLUE}🔨 Building DEBUG APK...${NC}"
    flutter build apk --debug \
        --dart-define=FLAVOR=debug

    APK_SRC="build/app/outputs/flutter-apk/app-debug.apk"
    APK_DEST="$BUILD_DIR/${APP_NAME}_debug_${TIMESTAMP}.apk"

    if [ -f "$APK_SRC" ]; then
        cp "$APK_SRC" "$APK_DEST"
        SIZE=$(du -sh "$APK_DEST" | cut -f1)
        echo -e "${GREEN}✅ Debug APK built: $APK_DEST ($SIZE)${NC}"
    fi
}

build_release() {
    echo -e "\n${BLUE}🔨 Building RELEASE APK...${NC}"

    # Check for keystore
    if [ ! -f "android/keystore.jks" ]; then
        echo -e "${YELLOW}⚠️  No keystore found. Building unsigned release APK.${NC}"
        echo -e "${YELLOW}   For production, create a keystore:${NC}"
        echo -e "${YELLOW}   keytool -genkey -v -keystore android/keystore.jks \\${NC}"
        echo -e "${YELLOW}     -alias bustrack -keyalg RSA -keysize 2048 -validity 10000${NC}"
        echo ""
    fi

    flutter build apk --release \
        --obfuscate \
        --split-debug-info=build/debug-info \
        --dart-define=FLAVOR=production

    APK_SRC="build/app/outputs/flutter-apk/app-release.apk"
    APK_DEST="$BUILD_DIR/${APP_NAME}_release_${TIMESTAMP}.apk"

    if [ -f "$APK_SRC" ]; then
        cp "$APK_SRC" "$APK_DEST"
        SIZE=$(du -sh "$APK_DEST" | cut -f1)
        echo -e "${GREEN}✅ Release APK built: $APK_DEST ($SIZE)${NC}"
    fi
}

build_split_apks() {
    echo -e "\n${BLUE}🔨 Building Split APKs (per ABI)...${NC}"
    flutter build apk --release \
        --split-per-abi \
        --obfuscate \
        --split-debug-info=build/debug-info

    for APK in build/app/outputs/flutter-apk/app-*-release.apk; do
        ABI=$(basename "$APK" | sed 's/app-//;s/-release.apk//')
        DEST="$BUILD_DIR/${APP_NAME}_${ABI}_release_${TIMESTAMP}.apk"
        cp "$APK" "$DEST"
        SIZE=$(du -sh "$DEST" | cut -f1)
        echo -e "${GREEN}✅ $ABI: $DEST ($SIZE)${NC}"
    done
}

# Execute based on mode
case $MODE in
    debug)
        build_debug
        ;;
    release)
        build_release
        ;;
    split)
        build_split_apks
        ;;
    both)
        build_debug
        build_release
        ;;
    *)
        echo -e "${RED}Unknown mode: $MODE${NC}"
        echo "Usage: ./build_apk.sh [debug|release|split|both]"
        exit 1
        ;;
esac

# Summary
echo ""
echo -e "${BLUE}================================================${NC}"
echo -e "${GREEN}  ✅ Build Complete!${NC}"
echo -e "${BLUE}================================================${NC}"
echo -e "Output directory: ${BUILD_DIR}/"
ls -lh "$BUILD_DIR"/*.apk 2>/dev/null || true
echo ""
echo -e "${BLUE}📱 Install on device:${NC}"
echo -e "  adb install $BUILD_DIR/${APP_NAME}_${MODE}_${TIMESTAMP}.apk"
echo ""
