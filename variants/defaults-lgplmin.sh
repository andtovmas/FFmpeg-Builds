#!/bin/bash
# Minimal LGPL-2.1-or-later configuration for a Windows desktop video editor.
#
# Differences from defaults-lgpl.sh:
#   * no --enable-version3, so the result stays LGPL version 2.1 or later;
#   * --disable-everything / --disable-autodetect, then an explicit allowlist
#     of the components the application actually uses;
#   * H.264 and AAC encoding are delegated to the Windows Media Foundation
#     wrappers (h264_mf, aac_mf). FFmpeg's own AAC encoder and decoder are not
#     built.
#   * the stage list is reduced by util/lgplmin_prune.sh (see FFBUILD_MIN_STAGES
#     there); no GPL or nonfree dependency is built or linked.
#
# Nothing here asserts anything about patents. LGPL licensing of the code is a
# separate question from patent licensing of the formats it handles.

_join() { local IFS=,; echo "$*"; }

_ENCODERS=(
    h264_mf aac_mf
    libmp3lame libopus flac
    pcm_s16le pcm_f32le
    png mjpeg rawvideo wrapped_avframe
    mpeg4
)

_DECODERS=(
    h264 hevc mpeg4 msmpeg4v3 mjpeg prores dnxhd vp8 vp9 libdav1d theora
    png bmp webp
    mp3 mp3float mp2 flac alac vorbis opus ac3 eac3 wmav1 wmav2 wmapro
    pcm_s16le pcm_s16be pcm_s24le pcm_s24be pcm_s32le pcm_f32le pcm_f64le pcm_u8
    pcm_alaw pcm_mulaw adpcm_ms adpcm_ima_wav
    rawvideo wrapped_avframe
)

_PARSERS=(
    h264 hevc aac mpeg4video mjpeg vp8 vp9 av1 mpegaudio flac opus vorbis ac3
    png webp bmp dnxhd
)

_BSFS=(
    h264_mp4toannexb hevc_mp4toannexb aac_adtstoasc extract_extradata
    vp9_superframe_split
)

_DEMUXERS=(
    mov matroska avi mp3 wav flac ogg aiff asf aac concat
    image2 image_png_pipe image_jpeg_pipe image_bmp_pipe image_webp_pipe
    rawvideo
)

_MUXERS=(
    mp4 ipod mov hls wav flac mp3 image2 image2pipe rawvideo pcm_f32le null md5
)

_PROTOCOLS=(
    file pipe tcp tls http https
)

_FILTERS=(
    # graph endpoints
    buffer buffersink abuffer abuffersink
    # audio
    adelay afade aformat alimiter amix anull apad aresample asplit atrim
    dynaudnorm volume sine showfreqs showwaves
    # video
    color testsrc smptebars alphamerge ass blend colorchannelmixer crop
    drawtext extractplanes fade format fps gblur geq vflip hflip transpose
    rotate vstack lagfun metadata null nullsink overlay pad scale setpts setsar
    split trim unpremultiply zoompan scdet
    # used only by the application's test suite
    aevalsrc anoisesrc anullsrc gradients psnr ssim select testsrc2
    volumedetect pan join
)

FF_CONFIGURE="--disable-debug --disable-autodetect --disable-everything --disable-ffplay \
--enable-mediafoundation \
--enable-encoder=$(_join "${_ENCODERS[@]}") \
--enable-decoder=$(_join "${_DECODERS[@]}") \
--enable-parser=$(_join "${_PARSERS[@]}") \
--enable-bsf=$(_join "${_BSFS[@]}") \
--enable-demuxer=$(_join "${_DEMUXERS[@]}") \
--enable-muxer=$(_join "${_MUXERS[@]}") \
--enable-protocol=$(_join "${_PROTOCOLS[@]}") \
--enable-indev=lavfi \
--enable-filter=$(_join "${_FILTERS[@]}")"

unset -f _join
unset _ENCODERS _DECODERS _PARSERS _BSFS _DEMUXERS _MUXERS _PROTOCOLS _FILTERS

FF_CFLAGS=""
FF_CXXFLAGS=""
FF_LDFLAGS=""
GIT_BRANCH="master"
# Exact FFmpeg commit checked out after cloning GIT_BRANCH (see build.sh).
# 6ae491a26c is the commit of the build the application currently ships
# (N-127032-g6ae491a26c), so behaviour changes come only from configuration.
FFMPEG_COMMIT="6ae491a26c8320d1bbfdc3f137b1ea1e9989afaa"
LICENSE_FILE="COPYING.LGPLv2.1"
