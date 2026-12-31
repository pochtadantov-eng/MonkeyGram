#!/usr/bin/env python3
"""
Inject the MonkeyGram submodule into a Telegram-iOS checkout and
wire it into the TelegramUI build graph so it ships with the main app.

Usage:
    inject.py <telegram-ios-root> <mod-root>
"""
import re
import shutil
import sys
import pathlib

import native_gifts


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: inject.py <telegram-ios-root> <mod-root>", file=sys.stderr)
        return 2

    tg_root = pathlib.Path(sys.argv[1]).resolve()
    mod_root = pathlib.Path(sys.argv[2]).resolve()

    try:
        native_gifts.apply(tg_root)
    except (OSError, ValueError) as error:
        print(f"[!] MonkeyGram native gift integration: {error}", file=sys.stderr)
        return 1

    # 1. Copy the submodule into Telegram-iOS
    src = mod_root / "submodules" / "MonkeyGram"
    dst = tg_root / "submodules" / "MonkeyGram"
    if not src.exists():
        print(f"[!] source submodule missing: {src}", file=sys.stderr)
        return 1
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)
    print(f"[+] Copied MonkeyGram submodule into {dst}")

    # 2. Locate TelegramUI BUILD file (name can be BUILD, BUILD.bazel)
    candidates = [
        tg_root / "submodules" / "TelegramUI" / "BUILD",
        tg_root / "submodules" / "TelegramUI" / "BUILD.bazel",
    ]
    ui_build = None
    for c in candidates:
        if c.exists():
            ui_build = c
            break

    if ui_build is None:
        print("[!] TelegramUI BUILD not found at known paths; searching...")
        for p in (tg_root / "submodules" / "TelegramUI").glob("BUILD*"):
            ui_build = p
            print(f"  using: {p}")
            break

    if ui_build is None:
        print("[!] Could not locate TelegramUI BUILD. Listing submodules:")
        for p in (tg_root / "submodules").iterdir():
            print(f"  - {p.name}")
        return 1

    text = ui_build.read_text()
    dep_line = '"//submodules/MonkeyGram:MonkeyGram"'
    if dep_line in text:
        print("[=] MonkeyGram dep already present in TelegramUI BUILD")
        return 0

    patterns = [
        r"(deps\s*=\s*\[)",
        r"(deps\s*=\s*select\s*\(\s*\{\s*\"//visibility:private\"\s*:\s*\[)",
    ]
    for pat in patterns:
        m = re.search(pat, text)
        if m:
            inserted = f"{m.group(1)}\n        {dep_line},"
            text = text[: m.start()] + inserted + text[m.end():]
            ui_build.write_text(text)
            print(f"[+] Injected MonkeyGram dep into {ui_build}")
            return 0

    # Fallback: append a loose rule and hope for the best
    print("[!] Could not find deps = [ pattern. Dumping first 2KB for diagnostics:")
    print(text[:2048])
    return 1


if __name__ == "__main__":
    sys.exit(main())
