#!/bin/bash
# Builds a small Java for Android and packs it as build/java-android-<cpu>.zip.
#
# Usage: android/build.sh x86_64|aarch64
#
# Needs ANDROID_NDK_HOME (NDK 28 or newer), JAVA_HOME (a JDK of the same version as this
# source), and the packages autoconf, libcups2-dev and libfontconfig-dev.
set -euo pipefail
cd "$(dirname "$0")/.."

# --- Settings ---

cpu=$1
android=26 # The oldest Android version that Java runs on, as in Kage.
version=25.0.5.1+2-kage

# What Kagedesk and its extensions use.
modules=(
  java.base java.compiler java.datatransfer java.desktop java.instrument java.logging
  java.management java.naming java.net.http java.prefs java.rmi java.scripting
  java.security.jgss java.security.sasl java.sql java.transaction.xa java.xml
  jdk.charsets jdk.crypto.ec jdk.httpserver jdk.localedata jdk.management jdk.net
  jdk.unsupported jdk.xml.dom jdk.zipfs
)

tools=$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64
target=$cpu-linux-android
build=$PWD/build/android-$cpu
mkdir -p "$build"

# --- Headers ---

# Java includes these two but doesn't link them. They are copied, because the rest of
# /usr/include is not meant for Android.
headers=$PWD/build/android-headers
mkdir -p "$headers"
cp -r "${SYSTEM_HEADERS:-/usr/include}"/{cups,fontconfig} "$headers"

# --- Build ---

# Java's list of symbols to hide names a few that Android doesn't have, which its linker only
# accepts with --undefined-version. With -z defs, a missing function fails the build instead
# of the app.
(
  cd "$build"
  bash ../../configure \
    --build=x86_64-unknown-linux-gnu \
    --openjdk-target="$target" \
    --with-boot-jdk="$JAVA_HOME" \
    --with-build-jdk="$JAVA_HOME" \
    --with-toolchain-type=clang \
    --with-toolchain-path="$tools/bin" \
    --with-sysroot="$tools/sysroot" \
    CC="$tools/bin/$target$android-clang" \
    CXX="$tools/bin/$target$android-clang++" \
    AR="$tools/bin/llvm-ar" \
    NM="$tools/bin/llvm-nm" \
    STRIP="$tools/bin/llvm-strip" \
    OBJCOPY="$tools/bin/llvm-objcopy" \
    OBJDUMP="$tools/bin/llvm-objdump" \
    BUILD_CC="$tools/bin/clang" \
    BUILD_CXX="$tools/bin/clang++" \
    --with-extra-ldflags="-Wl,--undefined-version -Wl,-z,defs" \
    --with-cups-include="$headers" \
    --with-fontconfig-include="$headers" \
    --with-freetype=bundled \
    --enable-headless-only \
    --with-jvm-features=-epsilongc,-jfr,-jvmci,-shenandoahgc,-vm-structs,-zgc \
    --with-version-string="$version" \
    --with-vendor-name="Kage Industries" \
    --with-native-debug-symbols=none \
    --disable-warnings-as-errors
  make hotspot "${modules[@]/%/-jmod}"
)

# --- Pack ---

rm -rf "${build:?}/java"
"$JAVA_HOME/bin/jlink" \
  --module-path "$build/images/jmods" \
  --add-modules "$(
    IFS=,
    echo "${modules[*]}"
  )" \
  --strip-java-debug-attributes --no-header-files --no-man-pages \
  --output "$build/java"

zip=$PWD/build/java-android-$cpu.zip
rm -f "$zip"
(cd "$build/java" && zip -qr "$zip" .)
