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

key_url="https://packages.microsoft.com/keys/microsoft.asc"
key_path="/usr/share/keyrings/microsoft.gpg"
sources_path="/etc/apt/sources.list.d/vscode.sources"

work_dir="$(mktemp -d)"
cleanup() {
  rm -rf -- "$work_dir"
}
trap cleanup EXIT

echo "Installing prerequisites..."
"${sudo_cmd[@]}" apt-get update
"${sudo_cmd[@]}" apt-get install -y --no-install-recommends ca-certificates gpg wget

echo "Installing Microsoft's signing key..."
wget -qO "$work_dir/microsoft.asc" "$key_url"
gpg --batch --yes --dearmor --output "$work_dir/microsoft.gpg" "$work_dir/microsoft.asc"
"${sudo_cmd[@]}" install -d -m 0755 /usr/share/keyrings /etc/apt/sources.list.d
"${sudo_cmd[@]}" install -o root -g root -m 0644 "$work_dir/microsoft.gpg" "$key_path"

cat >"$work_dir/vscode.sources" <<'EOF'
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64 arm64 armhf
Signed-By: /usr/share/keyrings/microsoft.gpg
EOF
"${sudo_cmd[@]}" install -o root -g root -m 0644 "$work_dir/vscode.sources" "$sources_path"

echo "Installing Visual Studio Code..."
"${sudo_cmd[@]}" apt-get update
"${sudo_cmd[@]}" apt-get install -y code

echo "Visual Studio Code installation completed successfully."
