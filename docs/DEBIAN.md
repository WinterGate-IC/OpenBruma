# Building OpenBruma (Debian edition)

## Supported architectures

- `amd64` (x86_64) ? hybrid BIOS + UEFI image
- `arm64` (aarch64) ? UEFI image

## Requirements

- Debian 13 (trixie) build environment matching the target architecture (bare metal, VM, or WSL Debian for amd64).
- Root access.
- ~10 GB free disk, ~4 GB RAM recommended.
- Internet access to `deb.debian.org`.

## Install build tools (amd64 image)

```sh
apt-get update
apt-get install -y live-build debootstrap squashfs-tools xorriso \
  isolinux syslinux-common syslinux-efi grub-efi-amd64-bin grub-pc-bin \
  mtools dosfstools parted gdisk rsync
```

Enable `contrib`, `non-free`, and `non-free-firmware` in apt sources for
firmware and Calamares settings packages.

## Install build tools (arm64 image)

Build on an arm64 Debian 13 host/chroot for best results. Cross-building from
amd64 is possible with QEMU user emulation.

```sh
apt-get update
apt-get install -y live-build debootstrap squashfs-tools xorriso \
  grub-efi-arm64-bin mtools dosfstools parted gdisk rsync \
  qemu-user-static binfmt-support
```

## Build

```sh
cp -a /path/to/OpenBruma /root/OpenBruma

# amd64 (default)
REPO_DIR=/root/OpenBruma \
BUILD_DIR=/root/openbruma-debian-build \
OUT_DIR=/root/openbruma-debian-out \
bash /root/OpenBruma/debian/build.sh

# arm64
ARCH=arm64 \
REPO_DIR=/root/OpenBruma \
BUILD_DIR=/root/openbruma-debian-build-arm64 \
OUT_DIR=/root/openbruma-debian-out-arm64 \
bash /root/OpenBruma/debian/build.sh
```

The script runs `lb clean --purge`, `lb build`, copies the resulting
`openbruma-<arch>.hybrid.iso` to `OUT_DIR`, and prints its SHA-256.

## Configuration

- `debian/auto/config` - `lb config` options (distribution, bootloaders,
  live boot append, ISO label). Respects `OPENBRUMA_ARCH` (`amd64`/`arm64`).
- `debian/config/package-lists/openbruma.list.chroot` - common package list.
- `debian/config/package-lists/openbruma-amd64.list.chroot.amd64` - amd64-only packages (microcode).
- `debian/config/includes.chroot/` - branding, Calamares branding, skel.
- `debian/config/hooks/live/0050-openbruma-live.hook.chroot` - live user,
  autologin, hostname, sudo, welcome, Calamares branding, installer wrappers,
  installed-system cleanup.
- `debian/config/hooks/live/0100-openbruma-tools.hook.chroot` - OSINT/OPSEC
  tooling; Tor Browser is fetched for the target arch, and AnonSurf is
  installed on amd64 where Parrot packages are available.

## Installers

Two launchers ship on the desktop and in the menu:

- `openbruma-install-guided` writes an `eraseDisk` partition profile to
  `/etc/calamares/modules/partition.conf` and starts Calamares.
- `openbruma-install-custom` writes a `manual` profile instead.

Both wrappers run through `pkexec`; a polkit rule allows the live user without
an extra password prompt. Running Calamares with `-c` is avoided because
Calamares 3.3 requires a full application-data directory (`qml/`) in that case.

## Boot modes

- amd64: BIOS (syslinux/isolinux hybrid MBR) and UEFI (GRUB EFI).
- arm64: UEFI (GRUB EFI).

## Notes

- The build is performed on Debian; do not use Ubuntu for the final image.
- The ISO is a hybrid image and can be written to USB with `dd` (on Linux)
  or booted directly in a VM (QEMU/UTM/VMware Fusion on Apple Silicon for arm64).
- Some third-party bundles are arch-specific: Tor Browser is downloaded for
  the target arch when available; AnonSurf (Parrot .deb) is currently packaged
  for amd64 only and is skipped on arm64.
