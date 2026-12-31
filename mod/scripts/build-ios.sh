#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
telegram_ref="${TELEGRAM_REF:-release-11.5.2}"
checkout="${TELEGRAM_CHECKOUT:-$root/.build/telegram-ios}"
output="$root/build/ios"
config="$root/mod/configuration/monkeygram.json"

if [[ "$(uname -s)" != Darwin ]] || ! command -v xcodebuild >/dev/null; then
    echo "The MonkeyGram IPA build requires macOS and Xcode." >&2
    exit 1
fi

mkdir -p "$output"
if ! security find-identity -v -p codesigning | awk '/^[[:space:]]*[1-9][0-9]*\)/ { found = 1 } END { exit !found }'; then
    echo "Install the Apple signing certificate and its private key in the build keychain." >&2
    exit 1
fi

signing_dir="$(mktemp -d)"
trap 'rm -rf "$signing_dir"' EXIT
profiles="${MONKEYGRAM_PROFILES_DIR:-$HOME/Library/MobileDevice/Provisioning Profiles}"
python3 "$root/mod/scripts/prepare-ios-signing.py" "$config" "$profiles" \
    "$signing_dir" "$signing_dir/monkeygram.json"

mkdir -p "$(dirname "$checkout")"
if [[ ! -d "$checkout/.git" ]]; then
    git clone --depth 1 --branch "$telegram_ref" --recurse-submodules \
        --shallow-submodules https://github.com/TelegramMessenger/Telegram-iOS.git "$checkout"
fi

python3 -B "$root/mod/scripts/inject.py" "$checkout" "$root/mod"
cd "$checkout"
python3 build-system/Make/Make.py \
    --cacheDir="${MONKEYGRAM_BAZEL_CACHE:-$root/.build/bazel-cache}" \
    build \
    --configurationPath="$signing_dir/monkeygram.json" \
    --codesigningInformationPath="$signing_dir" \
    --buildNumber="${BUILD_NUMBER:-1000}" \
    --configuration=release_arm64 \
    --outputBuildArtifactsPath="$output/upstream" \
    2>&1 | tee "$output/build.log"

unzip -tq "$output/upstream/Telegram.ipa"
cp "$output/upstream/Telegram.ipa" "$output/MonkeyGram.ipa"
cd "$output"
zip -q -j MonkeyGram-IPA.zip MonkeyGram.ipa
unzip -tq MonkeyGram-IPA.zip
