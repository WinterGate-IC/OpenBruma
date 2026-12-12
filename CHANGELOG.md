# Changelog

## [0.4.3] - 2026-12-12

### Fixed
- **Live installer reliability (amd64 + arm64)**: run the selected installer
  through a new `openbruma-install-launch` wrapper that grants root X access,
  calls Calamares via `pkexec`, and falls back to the live user's passwordless
  sudo if polkit is unavailable.
- **polkit**: authorize both `org.freedesktop.policykit.exec` and
  `com.github.calamares.calamares` for the live user.
- **sudoers**: keep `SETENV` on the live user's passwordless rule so the
  installer inherits the display environment on the sudo fallback path.
- **Desktop entries**: point the guided/custom/removable installer launchers at
  the wrapper instead of calling `pkexec` directly.
- **add-calamares-desktop-icon**: fix an upstream shell syntax error
  (`): do` → `); do`) that aborted the helper.

### Notes
- v0.4.3 is a release revision of the 0.4.2 userland with the installer fix
  applied to both architectures. `os-release` reports 0.4.2. The amd64 image is
  rebuilt from the 0.4.2 source; the arm64 image is the 0.4.2 build with the
  same installer fix.

## [0.4.2] - 2026-12-08

### Fixed
- **Tor Browser**: resolve the latest stable Tor Browser release dynamically at
  build time (with fallback) instead of a hardcoded version that can disappear
  from dist.torproject.org; verify download/extraction and fail gracefully with
  a clear log message.
- **Tor Browser launcher**: robust `torbrowser` wrapper finds the real
  `start-tor-browser` location, runs it from its own directory, and reports a
  clear error when the bundle is missing.
- **Tor service**: enable `tor` by default so Tor/Onion/proxychains tooling works
  out of the box in live/installed sessions (AnonSurf still controls transparent
  routing explicitly).
- **Tor Browser desktop entry**: use a safe icon/category set and startup
  notification.

## [0.4.1] - 2026-12-06

### Added
- **arm64 (aarch64) build support** for the Debian/live-build image.
  - `debian/auto/config` selects arch-specific bootloaders/kernel flavour via
    `OPENBRUMA_ARCH` (`amd64` default, `arm64` supported).
  - `debian/build.sh` accepts `ARCH=amd64|arm64` and names/logs output per arch.
  - Arch-specific package list for x86-only microcode (`intel-microcode`,
    `amd64-microcode`); common firmware/packages remain shared.
  - Tor Browser bundling selects the correct upstream tarball for the target
    arch (`x86_64`/`aarch64`) when available.
  - AnonSurf (Parrot amd64 packages) is installed only on amd64 and skipped
    gracefully on other architectures.
  - Build/install docs updated for amd64 + arm64.

## [0.4.0] - 2026-11-26

### Added
- **OpenBruma Case Capsule** — the headline feature: a first-class, rootless,
  encrypted investigation workspace with a tamper-evident chain of custody.
  - `bruma` CLI: `case new/open/close/status/list/seal/verify/export`,
    `shell`, `run`, `note`, `evidence add`.
  - `gocryptfs` encrypted vaults under `~/.local/share/bruma` (encrypted
    archive fallback when `gocryptfs` is unavailable; plaintext workdirs are
    wiped on close/seal).
  - SQLite case database (`cases`, `events`, `artifacts`, `notes`, `tool_runs`,
    `seals`) with `event_hash = SHA256(canonical_json(event) + previous_hash)`.
  - Opt-in logged case terminal with case-aware tool wrappers, command/exit/
    duration/cwd capture and `script(1)` transcripts. Normal terminals are not
    instrumented.
  - Sealed bundles with `case.json`, `timeline.json`, `artifacts.json`,
    `tool_runs.json`, `notes.json`, self-contained `report.html`,
    `SHA256SUMS`, optional GPG signature, encrypted archive, and vault unmount.
  - `case verify` detects event deletion/reordering/modification and artifact
    or checksum changes.
  - GTK front-end (`Case Capsule` in Applications → System), panel launcher,
    passphrase handling that never stores or exports the secret.
  - Docs: `docs/CASE_CAPSULE.md` with schema, chain math, CLI and limitations.
  - Acceptance tests in `case-capsule/tests/run_tests.sh`.

### Changed
- Version, `os-release` and Calamares branding updated to 0.4.0.
- Package set adds `gocryptfs`, `age`, `sqlite3`, `fuse3`, `zstd`, `gnupg`.

## [0.3.0] - 2026-11-24

### Added
- **OpenBruma theme collection** generated with WinterGateIC's UmbraForge:
  8 branded 4K wallpapers (Neo-Noir, Electric Blue, Violet Forge, Ember,
  Cyber-Lime, Crimson Gate, Ghost Protocol, Aurora), matching login and GRUB art.
- **Three live (animated) wallpapers** — Aurora Drift, Data Rain and Ember
  Pulse — rendered with the official OpenBruma logo and dimmed so the desktop
  stays readable. They are opt-in (Application menu → System); the default is
  the static neon wallpaper, which is the most reliable option on virtual
  machines and older GPUs.
- **Neon desktop**: picom compositor with a per-theme window glow, gradient
  panel with accent line and active-window underline, and five switchable
  presets (Neo-Noir, Synthwave, Crimson, Cyber-Lime, Ghost) in *OpenBruma
  Themes*.
- **Official brand artwork**: the OpenBruma logo is the menu button and About
  icon; the WIC shield is used for the WIC Apps category and every WIC app
  entry.
- **Custom OpenBruma application menu** replacing Whisker: fully themed GTK
  launcher with Favorites, OSINT & Investigation, OPSEC, WIC Apps and standard
  categories, live search, keyboard navigation and a toggle-on-second-click
  behaviour.
- **Three installer modes**: Guided (erase disk), Custom (manual) and a new
  USB / Virtual Machine guided mode with explicit target selection.
- **OSINT & Investigation menu**: Maigret, Holehe, Blackbird, Sherlock, h8mail,
  Social Analyzer, Toutatis, Instaloader, waymore and SploitScan, installed in
  an isolated `/opt/osint` Python environment with CLI wrappers.
- **OPSEC menu**: AnonSurf (CLI and Qt GUI, Parrot packages), bundled Tor
  Browser, Tor/Nyx, OnionShare, Proxychains, KeePassXC, BleachBit, MAT2,
  MAC Changer and secure-delete.
- **Python toolchain**: python3, pip, venv and pipx.
- **Network**: NetworkManager manages all interfaces, Wi-Fi powersave tuned,
  radios unblocked at login, Blueman applet, firmware for Intel/Realtek/
  Atheros/Broadcom.
- **Virtual machine support**: open-vm-tools, spice-vdagent and qemu-guest-agent.
- **Root account** `root` / `openbruma`; live account lockout now also removes
  its polkit rule.
- **Extra account creation** through Users and Groups after install.

### Changed
- Top bar redesigned Kali-style: branded menu, pinned Firefox/Terminal/Files,
  divider lines, icon-only window list, tray, clock and session menu.
- Desktop icons are hidden by default so the live wallpaper is unobstructed;
  launchers live in the menu and on the top bar.
- Qt applications render dark (`QT_STYLE_OVERRIDE=Adwaita-Dark`).

### Fixed
- Removed Debian logo/title from the boot splash.
- Fixed wallpaper application across virtual monitor names.
- Fixed missing XFCE power-manager plugin.
- Fixed missing installer entries on the live desktop.
- Fixed the guided installer failing to start (missing qml application data).
- Fixed the Arch-style bootloader paths that would produce unbootable installs.
- **Rendering stability:** the desktop runs uncomposited by default (the most
  reliable choice on VirtualBox/VMware without 3D acceleration); picom is only
  started by the explicit *Enable Neon Window Glow* toggle. The packaged picom
  autostart, which competed with the window manager and caused black/flickering
  repaints, is removed.
- **Installer branding is now enforced at launch** instead of at image-build
  time. The Debian Calamares packaging replaces `/etc/calamares` during the
  build, which made the installer fall back to stock Debian branding (and the
  unstyled black content panel). The three launchers now apply the OpenBruma
  branding, module configs and live-account cleanup immediately before opening.
- **Calamares stylesheet trimmed** so a broad `QWidget` background can no
  longer paint over embedded pages/pickers.
- **Faster boot:** boot menus auto-select after 3 s (was 5 s) and services that
  are irrelevant on this desktop (ModemManager, CUPS, Avahi, saned,
  speech-dispatcher, colord) are masked.
- **Tray icons:** added the XFCE indicator plugin so NetworkManager and Blueman
  (StatusNotifier) icons appear next to the legacy tray.
- Terminal opens with a branded ASCII/OpenBruma + WIC banner and live system
  metrics; prompt glyph fixed.
- Removed duplicate NetworkManager/Blueman autostart entries.
- Pinned apps on the bar are now three separate launchers (XFCE collapsed a
  multi-item launcher into a dropdown).
- Safe binary-asset handling in the build tooling (no CRLF corruption of PNG/TTF).

## [0.2.0] - 2026-11-23
