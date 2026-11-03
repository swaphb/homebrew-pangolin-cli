#!/usr/bin/env bash
set -euo pipefail

readonly api_url="https://api.github.com/repos/fosrl/cli/releases/latest"
readonly formula="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/Formula/pangolin-cli.rb"

release="$(curl -fsSL \
  -H 'Accept: application/vnd.github+json' \
  -H 'User-Agent: homebrew-pangolin-cli-updater' \
  "$api_url")"

if [[ "$(jq -r '.draft or .prerelease' <<<"$release")" == "true" ]]; then
  echo "GitHub's latest release is not stable" >&2
  exit 1
fi

version="$(jq -r '.tag_name | sub("^v"; "")' <<<"$release")"
current="$(sed -n 's/^  version "\([^"]*\)"$/\1/p' "$formula")"

[[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]] || {
  echo "Refusing unexpected release version: $version" >&2
  exit 1
}
[[ -n "$current" ]] || {
  echo "Could not find the current formula version" >&2
  exit 1
}

if [[ "$version" == "$current" ]]; then
  echo "Pangolin CLI $version is already current"
  exit 0
fi

if [[ "$(printf '%s\n%s\n' "$current" "$version" | sort -V | tail -1)" != "$version" ]]; then
  echo "Refusing to downgrade from $current to $version" >&2
  exit 1
fi

temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

declare -A checksums
for architecture in amd64 arm64; do
  name="pangolin-cli_linux_${architecture}"
  url="$(jq -er --arg name "$name" '.assets[] | select(.name == $name) | .browser_download_url' <<<"$release")"
  digest="$(jq -er --arg name "$name" '.assets[] | select(.name == $name) | .digest' <<<"$release")"
  expected="${digest#sha256:}"
  [[ "$digest" == sha256:* && "$expected" =~ ^[0-9a-f]{64}$ ]] || {
    echo "Release asset $name has no valid SHA-256 digest" >&2
    exit 1
  }

  curl -fsSL -o "$temp_dir/$name" "$url"
  actual="$(sha256sum "$temp_dir/$name" | cut -d' ' -f1)"
  [[ "$actual" == "$expected" ]] || {
    echo "Checksum mismatch for $name: expected $expected, got $actual" >&2
    exit 1
  }
  checksums[$architecture]="$actual"
done

case "$(uname -m)" in
  x86_64 | amd64) native=amd64 ;;
  aarch64 | arm64) native=arm64 ;;
  *) native="" ;;
esac
if [[ -n "$native" ]]; then
  chmod +x "$temp_dir/pangolin-cli_linux_${native}"
  reported="$($temp_dir/pangolin-cli_linux_${native} version)"
  [[ "$reported" == *"$version"* ]] || {
    echo "Native binary reported '$reported', expected '$version'" >&2
    exit 1
  }
fi

sed -E -i \
  -e "s|^  version \"[^\"]+\"$|  version \"$version\"|" \
  -e "s|releases/download/[^/]+/pangolin-cli_linux_amd64|releases/download/$version/pangolin-cli_linux_amd64|" \
  -e "s|releases/download/[^/]+/pangolin-cli_linux_arm64|releases/download/$version/pangolin-cli_linux_arm64|" \
  "$formula"
sed -E -i "/on_intel do/,/    end/ s|sha256 \"[0-9a-f]{64}\"|sha256 \"${checksums[amd64]}\"|" "$formula"
sed -E -i "/on_arm do/,/    end/ s|sha256 \"[0-9a-f]{64}\"|sha256 \"${checksums[arm64]}\"|" "$formula"

grep -Fq "version \"$version\"" "$formula"
grep -Fq "sha256 \"${checksums[amd64]}\"" "$formula"
grep -Fq "sha256 \"${checksums[arm64]}\"" "$formula"
echo "Updated Pangolin CLI formula from $current to $version"
