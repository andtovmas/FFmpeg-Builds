# win64-lgplmin: a minimal LGPL FFmpeg build for Windows

This branch adds one build variant, `win64-lgplmin`, to the
[BtbN FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds) scripts. Everything
else is upstream code under upstream's MIT licence (see `LICENSE`).

The variant produces a static `ffmpeg.exe` / `ffprobe.exe` for 64-bit Windows
that:

- is configured **without** `--enable-gpl`, `--enable-version3` or
  `--enable-nonfree`, so FFmpeg's own licence is LGPL version 2.1 or later;
- links no GPL library (no x264, x265, FFTW, chromaprint, etc.);
- builds only an explicit allowlist of codecs, formats and filters
  (`--disable-everything` plus `--enable-…` lists);
- encodes H.264 and AAC only through FFmpeg's Windows Media Foundation wrappers
  (`h264_mf`, `aac_mf`), which call the codecs installed with Windows. FFmpeg's
  own AAC encoder and decoder are not built.

## Files changed relative to upstream

| File | Change |
|---|---|
| `variants/win64-lgplmin.sh` | new: the variant entry point |
| `variants/defaults-lgplmin.sh` | new: configure allowlist, FFmpeg commit pin, licence file |
| `util/lgplmin_prune.sh` | new: disables every dependency stage outside the allowlist |
| `build.sh` | checks out `FFMPEG_COMMIT` after cloning and verifies it |
| `.github/workflows/build-win64-lgplmin.yml` | new: single manual job on a standard `ubuntu-latest` runner |
| `.github/workflows/build.yml`, `pr.yml`, `.github/dependabot.yml` | removed, so pushes start no builds |
| `LGPLMIN.md` | this file |

## FFmpeg source

- Repository: <https://github.com/FFmpeg/FFmpeg>
- Commit: `6ae491a26c8320d1bbfdc3f137b1ea1e9989afaa` (2026-09-30, `N-127032-g6ae491a26c`)

## Configure command

`build.sh` runs FFmpeg's `./configure` with the toolchain flags BtbN's scripts
always pass, followed by the variant flags in `variants/defaults-lgplmin.sh`
and the flags emitted by the kept dependency stages. The exact command used for
a given binary is embedded in it and printed by `ffmpeg -buildconf`; every
release also records it in `build-info.txt`.

Variant flags, in order:

```
--disable-debug --disable-autodetect --disable-everything --disable-ffplay
--enable-mediafoundation
--enable-encoder=h264_mf,aac_mf,libmp3lame,libopus,flac,pcm_s16le,pcm_f32le,png,mjpeg,rawvideo,wrapped_avframe,mpeg4
--enable-decoder=h264,hevc,mpeg4,msmpeg4v3,mjpeg,prores,dnxhd,vp8,vp9,libdav1d,theora,png,bmp,webp,mp3,mp3float,mp2,flac,alac,vorbis,opus,ac3,eac3,wmav1,wmav2,wmapro,pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_f32le,pcm_f64le,pcm_u8,pcm_alaw,pcm_mulaw,adpcm_ms,adpcm_ima_wav,rawvideo,wrapped_avframe
--enable-parser=h264,hevc,aac,mpeg4video,mjpeg,vp8,vp9,av1,mpegaudio,flac,opus,vorbis,ac3,png,webp,bmp,dnxhd
--enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,aac_adtstoasc,extract_extradata,vp9_superframe_split
--enable-demuxer=mov,matroska,avi,mp3,wav,flac,ogg,aiff,asf,aac,concat,image2,image_png_pipe,image_jpeg_pipe,image_bmp_pipe,image_webp_pipe,rawvideo
--enable-muxer=mp4,ipod,mov,hls,wav,flac,mp3,image2,image2pipe,rawvideo,pcm_f32le,null,md5
--enable-protocol=file,pipe,tcp,tls,http,https
--enable-indev=lavfi
--enable-filter=buffer,buffersink,abuffer,abuffersink,adelay,afade,aformat,alimiter,amix,anull,apad,aresample,asplit,atrim,dynaudnorm,volume,sine,showfreqs,showwaves,color,testsrc,smptebars,alphamerge,ass,blend,colorchannelmixer,crop,drawtext,extractplanes,fade,format,fps,gblur,geq,vflip,hflip,transpose,rotate,vstack,lagfun,metadata,null,nullsink,overlay,pad,scale,setpts,setsar,split,trim,unpremultiply,zoompan,scdet,aevalsrc,anoisesrc,anullsrc,gradients,psnr,ssim,select,testsrc2,volumedetect,pan,join
```

Configure names a component by its internal name, which can differ from the
name used at run time. The raw 32-bit float PCM muxer is `pcm_f32le` to
configure but is still selected as `-f f32le` and listed as `f32le` by
`ffmpeg -muxers`. Configure warns only when no name in a list matches, so a
single misspelt name is dropped silently: check new names against the built
binary's `-encoders`, `-decoders`, `-muxers` and similar listings.

Flags added by the kept stages:

```
--disable-w32threads --enable-pthreads --enable-iconv --enable-fontconfig
--enable-libharfbuzz --enable-libfreetype --enable-libfribidi --enable-zlib
--enable-libdav1d --enable-libass --enable-libmp3lame --enable-libopus
--enable-schannel
```

Disabled stages contribute their `--disable-<lib>` flags, as in upstream's
stock `lgpl` variant.

## Libraries linked into the binary

All dependency sources are fetched at the commits pinned in `scripts.d/`.

| Stage | Project | Licence |
|---|---|---|
| mingw | mingw-w64 CRT, headers, winpthreads | mostly ZPL 2.1 / public domain; winpthreads MIT/BSD |
| mingw-std-threads | mingw-std-threads (headers) | BSD-2-Clause |
| zlib | zlib | zlib |
| libiconv | GNU libiconv | LGPL-2.1-or-later |
| fribidi | GNU FriBidi | LGPL-2.1-or-later |
| libpng | libpng | libpng/PNG Reference Library licence |
| libxml2 | libxml2 (fontconfig dependency only; not used by FFmpeg) | MIT |
| libunibreak | libunibreak | zlib |
| fonts | FreeType | FreeType Licence (FTL), chosen from FTL/GPL-2 dual licence |
| fonts | Fontconfig | MIT-style |
| fonts | HarfBuzz | MIT ("Old MIT") |
| libass | libass | ISC |
| libmp3lame | LAME | LGPL-2.0-or-later |
| libopus | Opus | BSD-3-Clause |
| dav1d | dav1d | BSD-2-Clause |
| schannel | (Windows system API; no library is built) | n/a |
| toolchain | libgcc / libstdc++ (GCC, built by crosstool-ng) | GPL-3 with GCC Runtime Library Exception |

Licence identification here is a summary for orientation; the licence files
shipped in each project's source are authoritative.

## Building

The workflow `.github/workflows/build-win64-lgplmin.yml` runs only when started
manually (`workflow_dispatch`) on a standard GitHub-hosted `ubuntu-latest`
runner. It:

1. runs `util/lgplmin_prune.sh`;
2. runs `./makeimage.sh win64 lgplmin`, which builds the Ubuntu base image, the
   MinGW-w64 cross toolchain (crosstool-ng, from source) and every kept stage
   locally — nothing is pulled from or pushed to a container registry apart
   from the public `ubuntu` base image;
3. runs `./build.sh win64 lgplmin`;
4. collects the corresponding source: the FFmpeg source at the pinned commit,
   the source archives of every built dependency stage, and these build
   scripts;
5. writes `build-info.txt` (hashes, configure line, run URL) and uploads
   everything as a workflow artifact, and optionally as a GitHub release.

On a Linux machine with Docker and buildx, the same build runs with:

```
./util/lgplmin_prune.sh
./makeimage.sh win64 lgplmin
./build.sh win64 lgplmin
```

The Ubuntu base image and its apt packages are not pinned by digest, so builds
are reproducible in configuration and source but not necessarily bit for bit.

## Corresponding source and relinking

Each release carries `ffmpeg-<commit>.tar.gz`, `dependency-sources.tar` and
`build-scripts.tar.gz` next to the binary. Together with this repository they
are the complete source and the scripts used to control compilation and
linking of the binary.

## What this build does not claim

LGPL licensing covers copyright in the code. It says nothing about patents.
This build does not make any statement about patent rights in H.264/AVC, HEVC,
AAC or any other format, whether encoding happens in FFmpeg or in Windows
Media Foundation.
