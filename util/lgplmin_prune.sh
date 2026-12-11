#!/bin/bash
# Reduce scripts.d to the dependency stages the lgplmin variant needs.
#
# Every stage outside FFBUILD_MIN_STAGES gets an override appended that makes
# ffbuild_enabled() fail and its download empty. A function defined later in a
# sourced file replaces the earlier definition, so generate.sh, download.sh
# and run_stage.sh all see the stage as disabled, exactly as they already do
# for GPL-only stages in the stock lgpl variant. Disabled stages still emit
# their ffbuild_unconfigure output (--disable-libfoo), as upstream does.
#
# Stages in FFBUILD_DEPONLY_STAGES are built only because another kept stage
# links against them; FFmpeg itself is configured with their --disable flag.
#
# Run once on a fresh checkout, before makeimage.sh. It edits files in place
# and refuses to run twice.
set -euo pipefail
cd "$(dirname "$0")/.."

FFBUILD_MIN_STAGES=(
    mingw mingw-std-threads xorg-macros base
    zlib libiconv fribidi libpng libxml2 libunibreak
    fonts freetype fontconfig harfbuzz
    libass libmp3lame libopus dav1d schannel
    final
)

# libxml2 is required by fontconfig; FFmpeg's own libxml2 user (the DASH
# demuxer) is not built.
FFBUILD_DEPONLY_STAGES=( libxml2 )

MARK="# lgplmin_prune: stage disabled"
if grep -rqF "$MARK" scripts.d; then
    echo "lgplmin_prune.sh already applied" >&2
    exit 1
fi

in_list() {
    local needle="$1"; shift
    local x
    for x in "$@"; do [[ "$x" == "$needle" ]] && return 0; done
    return 1
}

kept=()
disabled=()
while IFS= read -r -d '' f; do
    # scripts.d/50-libass.sh -> libass ; scripts.d/45-fonts/35-fontconfig.sh -> fontconfig
    name="$(basename "$f" .sh)"
    name="${name#??-}"
    name="${name#zz-}"
    if in_list "$name" "${FFBUILD_MIN_STAGES[@]}"; then
        kept+=( "$f" )
        if in_list "$name" "${FFBUILD_DEPONLY_STAGES[@]}"; then
            printf '\n# lgplmin_prune: dependency only\nffbuild_configure() { ffbuild_unconfigure; }\n' >> "$f"
        fi
    else
        disabled+=( "$f" )
        printf '\n%s\nffbuild_enabled() { return 1; }\nffbuild_dockerdl() { true; }\n' "$MARK" >> "$f"
    fi
done < <(find scripts.d -name '*.sh' -print0 | sort -z)

echo "Kept stages (${#kept[@]}):"
printf '  %s\n' "${kept[@]}"
echo "Disabled stages: ${#disabled[@]}"
