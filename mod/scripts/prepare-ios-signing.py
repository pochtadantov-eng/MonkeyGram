"""Stage the installed Apple provisioning profiles required by Telegram-iOS."""

from datetime import datetime, timezone
import json
import os
import plistlib
import shutil
import subprocess
import sys
from pathlib import Path

PROFILE_SUFFIXES = (
    "",
    ".Share",
    ".NotificationContent",
    ".NotificationService",
    ".SiriIntents",
    ".Widget",
    ".BroadcastUpload",
)


def prepare(template: Path, source: Path, signing: Path, output: Path) -> None:
    config = json.loads(template.read_text())
    for key, name in (
        ("api_id", "TELEGRAM_API_ID"),
        ("api_hash", "TELEGRAM_API_HASH"),
        ("bundle_id", "MONKEYGRAM_BUNDLE_ID"),
    ):
        if os.environ.get(name):
            config[key] = os.environ[name]

    bundle_id = config["bundle_id"]
    groups = {}
    now = datetime.now(timezone.utc).replace(tzinfo=None)
    for path in sorted(source.glob("*.mobileprovision")):
        result = subprocess.run(
            ["security", "cms", "-D", "-i", str(path)], capture_output=True, check=True
        )
        profile = plistlib.loads(result.stdout)
        expires = profile["ExpirationDate"]
        if expires <= now:
            continue
        entitlements = profile["Entitlements"]
        teams = profile.get("TeamIdentifier", [])
        if len(teams) != 1:
            continue
        team = teams[0]
        identifier = entitlements.get("application-identifier", "")
        for suffix in PROFILE_SUFFIXES:
            if identifier != f"{team}.{bundle_id}{suffix}":
                continue
            if not suffix and not entitlements.get("aps-environment"):
                continue
            entries = groups.setdefault(team, {})
            if suffix not in entries or expires > entries[suffix][0]:
                entries[suffix] = (expires, path)

    team = os.environ.get("MONKEYGRAM_TEAM_ID")
    if not team:
        complete = [name for name, profiles in groups.items() if len(profiles) == len(PROFILE_SUFFIXES)]
        if len(complete) > 1:
            raise ValueError("Multiple Apple teams have matching profiles. Set MONKEYGRAM_TEAM_ID.")
        if complete:
            team = complete[0]

    profiles = groups.get(team, {})
    missing = [bundle_id + suffix for suffix in PROFILE_SUFFIXES if suffix not in profiles]
    if missing:
        raise ValueError("Missing Apple provisioning profiles from one team: " + ", ".join(missing)
                         + ". The app profile must include Push Notifications (aps-environment).")

    destination = signing / "profiles"
    destination.mkdir(parents=True, exist_ok=True)
    (signing / "certs").mkdir(exist_ok=True)
    for suffix in PROFILE_SUFFIXES:
        shutil.copyfile(profiles[suffix][1], destination / f"{bundle_id}{suffix}.mobileprovision")

    config["team_id"] = team
    output.write_text(json.dumps(config))


if __name__ == "__main__":
    try:
        prepare(*(Path(value) for value in sys.argv[1:]))
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"MonkeyGram signing: {error}")
