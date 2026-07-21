#!/usr/bin/env bash

set -euo pipefail

die() {
  echo "Error: $*" >&2
  exit 1
}

command -v apt-get >/dev/null 2>&1 || die "this script requires an APT-based distribution."
if ((EUID == 0)); then
  sudo_cmd=()
elif command -v sudo >/dev/null 2>&1; then
  sudo_cmd=(sudo)
else
  die "run as root or install sudo."
fi

keyring_path="/usr/share/keyrings/brave-browser-archive-keyring.gpg"
sources_path="/etc/apt/sources.list.d/brave-browser-release.sources"
keyring_url="https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg"
sources_url="https://brave-browser-apt-release.s3.brave.com/brave-browser.sources"

echo "Installing prerequisites..."
"${sudo_cmd[@]}" apt-get update
"${sudo_cmd[@]}" apt-get install -y --no-install-recommends ca-certificates curl

echo "Installing Brave's signing key and APT source..."
"${sudo_cmd[@]}" install -d -m 0755 /usr/share/keyrings /etc/apt/sources.list.d
"${sudo_cmd[@]}" curl -fsSLo "$keyring_path" "$keyring_url"
"${sudo_cmd[@]}" chmod 0644 "$keyring_path"
"${sudo_cmd[@]}" curl -fsSLo "$sources_path" "$sources_url"
"${sudo_cmd[@]}" chmod 0644 "$sources_path"

echo "Installing Brave Browser..."
"${sudo_cmd[@]}" apt-get update
"${sudo_cmd[@]}" apt-get install -y brave-browser

echo "Brave Browser installation completed successfully."
