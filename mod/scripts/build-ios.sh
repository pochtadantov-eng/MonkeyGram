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

mkdir -p "$(dirname "$checkout")" "$output"
if [[ ! -d "$checkout/.git" ]]; then
    git clone --depth 1 --branch "$telegram_ref" --recurse-submodules \
        --shallow-submodules https://github.com/TelegramMessenger/Telegram-iOS.git "$checkout"
fi

python3 -B "$root/mod/scripts/inject.py" "$checkout" "$root/mod"
cd "$checkout"
mkdir -p build-input

python3 - "$config" <<'PY'
import json
import os
from pathlib import Path
import sys

configuration = json.loads(Path(sys.argv[1]).read_text())
for config_key, env_key in [
    ("api_id", "TELEGRAM_API_ID"),
    ("api_hash", "TELEGRAM_API_HASH"),
    ("bundle_id", "MONKEYGRAM_BUNDLE_ID"),
]:
    if os.environ.get(env_key):
        configuration[config_key] = os.environ[env_key]
Path("build-input/monkeygram.json").write_text(json.dumps(configuration))
# This Telegram release supports the Bazel flag, but Make.py only wires it
# into project generation. Enable the flag in the CLI build entry point.
make = Path("build-system/Make/Make.py")
original = make.read_text()
anchor = "    bazel_command_line.invoke_build()"
patched = "    bazel_command_line.set_disable_provisioning_profiles()\n" + anchor
if patched not in original:
    if original.count(anchor) != 1:
        sys.exit("This Telegram ref needs an updated Make.py build hook.")
    make.write_text(original.replace(anchor, patched))
PY

python3 build-system/Make/Make.py \
    --cacheDir="${MONKEYGRAM_BAZEL_CACHE:-$root/.build/bazel-cache}" \
    build \
    --configurationPath=build-input/monkeygram.json \
    --xcodeManagedCodesigning \
    --buildNumber="${BUILD_NUMBER:-1000}" \
    --configuration=release_arm64 \
    --outputBuildArtifactsPath="$output/upstream" \
    2>&1 | tee "$output/build.log"

unzip -tq "$output/upstream/Telegram.ipa"
cp "$output/upstream/Telegram.ipa" "$output/MonkeyGram.ipa"
cd "$output"
zip -q -j MonkeyGram-IPA.zip MonkeyGram.ipa
unzip -tq MonkeyGram-IPA.zip
