#!/bin/sh
# Animeta가 쓰는 기능만 담은 윈도우용 ffmpeg.exe를 짓는다.
# 쓰는 법: ./build.sh <소스 묶음 폴더> <작업 폴더>
# 소스 묶음(우분투 24.04 저장소의 원본 그대로):
#   ffmpeg_6.1.1.orig.tar.xz  x264_0.164.3108+git31e19f9.orig.tar.gz  nv-codec-headers_12.1.14.0.orig.tar.xz
# 필요한 것: x86_64-w64-mingw32-gcc, nasm, make, pkg-config
set -e
src=$(cd "$1" && pwd); mkdir -p "$2"; w=$(cd "$2" && pwd); x=x86_64-w64-mingw32
rm -rf "$w/a" "$w/b" "$w/c" "$w/out"; mkdir -p "$w/a" "$w/b" "$w/c" "$w/out"
tar xf "$src"/nv-codec-headers_*.orig.tar.xz -C "$w/a" --strip-components=1
tar xf "$src"/x264_*.orig.tar.gz -C "$w/b" --strip-components=1
tar xf "$src"/ffmpeg_*.orig.tar.xz -C "$w/c" --strip-components=1
make -s -C "$w/a" PREFIX="$w/out" install
cd "$w/b"
./configure --host=$x --cross-prefix=$x- --prefix="$w/out" --enable-static --disable-cli --disable-opencl --disable-avs --disable-swscale --disable-lavf --disable-ffms --disable-gpac --disable-lsmash --bit-depth=8 --chroma-format=420 --enable-strip
make -s -j"$(nproc)"; make -s install
cd "$w/c"
PKG_CONFIG_LIBDIR="$w/out/lib/pkgconfig" ./configure --arch=x86_64 --target-os=mingw32 --cross-prefix=$x- --pkg-config=pkg-config --pkg-config-flags=--static \
  --disable-everything --disable-autodetect --disable-doc --disable-debug --disable-network --disable-ffplay --disable-ffprobe --enable-small \
  --enable-gpl --enable-libx264 --enable-ffnvcodec --enable-nvenc --enable-w32threads \
  --enable-encoder=libx264,h264_nvenc,aac --enable-decoder=rawvideo,pcm_s16le,pcm_f32le,wrapped_avframe --enable-parser=h264 \
  --enable-demuxer=rawvideo,wav --enable-muxer=mp4,null --enable-protocol=file,pipe,fd --enable-indev=lavfi \
  --enable-filter=color,scale,format,null,aresample,aformat,anull --enable-bsf=h264_metadata,extract_extradata,aac_adtstoasc \
  --extra-ldflags="-static -Wl,--no-insert-timestamp" --extra-version=animeta
make -s -j"$(nproc)" ffmpeg.exe
$x-strip ffmpeg.exe; cp ffmpeg.exe COPYING.GPLv2 "$w/out"
ls -la "$w/out/ffmpeg.exe"; sha256sum "$w/out/ffmpeg.exe"
