# Shell Scripts

A collection of standalone shell scripts for installing software, configuring
Linux systems, administering remote hosts, and performing a few macOS and
privacy-related tasks. Most scripts target Debian- or Ubuntu-based systems;
the intended platform is noted below.

## Software and development tools

| Script | Purpose |
| --- | --- |
| [`InstallBrave4Debian.sh`](InstallBrave4Debian.sh) | Adds Brave's signed APT repository and installs Brave Browser on Debian/Ubuntu systems. |
| [`InstallNET4arm64_CurrentUser.sh`](InstallNET4arm64_CurrentUser.sh) | Installs the latest LTS .NET SDK for ARM64 into the current user's `~/.dotnet` directory and updates their shell profile. |
| [`InstallNET4arm64_System.sh`](InstallNET4arm64_System.sh) | Installs the latest LTS .NET SDK for ARM64 system-wide under `/usr/local/share/dotnet`. |
| [`InstallPowerShell4arm64.sh`](InstallPowerShell4arm64.sh) | Downloads and installs the latest stable PowerShell release for ARM64 on an APT-based Linux system. |
| [`InstallProtonVPN4Debian.sh`](InstallProtonVPN4Debian.sh) | Adds Proton VPN's Debian repository and installs its GUI, CLI, or both, with optional GNOME tray support. |
| [`InstallVSCode4Debian.sh`](InstallVSCode4Debian.sh) | Adds Microsoft's signed APT repository and installs Visual Studio Code on Debian/Ubuntu systems. |

## Gaming and graphics

| Script | Purpose |
| --- | --- |
| [`InstallNvidiaDrivers4Debian.sh`](InstallNvidiaDrivers4Debian.sh) | Uses Ubuntu's graphics-drivers PPA and `ubuntu-drivers` to install the recommended NVIDIA driver and Vulkan utilities. |
| [`Prep4Gaming_Steam.sh`](Prep4Gaming_Steam.sh) | Enables 32-bit package support and installs Steam plus common graphics, audio, and runtime libraries on Debian/Ubuntu systems. |

## System and browser maintenance

| Script | Purpose |
| --- | --- |
| [`ClearHistorySafari.sh`](ClearHistorySafari.sh) | Removes Safari's local history database files on macOS after warning if Safari is running. |
| [`ResizeDrive4Debian.sh`](ResizeDrive4Debian.sh) | Inspects or expands a selected disk partition to the end of its device with `parted`; it does not resize the filesystem inside the partition. |

## Remote host administration

| Script | Purpose |
| --- | --- |
| [`CopyFile2RemoteHosts.sh`](CopyFile2RemoteHosts.sh) | Demonstrates copying a file to several hosts with `pscp`; its host list, username, password, and filename are placeholders that must be replaced. |
| [`SSH4Hosts.sh`](SSH4Hosts.sh) | Demonstrates installing an SSH key across a generated set of hosts with `sshpass` and `ssh-copy-id`; its credentials and hostnames must be customized first. |

## Privacy and proxy tools

| Script | Purpose |
| --- | --- |
| [`firefoxproxy4kali.sh`](firefoxproxy4kali.sh) | Provides a Kali Linux workflow for configuring ProxyChains with Tor and launching Firefox through the proxy. |

## Usage

Review and customize a script before running it. Then make it executable and
run it from a terminal:

```bash
chmod +x ScriptName.sh
./ScriptName.sh
```

Some scripts expect to be run as root, while others invoke `sudo` only for the
commands that need it. Follow the checks and instructions in the individual
script rather than automatically running every script with `sudo`.

## Safety notes

These scripts can add third-party package repositories, install or upgrade
packages, change system configuration, delete browser data, modify a partition
table, or connect to remote systems. Test unfamiliar scripts in a disposable
environment first and keep appropriate backups.

In particular:

- Replace every example hostname, username, password, and file path before
  using the remote-host scripts.
- `SSH4Hosts.sh` temporarily writes a password to disk and disables strict SSH
  host-key checking. Treat it as a starting point, not a secure default.
- Back up important data before using `ResizeDrive4Debian.sh`, and remember to
  resize the filesystem separately after expanding a partition.
- Confirm that repository URLs, signing keys, release versions, and package
  names are still appropriate for your operating-system release.
