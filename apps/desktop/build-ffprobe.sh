#!/usr/bin/env bash
set -euo pipefail

# CtrlV reads local MP4 metadata, including display matrices and fragmented clips.
version=8.1.3
sha256=7138d28c96d9d3e3af4ee3d8cad72741f8ffb40da90c1112235dea3ecd3178a3
resources="$(cd "$(dirname "$0")/resources" && pwd)"
archive=${1:-}
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
if [[ -z "$archive" ]]; then
    archive="$scratch/ffmpeg-$version.tar.xz"
    curl --fail --location --retry 3 --output "$archive" "https://ffmpeg.org/releases/ffmpeg-$version.tar.xz"
fi
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check
tar -xJf "$archive" -C "$scratch"
cd "$scratch/ffmpeg-$version"
export LC_ALL=C SOURCE_DATE_EPOCH=0
./configure \
    --arch=x86_64 --target-os=mingw32 --cross-prefix=x86_64-w64-mingw32- \
    --disable-autodetect --disable-everything --disable-network \
    --disable-ffmpeg --disable-ffplay --disable-doc --disable-debug --disable-x86asm \
    --disable-avdevice --disable-avfilter --disable-swscale --disable-swresample \
    --enable-demuxer=mov --enable-protocol=file,pipe \
    --enable-parser=h264,hevc,mpeg4video,h263,av1,vp9,mjpeg,mpegvideo,aac \
    --enable-decoder=h264,hevc,mpeg4,h263,av1,vp9,mjpeg,mpeg2video,prores,aac \
    --extra-ldflags='-static -Wl,--no-insert-timestamp'
make -j"${JOBS:-4}" ffprobe.exe
install -m 755 ffprobe.exe "$resources/ffprobe.exe"
install -m 644 COPYING.LGPLv2.1 "$resources/FFmpeg-LICENSE.txt"
cat > "$resources/FFmpeg-README.txt" <<EOF
CtrlV includes the standalone ffprobe program from FFmpeg $version.
Copyright the FFmpeg developers. Licensed under LGPL version 2.1 or later.
The accompanying FFmpeg-LICENSE.txt contains the license text.

Unmodified source: https://ffmpeg.org/releases/ffmpeg-$version.tar.xz
Source archive SHA-256: $sha256
The same source archive is available alongside the Windows installer.
Build with MinGW-w64 GCC for Windows x86_64 using apps/desktop/build-ffprobe.sh
from the CtrlV source distribution. Run ffprobe.exe -buildconf for all options.
EOF
