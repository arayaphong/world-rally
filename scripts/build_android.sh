#!/usr/bin/env bash
# Build the signed Android game: WRF_KEYSTORE=KEY_FILE build_android.sh GAME_ROOT OUTPUT_DIR
# GAME_ROOT holds the prepared assets/ and data/. The APK contains them, so keep it private.
# Run setup_android_sdk.sh first. Create the key once and keep it, because Android installs
# an update over the old game, with its saves, only when both have the same key:
#   keytool -genkeypair -keystore KEY_FILE -alias rally -keyalg RSA -keysize 4096 \
#       -validity 20000 -storepass "$WRF_KEYSTORE_PASSWORD" -dname 'CN=World Rally'
set -euo pipefail
if [[ $# != 2 || -z ${WRF_KEYSTORE:-} ]]; then
    echo 'Usage: WRF_KEYSTORE=KEY_FILE build_android.sh GAME_ROOT OUTPUT_DIR' >&2
    exit 2
fi
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
game=$(realpath -e -- "$1")
out=$(realpath -m -- "$2")
for file in assets/SFX/engine.wav data/SETUP/SETUP.CFG; do
    [[ -f $game/$file ]] || { echo "Not a prepared game: $game/$file is missing" >&2; exit 1; }
done
WRF_KEYSTORE=$(realpath -e -- "$WRF_KEYSTORE")
# The key file itself is the secret. The password only satisfies its format.
WRF_KEYSTORE_PASSWORD=${WRF_KEYSTORE_PASSWORD:-world-rally}
export WRF_KEYSTORE WRF_KEYSTORE_PASSWORD
case $WRF_KEYSTORE in
    "$root"/build/* | "$root"/game/*) ;;
    "$root"/*) echo "Keep the key outside the repository: $WRF_KEYSTORE" >&2; exit 1 ;;
esac
export ANDROID_HOME=${ANDROID_SDK_DIR:-$root/build/android-sdk}
work=$root/build/android-gradle
rm -rf -- "$work/game"
mkdir -p "$work/game"
cp -r "$game/assets" "$game/data" "$work/game/"
rm -f "$work/game/data/profile.ini" # the name of whoever played this copy
# Android refuses to replace a newer version, so number the builds by the hour in UTC.
"$root/build/gradle-9.9.4/bin/gradle" --project-dir "$root/src/android/app" --project-cache-dir "$work/cache" \
    --console=plain --quiet assembleRelease \
    -Prally.versionCode="$(date -u +%y%m%d%H)" \
    -Prally.versionName="$(git -C "$root" describe --always --dirty)"
mkdir -p "$out"
cp "$work/app/outputs/apk/release/world-rally-release.apk" "$out/world-rally.apk"
echo "Android build: $out/world-rally.apk ($(du -h "$out/world-rally.apk" | cut -f1))"
