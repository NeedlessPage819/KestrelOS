<p align="center">
  <img src="docs/icon.svg" width="128" alt="Kestrel OS icon">
</p>

<h1 align="center">Kestrel OS</h1>

<p align="center">
  Linux for gaming and everyday use, with a desktop that looks and feels like a Mac.<br>
  Windows games through Steam, Proton and Wine, signed updates over the internet, and one command to undo any update.
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#features">Features</a> ·
  <a href="#gaming">Gaming</a> ·
  <a href="#updates">Updates</a> ·
  <a href="#building-from-source">Building</a> ·
  <a href="#known-limitations">Limitations</a>
</p>

---

![Kestrel OS desktop](docs/screenshots/desktop-light.png)

## What it is

Kestrel OS is a ready-made system built on Fedora Kinoite (KDE Plasma), a widely used and stable
base. Out of the box it has:

- **A Mac-like desktop**: a frosted-glass dock that magnifies under the mouse, a slim top bar, a
  **Launchpad**, the **Kestrel menu** behind the bird (like the Apple menu), traffic-light window
  buttons, real rounded window corners and its own icon set.
- **Gaming ready**: Steam, Proton, Wine, Heroic, Lutris, Bottles, GameMode, MangoHud, Gamescope.
  Secure Boot stays on, so anti-cheat games like Rocket League can run.
- **Controller on the desktop**: a stick moves the pointer, Start opens the Launchpad, A and B are
  Enter and Esc, and selecting a text field opens an on-screen keyboard. Paused automatically
  while a game runs.
- **Windows programs** open with a double click through Wine, 64- and 32-bit.
- **Updates that don't break things**: new versions come signed from the internet, are prepared in
  the background and switch at the next restart. The previous version stays in the boot menu.
- **Hardware support**: Intel and AMD graphics work right away; the Nvidia driver switches on by
  itself when a GTX 16xx / RTX card is found. Fixes for single laptop models are applied
  automatically.

Why things are done the way they are is in [DECISIONS.md](DECISIONS.md). What is checked
automatically and what still needs real hardware is in [TESTING.md](TESTING.md).

## Install

Kestrel is installed from a **live USB stick**: start the computer from the stick, try Kestrel,
and install it with **Install Kestrel OS** in the dock.

There is no ready-made download yet: the stick image is built with [Building from source](#building-from-source)
until Kestrel has passed its tests on real hardware. Already installed systems get updates over
the internet ([Updates](#updates)).

### What you need

| | |
|---|---|
| Computer | 64-bit PC with UEFI (the plain installer ISO also boots old BIOS computers) |
| Memory | 8 GB RAM or more, 16 GB recommended for the live session |
| Disk | 64 GB or more; **installing erases the chosen disk** |
| USB stick | 16 GB or more |
| Graphics | Intel, AMD, or Nvidia (GTX 16xx / RTX 20xx and newer get Nvidia's driver) |

## Quick start

1. **Start from the stick** (boot menu key of your PC, often F12) and choose **Start Kestrel OS**.
   If the picture stays black, try **Start Kestrel OS (basic graphics)**.
2. Look around in the live session, then **Install Kestrel OS** in the dock. The installer asks for
   language, keyboard and the disk.
3. When it says it's done, restart and remove the stick.
4. **Nvidia only:** on the first start the PC switches to Nvidia's driver and restarts once by
   itself. With Secure Boot on, a blue **"Perform MOK management"** screen follows: choose
   **Enroll MOK → Continue → Yes**, password `universalblue`, then **Reboot**.
5. The setup wizard asks for language, time zone, Wi-Fi and your account. Done.

<p align="center"><img src="docs/screenshots/installer.png" width="49%" alt="Installer"> <img src="docs/screenshots/setup-welcome.png" width="49%" alt="Setup wizard"></p>

## Features

### Dock and top bar

- Frosted-glass dock with magnification and name labels, a small line under running apps,
  Launchpad and trash. Maximized windows reach down to the dock; the magnified icons grow over
  the window, like on the Mac.
- Settings in **System Settings → Dock**: icon size, magnification, dots, when it hides, and
  "Let the dock float over windows".
- Slim translucent top bar with the app menu, tray and a clock as big as the menus.

<p align="center"><img src="docs/screenshots/dock-magnification.png" width="70%" alt="Dock with magnification"></p>

### Launchpad and the Kestrel menu

- **Launchpad**: all apps over the blurred desktop, in pages. Type to search, Enter opens the first
  hit. Pages turn with the mouse wheel, a two-finger swipe, the dots or the arrow keys; arrow keys
  (or a controller's D-pad) also move a selection over the icons.
- **Kestrel menu** behind the bird at the top left: About, System Settings, App Store, Sleep,
  Restart, Shut Down, Lock Screen, Log Out.
- Spotlight-like search with **Meta+Space**.

<p align="center"><img src="docs/screenshots/launchpad.png" width="49%" alt="Launchpad"> <img src="docs/screenshots/kestrel-menu.png" width="49%" alt="Kestrel menu"></p>

### Windows, light and dark

- Kestrel's own window frame: traffic-light buttons top left, soft shadows, real rounded corners
  (the window content is cut round too).
- Light and dark mode ("Kestrel" and "Kestrel Dark"), also automatic; the wallpaper and the
  terminal follow.
- Kestrel's own icon set in the style of WhiteSur (which stays selectable), the Inter font.
- Sensible scaling on 4K TVs and monitors.

<p align="center"><img src="docs/screenshots/window-light.png" width="49%" alt="Window frame"> <img src="docs/screenshots/desktop-dark.png" width="49%" alt="Dark mode"></p>

### Lock screen, login and boot

- Mac-style lock screen: large clock, round user picture, lots of styles and widgets (now playing,
  battery, keyboard layout, your own message).
- Kestrel boot screen, boot menu, login screen, setup wizard and installer.
- English by default; the installer suggests the language of your location, and every language
  Fedora supports can be chosen. Kestrel's own pages are translated into German too.

<p align="center"><img src="docs/screenshots/lock-screen.png" width="49%" alt="Lock screen"> <img src="docs/screenshots/lock-screen-variant.png" width="49%" alt="Lock screen variant"></p>

<p align="center"><img src="docs/screenshots/boot-menu.png" width="49%" alt="Boot menu"> <img src="docs/screenshots/login-screen.png" width="49%" alt="Login screen"></p>

<details>
<summary><b>More screenshots</b></summary>

| | |
|---|---|
| ![Launchpad search](docs/screenshots/launchpad-search.png) Launchpad search | ![Restart](docs/screenshots/restart-confirm.png) Restart and Shut Down ask first |
| ![Live desktop](docs/screenshots/live-desktop.png) The live USB stick, with "Install Kestrel OS" in the dock | ![Installer finished](docs/screenshots/installer-done.png) Installation finished |
| ![Setup language](docs/screenshots/setup-language.png) Setup: language, keyboard, time, Wi-Fi, account | ![Setup finished](docs/screenshots/setup-finished.png) End of the setup |
| ![Lock screen, wrong password](docs/screenshots/lock-screen-password.png) Lock screen after a wrong password | ![Boot screen](docs/screenshots/boot-screen.png) Boot screen |
| ![Start screen](docs/screenshots/start-screen.png) Start screen after logging in | |

All screenshots are from the automatic and manual tests in a VM.

</details>

## Gaming

- **Steam, Proton, Wine, Heroic, Lutris, Bottles, ProtonUp-Qt**, plus **GameMode**, **MangoHud**
  (FPS overlay) and **Gamescope**.
- **Easy Anti-Cheat** games (e.g. Rocket League) run through Proton. Secure Boot stays on and the
  kernel and boot stay standard, so nothing gets in the way of anti-cheat checks.
- **Controllers**: rules for Xbox, PlayStation and Switch controllers are preinstalled.
- **Windows programs** run through Wine, also 32-bit ones (installers, older programs), without
  extra downloads. `kestrel webview2` installs Microsoft WebView2 for programs that need it.

### Controller on the desktop

| Controller | Does |
|---|---|
| Left or right stick | moves the pointer (the further you push, the faster) |
| RT / LT | left click / right click |
| A / B | Enter / Esc |
| D-pad | arrow keys |
| Start | opens the Launchpad |
| Text field selected | the on-screen keyboard opens by itself, like on a console |
| Y | space |
| LB / RB | Ctrl / Alt |

In the Launchpad the D-pad moves over the icons; up from the top row goes to the search field
and opens the keyboard. While a game runs (Steam, Wine/Proton, Gamescope, emulators), Kestrel
pauses all this, so the game doesn't get every press twice. Off switch: **System Settings → Game Controller**.

## Updates

| | |
|---|---|
| Where from | `ghcr.io/needlesspage819/kestrel:latest`, built and signed by GitHub from tested releases |
| Signature | your computer only accepts images signed with Kestrel's key |
| When | downloaded in the background, active after the next restart; also in **Discover** |
| Undo | the previous version stays in the boot menu, or `kestrel rollback` |

In the terminal:

```bash
kestrel update     # update system and apps now (takes effect after a restart)
kestrel rollback   # go back to the previous system (takes effect after a restart)
kestrel status     # which version is running, which one is prepared
kestrel webview2   # install Microsoft WebView2 for Windows programs (Wine)
```

## Status

| Area | Status |
|---|---|
| Build, install in a VM, desktop starts | works, tested automatically on every build |
| Live USB stick: try it, then install | works in the VM, also with Secure Boot |
| Windows programs through Wine | works, 64- and 32-bit, tested automatically |
| Secure Boot | works, tested automatically (full test) |
| Updates over the internet | works: signed image on ghcr.io, an installed VM updated itself from it |
| Controller on the desktop | works in the VM with a virtual Xbox controller |
| Real hardware | live USB runs on an Acer Aspire Lite 15 (AL15-45P), a Dell with GTX 1660 Ti and an Intel laptop; installing and Rocket League online are being tested, see [TESTING.md](TESTING.md) |
| Design | round 5, still being refined |

## Building from source

Building only happens in a sandbox, never on the real system: Fedora in WSL2 on Windows (or a
Linux VM).

### Set up the sandbox (Windows)

Under "Turn Windows features on or off", switch on the **Windows Hypervisor Platform** (for the
test VM). Then in PowerShell as administrator, and restart afterwards:

```powershell
wsl --install --no-distribution
wsl --install FedoraLinux-44
```

In `C:\Users\<you>\.wslconfig` (proven with 16 GB RAM; more memory without swap made WSL freeze):

```ini
[wsl2]
nestedVirtualization=true
memory=8GB
swap=16GB

[experimental]
autoMemoryReclaim=dropCache
```

### Build

In Fedora (WSL):

```bash
git clone https://github.com/NeedlessPage819/KestrelOS ~/kestrel && cd ~/kestrel
sudo sandbox/setup.sh
sudo ./build.sh iso            # live ISO (try it, then install) in out/, UEFI only
sudo ./build.sh installer-iso  # plain installer ISO, also boots on old BIOS computers
```

The first build takes about an hour (all packages are downloaded). After that the packages come
from the cache, and design changes are in the image within minutes.

### Test

```bash
sudo ./build.sh test-iso      # ISO that installs itself without questions
test/vm-test.sh               # full test incl. Secure Boot (over an hour)
QUICK=1 test/vm-test.sh       # quick test, without the Secure Boot start
test/live-test.sh             # start the live ISO: pictures of menu, desktop, installer, Secure Boot
```

Screenshots end up in `out/test/vm/`. `test/vm-live.sh` tries design changes in the last test VM
without rebuilding (`deco`, `plasma`, `dock`, `launchpad`, `lock`, `shot`, `root`, ...).

### Release

When every check of `test/vm-test.sh` passes, tag the commit `release-YYYYMMDD` and push the tag.
GitHub builds, publishes and signs the image ([.github/workflows/image.yml](.github/workflows/image.yml));
installed computers pick it up. The signing key is the repository secret `SIGNING_SECRET`.

## Project layout

```
config.env              all versions, names and sources in one place
build.sh                builds the image and the ISOs
image/Containerfile     the system as a container image
image/build/            build steps: install/ (packages, slow, cached), configure/ (settings, fast)
image/packages/         package lists (one line = one package)
image/artwork/          wallpaper, icons, dock design and other artwork as source code
image/decoration/       the Kestrel window frame (C++, built against the image's KDE libraries)
image/dock-settings/    System Settings > Dock (C++ and QML)
image/system_files/     files copied into the system 1:1 (dock, Launchpad, clock, lock screen,
                        controller guard, per-model fixes, update signing key)
image/live/             live layer for the USB stick (live start, installer, logs)
iso/live/               builds the live ISO and the Kestrel boot menu
.github/workflows/      builds and signs the online image for updates
test/                   VM tests, live tests, virtual controller, WebView2 test
sandbox/                sets up the build environment, watchdog for long builds
docs/                   the icon and the screenshots
```

## Known limitations

- **No download yet**: the stick image has to be built (see above) until real-hardware tests are done.
- **Nvidia with Secure Boot**: the Nvidia driver's key has to be confirmed once on the blue MOK
  screen after the first start. In the live session on Nvidia cards with Secure Boot on, the
  picture comes from the firmware: it works, but slower than the installed system.
- **Windows programs with their own window frame** (some WebView2 apps) may show a white border:
  Wine can't make that margin transparent yet.
- **Controller on the desktop** pauses only for the game launchers Kestrel knows (Steam, Wine/Proton,
  Gamescope, common emulators); other native games may get double input. Turn it off in
  System Settings → Game Controller if that happens.
- **Old Nvidia cards** (GTX 10xx and older) keep the free nouveau driver, which is slower and may not
  run every game.

## Credits

| Part | Source | License |
|---|---|---|
| Base system | Fedora Kinoite via Universal Blue (`ghcr.io/ublue-os/kinoite-main`) | various free licenses |
| Nvidia drivers | Universal Blue akmods, from Nvidia | proprietary (freely redistributable) |
| Steam | RPM Fusion | proprietary (freely redistributable) |
| Icons | [WhiteSur](https://github.com/vinceliuice/WhiteSur-icon-theme), pinned to one version | GPL-3.0 |
| Live ISO build steps | adapted from [Titanoboa](https://github.com/ublue-os/titanoboa) (Universal Blue) | Apache-2.0 |
| Lock screen | based on Plasma's lock screen (unlocking logic unchanged) | GPL-2.0-or-later |
| Controller support | KWin's game controller plugin (KDE) | GPL-2.0-or-later |

The exact versions of each build are in `out/manifest.txt` and `out/packages.txt`.

macOS is a trademark of Apple Inc. Rocket League is a trademark of Psyonix. Kestrel OS is a
community project and isn't made by or affiliated with Apple, Psyonix, Fedora, KDE or Universal Blue.
