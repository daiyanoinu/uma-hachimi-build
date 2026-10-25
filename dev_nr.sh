#!/usr/bin/env bash
set -e

mkdir out
mkdir signed

PROJECT_ROOT=$(pwd)

APK_OUT="$PROJECT_ROOT/out"
SIGNED_OUT="$PROJECT_ROOT/signed"

APK_EXTRACT_DIR=/tmp/hachimi-apk-extract
TMP_BASE_APK="$APK_OUT/hachimi-base.apk"
TMP_CONFIG_APK="$APK_OUT/hachimi-config.apk"
APK_ARM64_LIB_DIR="$APK_EXTRACT_DIR/lib/arm64-v8a"
APK_ARM_LIB_DIR="$APK_EXTRACT_DIR/lib/armeabi-v7a"
APK_X86_LIB_DIR="$APK_EXTRACT_DIR/lib/x86"
APK_X86_64_LIB_DIR="$APK_EXTRACT_DIR/lib/x86_64"

APK_LIB_DIR="$APK_ARM64_LIB_DIR"

if [ -z "$PACKAGE_NAME" ]; then
    PACKAGE_NAME="jp.co.cygames.umamusume"
fi
if [ -z "$ACTIVITY_NAME" ]; then
    ACTIVITY_NAME="jp.co.cygames.umamusume_activity.UmamusumeActivity"
fi

clean() {
    echo "-- Cleaning up"
    rm -rf "$APK_EXTRACT_DIR"
    rm -f "$TMP_BASE_APK" "$TMP_CONFIG_APK"
}

if [ "$1" = "clean" ]; then
    clean
    exit
fi

if [ "$RELEASE" = "1" ]; then
    BUILD_TYPE="release"
else
    BUILD_TYPE="debug"
fi


if [ ! -f "$1" ]; then
    echo "Base APK doesn't exist, byebye!"
    exit 1
fi

echo "-- Extracting config APK"
rm -rf "$APK_EXTRACT_DIR"
unzip "$2" -d "$APK_EXTRACT_DIR"

# if [ -d "$APK_ARM64_LIB_DIR" ]; then
#     BUILD_DIR=./build/aarch64-linux-android
#     APK_LIB_DIR="$APK_ARM64_LIB_DIR"
# elif [ -d "$APK_ARM_LIB_DIR" ]; then
#     BUILD_DIR=./build/armv7-linux-androideabi
#     APK_LIB_DIR="$APK_ARM_LIB_DIR"
# elif [ -d "$APK_X86_LIB_DIR" ]; then
#     BUILD_DIR=./build/i686-linux-android
#     APK_LIB_DIR="$APK_X86_LIB_DIR"
# elif [ -d "$APK_X86_64_LIB_DIR" ]; then
#     BUILD_DIR=./build/x86_64-linux-android
#     APK_LIB_DIR="$APK_X86_64_LIB_DIR"
# else
#     echo "-- Failed to detect config architecture!"
#     exit 1
# fi



echo "-- Detected lib dir: $APK_LIB_DIR"

if [ ! -f "$APK_LIB_DIR/libmain_orig.so" ]; then
    echo "-- Copying libmain_orig.so"
    cp "$APK_LIB_DIR/libmain.so" "$APK_LIB_DIR/libmain_orig.so"
fi

if [ -d "plugins" ]; then
    find ./plugins -maxdepth 1 -name "*.so" -exec cp {} "$APK_LIB_DIR" \;
fi

# echo "-- Copying Hachimi"
# cp "$BUILD_DIR/$BUILD_TYPE/libhachimi.so" "$APK_LIB_DIR/libmain.so"

echo "-- Copying Hachimi"
cp "$HACHIMI_SO" "$APK_LIB_DIR/libmain.so"

echo "-- Repacking config APK"
pushd "$APK_EXTRACT_DIR"
zip -r6 "$TMP_CONFIG_APK" .
popd

echo "-- Signing APKs (you'll be asked for a password twice)"
echo "(Password is securep@ssw0rd816-n if you're using UmaPatcher's keystore)"
# cp "$1" "$TMP_BASE_APK"
./set_resizeableActivity.sh "$1" "$TMP_BASE_APK"
./signer.sh "$APK_OUT" "$SIGNED_OUT"
