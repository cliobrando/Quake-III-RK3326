#!/bin/bash
# Builds Quake3e with its Vulkan renderer for the RK3326 (64-bit ARM) on a Linux PC with git and Docker. The result ends up in source/out/.
set -e
cd "$(dirname "$(readlink -f "$0")")"
get() { # folder, address, commit
  [ -d "work/$1" ] && return
  git init -q "work/$1"; git -C "work/$1" fetch -q --depth 1 "$2" "$3"; git -C "work/$1" checkout -q FETCH_HEAD
}
packages() {
  command -v aarch64-linux-gnu-gcc >/dev/null && [ -e /usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0 ] && return
  dpkg --add-architecture arm64; apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends make pkg-config gcc-aarch64-linux-gnu libc6-dev-arm64-cross "$@" >/dev/null
}
X=aarch64-linux-gnu-
export PKG_CONFIG_LIBDIR=/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig

if [ "$1" = --inside ]; then
  packages libsdl2-dev:arm64
  cd /s/work/quake3e
  make -j"$(nproc)" release PLATFORM=linux ARCH=aarch64 COMPILE_PLATFORM=linux COMPILE_ARCH=x86_64 CC=${X}gcc STRIP=${X}strip PKG_CONFIG=pkg-config \
    BUILD_SERVER=0 BUILD_CLIENT=1 USE_SDL=1 USE_CURL=0 USE_RENDERER_DLOPEN=1 USE_VULKAN=1 USE_OPENGL=0 USE_OPENGL2=0 USE_SYSTEM_JPEG=0 \
    CFLAGS="-mcpu=cortex-a35" V=0 2>&1 | tail -3
  mkdir -p /s/out; for f in quake3e.aarch64 quake3e_vulkan_aarch64.so; do cp build/release-linux-aarch64/$f /s/out/; done
  chown -R "$OWNER" /s/work /s/out; exit
fi
if [ ! -d work/quake3e ]; then
  get quake3e https://github.com/ec-/Quake3e 1d1d3b763199e418b42005f4797509e9ec026645
  git -C work/quake3e apply ../../close-from-outside.patch ../../gamepad.patch
fi

docker run --rm -e OWNER="$(id -u):$(id -g)" -v "$PWD:/s" debian:trixie bash /s/build.sh --inside
ls -la out
