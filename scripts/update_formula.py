#!/usr/bin/env python3
"""Update the Pangolin CLI formula from the latest stable GitHub release."""

from __future__ import annotations

import hashlib
import json
import os
import platform
import re
import stat
import subprocess
import tempfile
import urllib.request
from pathlib import Path


API_URL = "https://api.github.com/repos/fosrl/cli/releases/latest"
FORMULA = Path(__file__).resolve().parents[1] / "Formula" / "pangolin-cli.rb"
ASSETS = {
    "amd64": "pangolin-cli_linux_amd64",
    "arm64": "pangolin-cli_linux_arm64",
}


def fetch(url: str) -> bytes:
    request = urllib.request.Request(
        url,
        headers={
            "Accept": "application/vnd.github+json",
            "User-Agent": "homebrew-pangolin-cli-updater",
        },
    )
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def version_key(version: str) -> tuple[int, ...]:
    if not re.fullmatch(r"\d+(?:\.\d+)+", version):
        raise RuntimeError(f"Refusing unexpected release version: {version!r}")
    return tuple(int(part) for part in version.split("."))


def replace_once(text: str, pattern: str, replacement: str) -> str:
    updated, count = re.subn(pattern, replacement, text, count=1)
    if count != 1:
        raise RuntimeError(f"Expected one formula match for {pattern!r}, found {count}")
    return updated


def main() -> None:
    release = json.loads(fetch(API_URL))
    if release.get("draft") or release.get("prerelease"):
        raise RuntimeError("GitHub's latest release is not a stable published release")

    version = str(release["tag_name"]).removeprefix("v")
    formula = FORMULA.read_text()
    current_match = re.search(r'^  version "([^"]+)"$', formula, re.MULTILINE)
    if not current_match:
        raise RuntimeError("Could not find the current formula version")
    current = current_match.group(1)

    if version_key(version) < version_key(current):
        raise RuntimeError(f"Refusing to downgrade from {current} to {version}")
    if version == current:
        print(f"Pangolin CLI {version} is already current")
        return

    assets = {asset["name"]: asset for asset in release.get("assets", [])}
    checksums: dict[str, str] = {}

    with tempfile.TemporaryDirectory(prefix="pangolin-cli-update-") as temp_dir:
        for architecture, name in ASSETS.items():
            asset = assets.get(name)
            if not asset:
                raise RuntimeError(f"Release {version} is missing {name}")

            digest = str(asset.get("digest") or "")
            if not digest.startswith("sha256:"):
                raise RuntimeError(f"Release asset {name} has no SHA-256 digest")
            expected = digest.removeprefix("sha256:")
            payload = fetch(asset["browser_download_url"])
            actual = hashlib.sha256(payload).hexdigest()
            if actual != expected:
                raise RuntimeError(
                    f"Checksum mismatch for {name}: expected {expected}, got {actual}"
                )
            checksums[architecture] = actual

            machine = platform.machine().lower()
            native = (architecture == "amd64" and machine in {"x86_64", "amd64"}) or (
                architecture == "arm64" and machine in {"aarch64", "arm64"}
            )
            if native:
                binary = Path(temp_dir) / name
                binary.write_bytes(payload)
                binary.chmod(binary.stat().st_mode | stat.S_IXUSR)
                output = subprocess.check_output(
                    [binary, "version"], text=True, timeout=30
                ).strip()
                if version not in output:
                    raise RuntimeError(
                        f"Native binary reported {output!r}, expected {version!r}"
                    )

    updated = replace_once(
        formula, r'^  version "[^"]+"$', f'  version "{version}"'
    )
    for architecture, name in ASSETS.items():
        updated = replace_once(
            updated,
            rf"releases/download/[^/]+/{re.escape(name)}",
            f"releases/download/{version}/{name}",
        )

    # The SHA lines occur in the same amd64/arm64 order as ASSETS.
    sha_index = 0

    def replace_sha(match: re.Match[str]) -> str:
        nonlocal sha_index
        architecture = tuple(ASSETS)[sha_index]
        sha_index += 1
        return f'      sha256 "{checksums[architecture]}"'

    updated, count = re.subn(
        r'^      sha256 "[0-9a-f]{64}"$', replace_sha, updated, flags=re.MULTILINE
    )
    if count != len(ASSETS):
        raise RuntimeError(f"Expected {len(ASSETS)} SHA lines, found {count}")

    FORMULA.write_text(updated)
    print(f"Updated Pangolin CLI formula from {current} to {version}")


if __name__ == "__main__":
    main()
