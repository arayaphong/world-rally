#!/usr/bin/env bash
# Install the pinned Android SDK, NDK, Gradle and library sources under build/. Needs Java 17 or newer.
# Using these packages accepts the licence at https://developer.android.com/studio/terms.
# The archives come straight from the SDK repository because sdkmanager is deprecated and
# its replacement reports usage data.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
sdk=${ANDROID_SDK_DIR:-$root/build/android-sdk}
gradle_version=9.9.4
google=https://dl.google.com/android/repository
mkdir -p "$root/build"
stage=$(mktemp -d -- "$root/build/.android-setup.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT

# install DESTINATION URL CHECK_COMMAND CHECKSUM
install_zip() {
    local target=$1 url=$2 check=$3 sum=$4 work entries
    [[ ! -e $target ]] || return 0
    work=$(mktemp -d -- "$stage/zip.XXXXXX")
    curl -fsSL --retry 4 --retry-all-errors -o "$work/archive.zip" "$url"
    printf '%s  %s\n' "$sum" "$work/archive.zip" | "$check" --check --quiet -
    unzip -q "$work/archive.zip" -d "$work/files"
    mkdir -p "$(dirname -- "$target")"
    # Most archives hold one folder. CMake's holds its files directly.
    entries=("$work/files"/*)
    if (( ${#entries[@]} == 1 )); then
        mv "${entries[0]}" "$target"
    else
        mv "$work/files" "$target"
    fi
    echo "Installed $target"
}

# Keep these versions in step with src/android/app/build.gradle.kts.
pids=()
install_zip "$sdk/platforms/android-37.2" "$google/platform-37.2_r02.zip" \
    sha1sum d52b3062af96f7c4dfdca5a479cd1db33ae83762 & pids+=($!)
install_zip "$sdk/build-tools/37.0.0" "$google/build-tools_r37_linux.zip" \
    sha1sum 70954e99f4c3d9d46ee70fa32624672fe7cd6ebe & pids+=($!)
install_zip "$sdk/cmake/3.31.6" "$google/cmake-3.31.6-linux.zip" \
    sha1sum a54551dabd5daf8cc99f7f51769fd00ca759be0a & pids+=($!)
install_zip "$sdk/ndk/30.0.16248370" "$google/android-ndk-r30-linux.zip" \
    sha1sum 5107f898313790e449e87eee2183d9a20602dee9 & pids+=($!)
install_zip "$root/build/gradle-$gradle_version" "https://services.gradle.org/distributions/gradle-$gradle_version-bin.zip" \
    sha256sum b2e9488498a2495d12f499d55c9a16fc48b1961ef051d384e13276e333de9f9b & pids+=($!)
# Library sources compiled into the game.
github=https://codeload.github.com
libs=$root/build/android-libs
install_zip "$libs/png" "$github/pnggroup/libpng/zip/refs/tags/v1.6.50" sha256sum f6bb2544d2cf5465af3a695dee0b7eacff82f11a50aa4672ef0e19df6e16d455 & pids+=($!)
install_zip "$libs/ogg" "$github/xiph/ogg/zip/refs/tags/v1.3.6" sha256sum 71899c3d546e466d969794c93b6fa439cf1b19b9c6d80526b2a54bdf0e0cbedc & pids+=($!)
install_zip "$libs/vorbis" "$github/xiph/vorbis/zip/refs/tags/v1.3.7" sha256sum 0580e02b3a3e566fb2178c5536d7e47e04ea2e90ac47c742d152afc32324bef4 & pids+=($!)
# The web build uses the same copy.
install_zip "$root/build/highway" "$github/google/highway/zip/refs/tags/1.0.7" sha256sum 2eb48f87c099a95123dc13a9f243bd3b74d67fe1d887942903d09a211593da97 & pids+=($!)
for pid in "${pids[@]}"; do wait "$pid"; done
# The build plugin reads minor API levels only from the description that sdkmanager would write.
cat > "$sdk/platforms/android-37.2/package.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<common:repository xmlns:common="http://schemas.android.com/repository/android/common/02"
    xmlns:sdk="http://schemas.android.com/sdk/android/repo/repository2/03"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <localPackage path="platforms;android-37.2" obsolete="false">
    <type-details xsi:type="sdk:platformDetailsType">
      <api-level>37.2</api-level>
      <codename></codename>
      <extension-level>24</extension-level>
      <base-extension>true</base-extension>
      <layoutlib api="15"/>
    </type-details>
    <revision><major>2</major></revision>
    <display-name>Android SDK Platform 37.2</display-name>
  </localPackage>
</common:repository>
XML
echo "Android SDK: $sdk"
