#!/usr/bin/env bash

set -euo pipefail

die() {
  echo "Error: $*" >&2
  exit 1
}

[[ "$(uname -s)" == "Linux" ]] || die "this script targets Linux."
case "$(uname -m)" in
  aarch64 | arm64) ;;
  *) die "this script targets ARM64; detected $(uname -m)." ;;
esac
command -v apt-get >/dev/null 2>&1 || die "this script requires an APT-based distribution."

if ((EUID == 0)); then
  sudo_cmd=()
elif command -v sudo >/dev/null 2>&1; then
  sudo_cmd=(sudo)
else
  die "run as root or install sudo."
fi

echo "Installing PowerShell prerequisites..."
"${sudo_cmd[@]}" apt-get update
"${sudo_cmd[@]}" apt-get install -y --no-install-recommends \
  ca-certificates curl less libicu-dev libssl3 libunwind8 tar zlib1g

pwsh_version="${PWSH_VERSION:-}"
if [[ -z "$pwsh_version" ]]; then
  echo "Resolving the latest stable PowerShell release..."
  release_url="$(curl -fsSL -o /dev/null -w '%{url_effective}' \
    https://github.com/PowerShell/PowerShell/releases/latest)"
  pwsh_version="${release_url##*/}"
fi
[[ "$pwsh_version" == v* ]] || pwsh_version="v$pwsh_version"
[[ "$pwsh_version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || \
  die "invalid PowerShell version: $pwsh_version"

version_number="${pwsh_version#v}"
archive_name="powershell-${version_number}-linux-arm64.tar.gz"
download_url="https://github.com/PowerShell/PowerShell/releases/download"
download_url="${download_url}/${pwsh_version}/${archive_name}"
install_parent="/opt/microsoft/powershell"
install_dir="$install_parent/7"

work_dir="$(mktemp -d)"
staged_dir=""
cleanup() {
  rm -rf -- "$work_dir"
  if [[ -n "$staged_dir" ]]; then
    "${sudo_cmd[@]}" rm -rf -- "$staged_dir"
  fi
}
trap cleanup EXIT

echo "Downloading PowerShell $pwsh_version..."
curl -fL --retry 3 -o "$work_dir/$archive_name" "$download_url"
tar -tzf "$work_dir/$archive_name" >/dev/null

"${sudo_cmd[@]}" install -d -m 0755 "$install_parent"
staged_dir="$("${sudo_cmd[@]}" mktemp -d "$install_parent/.7.new.XXXXXX")"
"${sudo_cmd[@]}" tar -xzf "$work_dir/$archive_name" -C "$staged_dir"
"${sudo_cmd[@]}" chmod 0755 "$staged_dir/pwsh"

backup_dir=""
if [[ -e "$install_dir" ]]; then
  backup_dir="$install_parent/.7.backup.$$"
  "${sudo_cmd[@]}" mv "$install_dir" "$backup_dir"
fi
if ! "${sudo_cmd[@]}" mv "$staged_dir" "$install_dir"; then
  if [[ -n "$backup_dir" ]]; then
    "${sudo_cmd[@]}" mv "$backup_dir" "$install_dir"
  fi
  die "failed to activate the new PowerShell installation."
fi
staged_dir=""
if [[ -n "$backup_dir" ]]; then
  "${sudo_cmd[@]}" rm -rf -- "$backup_dir"
fi

"${sudo_cmd[@]}" install -d -m 0755 /usr/local/bin
"${sudo_cmd[@]}" ln -sfn "$install_dir/pwsh" /usr/local/bin/pwsh

echo "PowerShell installation completed."
/usr/local/bin/pwsh --version
