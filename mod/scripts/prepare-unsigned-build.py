"""Configure Telegram's pinned Bazel rules to export an IPA for later signing."""

import json
import os
import sys
from pathlib import Path


def replace_once(source: str, original: str, replacement: str) -> str:
    if replacement in source:
        return source
    if source.count(original) != 1:
        raise ValueError(f"Unexpected upstream build script near {original.splitlines()[0]!r}")
    return source.replace(original, replacement)


def prepare(checkout: Path, template: Path) -> None:
    make = checkout / "build-system/Make/Make.py"
    source = make.read_text()
    # Remove the hook left by the first MonkeyGram build script, if present.
    source = source.replace(
        "    bazel_command_line.set_disable_provisioning_profiles()\n"
        "    bazel_command_line.invoke_build()",
        "    bazel_command_line.invoke_build()",
    )
    anchor = "        combined_arguments += ['build']\n"
    command = replace_once(source, anchor, anchor + """
        if os.environ.get('MONKEYGRAM_UNSIGNED_BUILD') == '1':
            combined_arguments += [
                '--//Telegram:disableExtensions',
                '--//Telegram:disableProvisioningProfiles',
                '--features=disable_legacy_signing',
            ]
""")

    ios_rules = checkout / "build-system/bazel-rules/rules_apple/apple/internal/ios_rules.bzl"
    rules = ios_rules.read_text()
    # The pinned rule still tries to embed a profile even when the existing
    # disable_legacy_signing feature requests a bundle without a signature.
    start = rules.index("def _ios_application_impl(ctx):")
    end = rules.index("\ndef ", start)
    application = replace_once(
        rules[start:end],
        """    if platform_prerequisites.platform.is_device:
        processor_partials.append(
            partials.provisioning_profile_partial(""",
        """    if platform_prerequisites.platform.is_device and (
        provisioning_profile or "disable_legacy_signing" not in features
    ):
        processor_partials.append(
            partials.provisioning_profile_partial(""",
    )

    config = json.loads(template.read_text())
    for key, name in (
        ("api_id", "TELEGRAM_API_ID"),
        ("api_hash", "TELEGRAM_API_HASH"),
        ("bundle_id", "MONKEYGRAM_BUNDLE_ID"),
    ):
        if os.environ.get(name):
            config[key] = os.environ[name]

    make.write_text(command)
    ios_rules.write_text(rules[:start] + application + rules[end:])
    output = checkout / "build-input/monkeygram.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(config))


if __name__ == "__main__":
    try:
        prepare(*(Path(value) for value in sys.argv[1:]))
    except (OSError, ValueError) as error:
        sys.exit(f"MonkeyGram unsigned build: {error}")
