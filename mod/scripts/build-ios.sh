#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
telegram_ref="${TELEGRAM_REF:-release-13.5}"
checkout="${TELEGRAM_CHECKOUT:-$root/.build/telegram-ios}"
output="$root/build/ios"
config="$root/mod/configuration/monkeygram.json"

if [[ "$(uname -s)" != Darwin ]] || ! command -v xcodebuild >/dev/null; then
    echo "The MonkeyGram IPA build requires macOS and Xcode." >&2
    exit 1
fi

mkdir -p "$(dirname "$checkout")" "$output"
{
    if ! xcrun --sdk iphoneos metal --version >/dev/null 2>&1; then
        echo "Installing the Xcode Metal Toolchain for iPhoneOS."
        xcodebuild -downloadComponent MetalToolchain
        xcrun --kill-cache
    fi
    xcrun --sdk iphoneos metal --version
} 2>&1 | tee "$output/build.log"

if [[ ! -d "$checkout/.git" ]]; then
    git clone --depth 1 --branch "$telegram_ref" --recurse-submodules \
        --shallow-submodules https://github.com/TelegramMessenger/Telegram-iOS.git "$checkout"
fi

python3 -B "$root/mod/scripts/inject.py" "$checkout" "$root/mod"
python3 "$root/mod/scripts/prepare-unsigned-build.py" "$checkout" "$config"

cd "$checkout"
MONKEYGRAM_UNSIGNED_BUILD=1 python3 build-system/Make/Make.py \
    --cacheDir="${MONKEYGRAM_BAZEL_CACHE:-$root/.build/bazel-cache}" \
    build \
    --configurationPath=build-input/monkeygram.json \
    --xcodeManagedCodesigning \
    --buildNumber="${BUILD_NUMBER:-1000}" \
    --configuration=release_arm64 \
    --outputBuildArtifactsPath="$output/upstream" \
    2>&1 | tee -a "$output/build.log"

ipa="$output/upstream/Telegram.ipa"
unzip -tq "$ipa"
python3 - "$ipa" <<'PYTHON'
import plistlib
import sys
from zipfile import ZipFile

with ZipFile(sys.argv[1]) as archive:
    entries = archive.namelist()
    plists = [name for name in entries if name.startswith("Payload/")
              and name.endswith(".app/Info.plist") and name.count("/") == 2]
    if len(plists) != 1:
        sys.exit("Expected exactly one app in the IPA's Payload directory.")
    app, _, _ = plists[0].rpartition("/")
    info = plistlib.loads(archive.read(plists[0]))
    if info.get("CFBundleSupportedPlatforms") != ["iPhoneOS"]:
        sys.exit("Expected an iPhoneOS bundle.")
    if f"{app}/{info['CFBundleExecutable']}" not in entries:
        sys.exit("The IPA does not contain its main executable.")
    if any(name.endswith("/embedded.mobileprovision") or ".appex/" in name
           or "_CodeSignature/" in name for name in entries):
        sys.exit("Expected an unsigned IPA with no embedded profiles or extensions.")
PYTHON

cp "$ipa" "$output/MonkeyGram.ipa"
cd "$output"
rm -f MonkeyGram-IPA.zip
zip -q -j MonkeyGram-IPA.zip MonkeyGram.ipa
unzip -tq MonkeyGram-IPA.zip
