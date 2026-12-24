#!/usr/bin/env bash
# Build the browser game from prepared resources: build_web.sh GAME_ROOT OUTPUT_DIR
# GAME_ROOT holds assets/ and data/, such as build/native-assets or build/native-game.
set -euo pipefail
if [[ $# != 2 ]]; then
    echo 'Usage: build_web.sh GAME_ROOT OUTPUT_DIR' >&2
    exit 2
fi
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
game=$(cd -- "$1" && pwd)
out=$(realpath -m -- "$2")
src=$root/src
scenes=$src/scenes
if [[ -e $out && -n "$(ls -A -- "$out")" && ! -f $out/rally.wasm ]]; then
    echo "Use an empty destination or an existing web build: $out" >&2
    exit 1
fi
"$root/scripts/setup_emsdk.sh"
export EMSDK_QUIET=1
# shellcheck disable=SC1091
source "${EMSDK_DIR:-$root/build/emsdk}/emsdk_env.sh"
stage=$(mktemp -d -- "$root/build/.web-build.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
mkdir -p "$stage/site" "$stage/files" "$root/build/web-music"

ports=(--use-port=libpng --use-port=vorbis)
flags=(-O2 -msimd128 -fwasm-exceptions -Wall -Wextra -DHWY_SHARED_DEFINE "${ports[@]}"
       -I"$src/abi" -I"$src/compat" -I"$scenes/common" -I"$src/host" -I"$src/web" -isystem "$root/build/highway")
embuilder build libpng vorbis >/dev/null 2>&1
# The three modules export the same entry point, so each gets its own name in the single program.
compile() {
    local name=$1 source=$2 object
    object=$stage/$(basename "$source").o
    local define=()
    [[ $name == shared ]] || define=(-Dwrf_get_scene="${name}_get_scene")
    case $source in
        *.c) emcc -std=c11 -D_POSIX_C_SOURCE=200809L "${flags[@]}" "${define[@]}" -c "$source" -o "$object" ;;
        *) em++ -std=c++17 "${flags[@]}" "${define[@]}" -c "$source" -o "$object" ;;
    esac
}
export -f compile
{
    printf 'front %s\n' "$scenes"/front/*.c
    printf 'selection %s\n' "$scenes"/selection/*.c
    printf 'road %s\n' "$scenes"/road/*.cpp "$scenes"/road/*.c
    printf 'shared %s\n' "$scenes"/common/*.c "$scenes"/common/*.cpp "$src"/compat/*.c "$src"/web/*.cpp \
        "$src"/host/{controller_input,game_files,native_mixer,module_services,scene_runner,touch_layout}.cpp
} > "$stage/sources"
pids=()
jobs=$(nproc)
while read -r name source; do
    while (( $(jobs -rp | wc -l) >= jobs )); do wait -n; done
    compile "$name" "$source" & pids+=($!)
done < "$stage/sources"
for pid in "${pids[@]}"; do wait "$pid"; done

# Images and effects travel as sprite sheets and one WAV. The other tables go in assets.bin.
# All of them load before the game starts.
mkdir -p "$stage/files/defaults"
cp -r "$game/data" "$stage/files/defaults/"
rm -f "$stage/files/defaults/data/profile.ini" # the name of whoever played this copy
mv "$stage/files/defaults/data"/* "$stage/files/defaults/" && rmdir "$stage/files/defaults/data"
python3 -B "$root/scripts/pack_web_assets.py" "$game" "$stage/site"
tar -C "$game" --exclude=assets/MUSIC --exclude='*.png' --exclude='*.wav' -cf - assets | tar -C "$stage/files" -xf -
em++ "${flags[@]}" "$stage"/*.o -lembind -lidbfs.js -sDYNAMIC_EXECUTION=0 -sALLOW_MEMORY_GROWTH \
    -sINITIAL_MEMORY=67108864 -sSTACK_SIZE=1048576 -sENVIRONMENT=web -sFORCE_FILESYSTEM \
    -sEXPORTED_RUNTIME_METHODS=FS,IDBFS --preload-file "$stage/files/assets@/assets" \
    --preload-file "$stage/files/defaults@/defaults" -o "$stage/site/rally.js"
mv "$stage/site/rally.data" "$stage/site/assets.bin"
cp "$src"/web/*.{html,css,js} "$stage/site/"

# The mixer outputs mono at 22,222 Hz, so small files with equal channels sound the same.
# Keep 44,100 Hz stereo and the exact length because the mixer relies on both.
mkdir "$stage/site/music"
pids=()
for track in "$game"/assets/MUSIC/TRACK*.ogg; do
    small=$root/build/web-music/$(sha256sum "$track" | cut -c1-16)-q1.ogg
    if [[ ! -f $small ]]; then
        while (( $(jobs -rp | wc -l) >= jobs )); do wait -n; done
        { ffmpeg -nostdin -v error -y -i "$track" -map_metadata -1 -af 'pan=stereo|c0=.5*c0+.5*c1|c1=.5*c0+.5*c1' \
            -c:a libvorbis -q:a 1 "$small.part.ogg" && mv "$small.part.ogg" "$small"; } & pids+=($!)
    fi
done
for pid in "${pids[@]}"; do wait "$pid"; done
for track in "$game"/assets/MUSIC/TRACK*.ogg; do
    cp "$root/build/web-music/$(sha256sum "$track" | cut -c1-16)-q1.ogg" "$stage/site/music/$(basename "$track")"
done
rm -rf -- "$out"
mkdir -p "$(dirname -- "$out")"
mv "$stage/site" "$out"
echo "Web build: $out ($(du -sh "$out" | cut -f1))"
