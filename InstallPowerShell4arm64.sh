#!/bin/bash
###########################################################
# Install PowerShell (Core) on Linux ARM64 via GitHub tarball
# Microsoft does not ship arm64 PowerShell through the
# packages.microsoft.com APT repo, so we fetch the official
# linux-arm64 tarball from the PowerShell GitHub releases.
###########################################################

set -euo pipefail

# --- Sanity checks ---
ARCH="$(uname -m)"
case "${ARCH}" in
  aarch64|arm64) ;;
  *)
    echo "This script targets ARM64 (aarch64). Detected: ${ARCH}" >&2
    exit 1
    ;;
esac

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script targets Linux. Detected: $(uname -s)" >&2
  exit 1
fi

# --- Prerequisites ---
echo "Installing prerequisites..."
if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script currently supports apt-based Linux distributions for dependency installation." >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  curl ca-certificates tar libicu-dev less

# --- Determine version ---
# Allow override:  PWSH_VERSION=v7.4.5 ./InstallPowerShell4arm64.sh
PWSH_VERSION="${PWSH_VERSION:-}"
if [[ -z "${PWSH_VERSION}" ]]; then
  echo "Resolving latest stable PowerShell release..."
  RELEASE_URL="$(curl -fsSL -o /dev/null -w '%{url_effective}' \
    'https://aka.ms/PowerShell-Release?tag=stable')"
  RESOLVED_NAME="$(basename "${RELEASE_URL}")"

  case "${RESOLVED_NAME}" in
    v*)
      PWSH_VERSION="${RESOLVED_NAME}"
      ;;
    powershell-*-linux-arm64.tar.gz)
      PWSH_VERSION_NUM="${RESOLVED_NAME#powershell-}"
      PWSH_VERSION_NUM="${PWSH_VERSION_NUM%-linux-arm64.tar.gz}"
      PWSH_VERSION="v${PWSH_VERSION_NUM}"
      ;;
    *)
      echo "Failed to resolve the latest stable PowerShell release." >&2
      echo "Resolved URL: ${RELEASE_URL}" >&2
      exit 1
      ;;
  esac
fi

if [[ -z "${PWSH_VERSION}" || "${PWSH_VERSION}" == "null" ]]; then
  echo "Failed to determine PowerShell version." >&2
  exit 1
fi

# Strip leading 'v' for the filename: v7.4.5 -> 7.4.5
PWSH_VERSION_NUM="${PWSH_VERSION#v}"
TARBALL="powershell-${PWSH_VERSION_NUM}-linux-arm64.tar.gz"
URL="https://github.com/PowerShell/PowerShell/releases/download/${PWSH_VERSION}/${TARBALL}"

echo "PowerShell version: ${PWSH_VERSION}"
echo "Download URL:       ${URL}"

# --- Download ---
TMPDIR="$(mktemp -d)"
trap 'rm -rf "${TMPDIR}"' EXIT

echo "Downloading ${TARBALL}..."
curl -fL --retry 3 -o "${TMPDIR}/${TARBALL}" "${URL}"

# --- Install ---
INSTALL_DIR="/opt/microsoft/powershell/7"
echo "Installing to ${INSTALL_DIR}..."
sudo rm -rf "${INSTALL_DIR}"
sudo mkdir -p "${INSTALL_DIR}"
sudo tar -xzf "${TMPDIR}/${TARBALL}" -C "${INSTALL_DIR}"
sudo chmod +x "${INSTALL_DIR}/pwsh"

# Symlink into PATH
sudo ln -sf "${INSTALL_DIR}/pwsh" /usr/bin/pwsh

echo "PowerShell installation complete."
pwsh --version
