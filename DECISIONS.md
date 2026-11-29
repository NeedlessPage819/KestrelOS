# Decisions

Every important decision is listed here: **what**, **why**, and **what we accept in return**.
New entries go at the end.

---

## D1 – Working name "Kestrel OS"

**What:** For now the system is called *Kestrel OS* (a kestrel is a small, fast falcon).
**Why:** We need a name for files and menus. It is set in only one place
(`config.env`) and can be changed at any time.

---

## D2 – Base: Fedora Kinoite (Atomic Desktop) via Universal Blue

**What:** We build on **Fedora Kinoite**. This is the official Fedora with KDE Plasma,
as an "atomic" system. As a starting point we use the `kinoite-main` image from
**Universal Blue**. It is the same Fedora, but it already has multimedia codecs and
ready-signed Nvidia drivers. Bazzite and Aurora are built on it too.

**Why, in simple terms:**

| Requirement | Why Fedora Atomic fits |
|---|---|
| Updates must not break anything | An update is prepared fully in the background and only becomes active at the next restart. If something goes wrong, you just pick the previous version in the boot menu (**rollback built in**, no extra tool). |
| Secure Boot / anti-cheat | Fedora starts with a boot loader signed by Microsoft. So Secure Boot can stay **on**. The kernel and the boot process stay standard. |
| Current drivers | Fedora ships new kernels and Mesa versions (AMD/Intel graphics) within a few weeks. Debian/Ubuntu LTS are often a year behind here. |
| Reproducible build | The whole system is built like a container from one file (`image/Containerfile`). The same inputs give the same system. |
| Widely used and maintained | Fedora is maintained by Red Hat and a large community. Gaming distros like Bazzite prove that exactly this stack works for games. |

**Rejected alternatives:**
- *Arch Linux + archiso:* Newest packages, but Secure Boot does not work directly, and you would
  have to build rollback yourself (Btrfs + Snapper). With a rolling release the risk is higher
  that an update disrupts daily use.
- *Ubuntu/Debian + live-build:* Stable, but graphics drivers and Mesa are often too old for gaming.
  There is no built-in rollback here either.
- *openSUSE Tumbleweed:* Has snapshots and Secure Boot, but is less common for gaming software and
  Nvidia packages.

**What we accept in return:** In daily use you install programs as **Flatpak**
(through "Discover"), not with `dnf`. For normal users this is actually easier.

---

## D3 – Fedora version: 44 (not the brand-new 45)

**What:** The default is Fedora 44 (setting `FEDORA_VERSION` in `config.env`).
**Why:** Fedora 45 has only just come out. Under our rule "daily use comes first"
we take the version that has proven itself for months. Fedora 44 still gets updates until about
mid-2027. As soon as 45 has run for a few weeks without big bugs, we switch. To do that you
only change one number.

---

## D4 – Desktop: KDE Plasma 6 in macOS style

**What:** KDE Plasma 6 (Wayland) with its own layout:
- **Top bar:** start menu button on the left, app menu (global menu), icons and clock on the right.
- **Dock:** floating and centered at the bottom. It gets out of the way of windows and holds the
  Launchpad button, favorite apps and the trash.
- **Blur** (frosted glass effect) and smooth animations. Windows minimize with the
  "Magic Lamp" effect (like the Genie effect).
- **Window buttons on the left** (close, minimize, maximize), like on a Mac.
- **Font:** *Inter* (very easy to read, similar to SF Pro) and *JetBrains Mono* for code.
- **Spotlight:** KRunner opens with **Meta+Space** (Meta = the Windows key, same as
  Cmd on a Mac). KRunner finds apps and files, does math and converts units.
- **Gestures:** Plasma has touchpad gestures built in (swipe with 4 fingers: overview and
  switching workspaces). Tap to click is on.

**Why KDE and not GNOME:** GNOME needs *extensions* for a dock and blur. These often break with
GNOME updates, and that goes against "updates must not break anything".
In Plasma, dock, blur, global menu and Spotlight are **built in**.

**Deliberately not done:** We do not copy Apple graphics, logos or icons.
We take the *feel*, not the trademark.

---

## D5 – Graphics drivers: automatic, based on hardware

**What:**
- **AMD and Intel:** The drivers are in the kernel and in Mesa and work right away. There is
  nothing to set up. This is also true for your Acer (AMD Radeon).
- **Nvidia (GTX 16xx / RTX 20xx and newer):** The official Nvidia driver ("nvidia-open") is
  included in the system, but *switched off* at first. On the first start the service
  `kestrel-gpu-setup` checks whether a matching Nvidia card is present. Only then does it switch
  the driver on and restart once.
- **Older Nvidia cards (GTX 10xx and older):** They keep the free "nouveau" driver.
  The new Nvidia driver no longer supports them.

**Why:** One single ISO for all computers, without anyone having to choose anything. On computers
without Nvidia the Nvidia driver stays fully off and cannot cause problems.

**Secure Boot with Nvidia:** The Nvidia driver is signed with the Universal Blue key.
If Secure Boot is on, you have to confirm this key once. After the restart a
blue screen ("MOK") appears, password: `universalblue`. This only affects Nvidia computers.

**Fix (2026-11-28, real PC with GTX 1660 Ti):** after installing, the desktop stayed black with
only a mouse pointer at every start. The setup step tried to switch on three Nvidia sleep
services that current drivers (6xx) no longer have (the kernel module handles sleep itself
now). That command failed and stopped the whole step before the driver was switched on, so the
card stayed on nouveau (the black screen from D25), and because the step never finished, the
same happened at every start. Now the step only switches on services that exist, reports a
failed step instead of stopping halfway, and the VM test runs the Nvidia path with a
simulated card (`KESTREL_GPU_SETUP_TEST=1`), which the VM without Nvidia never did before.

---

## D6 – Gaming software

**Built into the system (RPM):** Steam, Wine, Winetricks, Lutris, GameMode, MangoHud, Gamescope.
**On the first start with internet (Flatpak):** Heroic (Epic/GOG, for example for Rocket League),
Bottles, ProtonUp-Qt.

**Why this split:** Steam and Wine belong in the system because they are closely tied to drivers
and 32-bit libraries. This way Wine also works without internet (we need that
for the test). Heroic, Bottles and ProtonUp-Qt are published as Flatpak by their makers.
That is where they are most up to date.

**Performance settings that do not disturb daily use:**
- `ntsync`: A kernel module that lets Wine and Proton sync Windows programs faster.
  It is only used while a game is running.
- `split_lock_mitigate = 0`: Stops some games from being slowed down artificially.
- **GameMode** switches the CPU to full power only *while a game runs*. After that it
  goes back to power-saving mode, which is good for the battery.

**Deliberately NOT done:** No custom gaming kernel, no changed boot parameters, no
disabled security features. This costs a few percent FPS at most. In return,
Secure Boot, anti-cheat compatibility and battery life stay untouched (see D7).

---

## D7 – Anti-cheat and Secure Boot

**What:** Standard Fedora kernel (signed), standard boot loader (shim + GRUB), no
kernel patches, no special boot parameters for gaming.
**Why:** Rocket League (Easy Anti-Cheat) already runs under Proton. If Epic one day
allows Fortnite on Linux, it will very likely require an unchanged system that supports
Secure Boot. We will already have that.

---

## D8 – Everyday programs as Flatpak

LibreOffice and VLC come from Flathub on the first start with internet.
Firefox, the file manager (Dolphin), printing (CUPS), Wi-Fi, Bluetooth and power management are
built into the system. Flathub is the only app source, so Discover does not show apps twice.
**Why:** Flatpaks get updates directly from their makers. They run separately from the system, so
they cannot damage the base system.

---

## D9 – Installer ISO instead of a live system (for now)

**What:** The ISO is an **installer** (Anaconda, the program Fedora also uses).
There is no "try without installing" for now.
**Why:** For atomic systems this is the official, stable way (the tool
`bootc-image-builder` from Fedora/Red Hat). We will look at a live ISO later as an improvement.

---

## D10 – Build and test only in the sandbox

**What:** Building and testing happen only in a **WSL2 Fedora environment** on your
Windows PC. Inside it runs a **QEMU/KVM VM** with Secure Boot. Your Windows stays untouched.
**Why:** WSL2 is made by Microsoft, cleanly separated, and can be removed again with one command.
Fedora in WSL has exactly the tools the target system also uses (podman, bootc).

---

## D11 – One simple command for updates: `kestrel`

**What:** In the terminal there is the command `kestrel`:
- `kestrel update`: downloads the new system and updates all apps. The new system takes effect
  from the next restart. The old one is kept as an emergency version.
- `kestrel rollback`: use the previous version again at the next start.
- `kestrel status`: shows which versions are installed.

Updates also work with a mouse click in **Discover** (the KDE app store).

**Why:** The real tools (`bootc`, `flatpak`) are confusing for beginners.
One command with German messages is easier.

**Update (D36):** updates now come over the internet: the signed Kestrel image on GitHub's
container registry. Installed computers fetch it in the background; `kestrel update` and
Discover do it right away.

---

## D12 – Our own design instead of third-party themes

**What:**
- **Wallpaper:** our own vector graphic (color gradient with soft waves), light and dark.
  Plasma automatically picks the variant that matches the light or dark color scheme. The same
  picture appears on the lock screen.
- **Accent color:** a calm blue-violet (`#5B6CF0`) that matches the background.
- **Base:** KDE's standard design "Breeze", only adjusted.

**Why:** Ready-made "macOS themes" from the internet often copy Apple graphics (legally risky)
and tend to break with Plasma updates. Breeze is maintained by KDE itself and stays stable
through updates. We only adjust colors, font and layout.

---

## D13 – Setup on first start with the "Plasma Setup" assistant

**What:** The installer now only asks which disk to install to.
On the first start a KDE assistant then greets you. There you choose language, keyboard
and Wi-Fi and create your user account.
**Why:** This feels like the setup assistant on a Mac: install first, then
set things up in peace. Fedora KDE 44 does it the same way. So we use the official,
maintained way.

---

## D14 – Small fixes so system services run without errors

- `systemd-remount-fs` no longer starts on atomic systems. There it tries to remount the
  read-only system area, and that always fails. This error only affects a message,
  not a function.
- `mcelog` (reports CPU hardware errors) now only runs on real hardware. In VMs there is
  nothing to report, and there the service only stops with an error.
- The computer name is `kestrel` by default instead of `fedora`.

**Why:** A clean system shows no red error messages. The automatic test checks
that no system service fails.

---

## D15 – A tidier macOS feel (design round 2)

At first look the desktop still felt like "KDE with a dock". Changed:

- **Window buttons as colored "traffic lights"** (red, yellow, green; symbols appear on hover),
  a slim light title bar, rounded top corners, a soft shadow. This is **our own
  window design** ("Aurorae" theme, created by `image/artwork/aurorae.py`; replaced by our own
  window frame plugin in D26).
  *Why our own:* Ready-made solutions like "Klassy" are compiled programs that must match the exact
  Plasma version. There are no packages for Fedora 44, and a Plasma update could
  break the window frames. Aurorae designs are only graphics that KWin draws itself.
  Updates cannot damage them.
- **Dock:** bigger icons and only apps that are always installed (Files, Firefox, Steam,
  Discover, Terminal, Settings). No more empty placeholders. The Launchpad button shows an
  app grid.
- **Top bar:** slimmer, with our own simple logo (a bird gliding) and the date in the style
  „Di. 17. Nov.“ (Tue 17 Nov)
- **No KDE welcome window** on the first login. The assistant (D13) already handles the setup.
  Turning it off with a setting was not enough in the test, so the package
  `plasma-welcome` is removed completely. Nothing else depends on it.

## D16 – Design round 3: dock and top bar like glass

Next to macOS the dock still looked busy. Changed:

- **Our own Plasma design "Kestrel"** (created by `image/artwork/plasma_theme.py`). It only replaces
  the background of the dock and top bar and the marker for running apps. Everything else still
  comes from Breeze, so it stays stable through Plasma updates.
- **Dock:** see-through like frosted glass, strongly rounded corners, the icons fill the dock.
  On real hardware the background behind it is blurred. The test VM lacks the
  3D acceleration for that, so there it is only see-through.
- **Running apps** get a small line under the icon instead of a blue box.
- **Top bar:** flat and also see-through.
- The colors come from the color scheme, so in dark mode everything turns dark automatically.
- **Window shadow fixed:** Light gaps in the shadow were visible at the window corners.

## D17 – Icons in macOS style (WhiteSur)

The Breeze icons looked mixed up in the dock: flat folders, round logos, dark squares.
On a Mac all app icons have the same rounded square shape. So Kestrel uses the
free icon set **WhiteSur** (license GPL-3.0). Decided with you.

- It is not included in Fedora and is fetched from GitHub during the build.
- **Security:** The version is pinned to `2026-09-10`, and the build checks the
  exact state (commit `73d8040`). If anything differs, the build stops. The install
  script only runs in a separate build container, not in the finished system.
- **Updates:** A new version only comes when we deliberately enter it in `config.env`.
- The alternative would have been Papirus from Fedora: reviewed and consistent, but flat and not
  macOS-like.
- **Trash and Launchpad in the dock:** Plasma deliberately shows widgets in panels as plain
  outline icons. In the big dock the trash did not match the colorful app icons that way. A
  small icon set of our own, "Kestrel", takes everything from WhiteSur and only swaps the trash
  for the colored glass version. The Launchpad button uses the colored app grid.
- **Icons at the top right (volume, network and so on):** WhiteSur draws these small
  one-color icons in a fixed light gray that Plasma cannot recolor. On the light top bar
  they were hard to see. For these, Kestrel uses the very similar one-color icons from Breeze.
  They follow the color scheme: dark on light, light in dark mode. The colorful
  app icons stay WhiteSur.

## D18 – Animations and gestures

- **Windows** zoom in and out smoothly when they open and close, like on a Mac. **Minimize**
  pulls the window into the dock with the "Magic Lamp" effect. **Maximize** is animated.
- **Touchpad:** Plasma uses **four** fingers: up for the window overview, sideways to
  switch workspaces. The Mac uses three. Plasma has no setting for this, and
  rebuilding KWin for it would be exactly the kind of change that breaks with updates. So four.
- The test VM has no 3D acceleration, so all effects are off there. Whether everything
  feels smooth is therefore on the test list for the laptop.

## D19 – Our own dock with magnification ("Kestrel Dock")

On a Mac the icons in the dock get bigger when the mouse moves over them. Plasma's own dock
cannot do that. So Kestrel has its own dock widget. Decided with you.

- **How it is built:** pure QML (Plasma's interface language), no compiled code. It only uses
  Plasma's official building blocks for the list of apps. Compiled add-ons like Latte Dock
  break with Plasma updates because they must match the exact version. QML does not have
  this problem.
- **Why updates do not break it:** Plasma updates only come through the Kestrel image. Every
  image goes through the automatic VM test, and that test checks that the dock loads without errors.
  If an update breaks the dock, the test fails before the update reaches your laptop.
- **The dock holds everything:** Launchpad, pinned and running apps, divider, trash.
  So everything grows together, like on a Mac.
- **Room for the magnification:** The dock is invisibly taller and wider than the visible
  frosted glass. The icons and the app name grow into this empty margin. Clicks there go
  normally to the window or desktop behind it.
- **Frosted glass:** The dock draws its glass itself so it can grow with the icons.
  At rest it sits exactly where Plasma blurs the background. Only the edges that
  briefly appear during magnification are see-through, but not blurred.
- **Side effect:** The dock gets out of the way of windows. Because Plasma counts the invisible
  margin too, it already moves away when a window reaches to about 100 pixels above the bottom edge of the screen.
- **Launchpad:** The bird icon at the top left and the Launchpad icon in the dock both open the
  full-screen app grid.
- **Small extras:** app name above the magnified icon, bouncing when an app starts, a dot under
  running apps, a right-click menu (New Window, Keep in Dock, Quit), dragging files onto the
  trash.
- **Not in yet:** window preview on hover and reordering icons by dragging.
- All sizes (icon size, magnification, margins) are in one place in
  `image/artwork/plasma_theme.py` and apply to the design, widget and layout together.

## D20 – Dark mode

The automatic test now also switches to dark mode and takes a screenshot. This
revealed three bugs, which are now fixed:

- **Window frames stayed light.** Our own window design cannot switch its colors
  by itself. So there is a dark variant ("KestrelDark"): dark title bar, light
  text, a thin light border, like macOS in dark mode.
- **Icons were dark on dark** (in apps and at the top right). Plasma only recolors one-color icons
  if the icon set explicitly allows it. WhiteSur and our Kestrel set did not have
  this setting. Now they do.
- **Switching in one step:** There are two global designs, **"Kestrel"** (light) and
  **„Kestrel Dunkel“** (Kestrel Dark). They are in the system settings under „Globales Design“
  (Global Theme) and in the quick settings. One click switches colors, window frames and wallpaper
  together. The setting „Automatisch“ (Automatic: light during the day, dark in the evening) also uses these two.
- If you only pick a dark color scheme under „Farben“ (Colors), you get dark apps and icons, but
  light window frames. That is what the global design is for.

## D21 – Our own boot screen

When you turn it on, Kestrel shows a black screen with the white Kestrel bird in the middle and a
thin progress bar below it instead of the Fedora logo, like the Apple logo when a
Mac starts.

- Built with Plymouth, Fedora's boot screen program, and its "two-step" module, which is
  already in the system. No new package is added.
- The password prompt for encrypted disks still uses Fedora's graphics.
- Kernel messages during boot are hidden (`rhgb quiet`). If you want to see them, press Esc
  during boot.
- The boot menu (GRUB) stays hidden, as in Fedora. It only appears after a
  failed start or if you hold Shift while turning the computer on. The Mac does not
  have one either.
- Secure Boot stays untouched: only pictures and settings change, no signed
  boot programs.

## D22 – Live USB stick: try first, then install

The ISO now starts a complete Kestrel OS directly from the USB stick, without changing anything on the
disk. If you want to keep it, click **„Kestrel OS installieren“** (Install Kestrel OS) in the dock.
Decided with you.

- **Boot menu of the USB stick** in the Kestrel design: dark background, white bird and name,
  German entries („Kestrel OS starten“, „… (einfache Grafik)“ for difficult graphics cards,
  „USB-Stick prüfen …“, „Firmware-Einstellungen“). It starts by itself after 10 seconds.
  All text in the menu is drawn as a picture: with Secure Boot the boot program does not load
  font files for security reasons, and its built-in font does not know umlauts.
  This way the menu looks the same with and without Secure Boot.
- **Live system:** logs in automatically as "liveuser". Graphics card setup,
  Flatpak downloads and automatic updates are off in the live system, so nothing happens in the
  background. Changes in the live system are gone after a restart.
- **Installer:** Fedora's installer (Anaconda) with Kestrel colors and logo. It only asks for
  disk, language and keyboard. As before, the setup assistant creates the user account
  on the first start (D13). It installs the Kestrel image that is on the stick, so it
  does not need internet.
- **How it is built:** A separate live image based on the Kestrel image gets the parts
  for the live start and the installer. These parts do not end up in the installed system. The
  build recipe for the ISO comes from Titanoboa by Universal Blue (free license Apache-2.0),
  copied and adjusted, instead of running the outside tool.
- **Secure Boot:** The ISO uses the signed boot programs from the system itself. The test
  also starts it with Secure Boot enforced.
- **Limits:** The live ISO only starts in UEFI mode (all current laptops; in
  VirtualBox and VMware "EFI" must be switched on). For old BIOS computers there is still the
  plain installer ISO (`build.sh installer-iso`). The USB stick needs at least 16 GB.

## D23 – Lock screen, login screen and setup in Mac style

The lock screen now looks like on a Mac: the date and a big clock at the top, and at the bottom the
round user picture, the name and a rounded password field with an arrow button. A wrong
password makes the field shake briefly. While nobody is typing, it only shows „Zum Entsperren eine
Taste drücken“ (Press a key to unlock); when you type, the wallpaper is blurred.

- **Settings:** Systemeinstellungen → Bildschirmsperre → „Erscheinungsbild einrichten …“ (System Settings → Screen Locking → Configure Appearance).
  - Clock: big, small or off. Font weight from thin to bold. 12 or 24 hours, seconds.
  - Date: on or off, long („Mittwoch, 18. November“), short or as numbers.
  - Background: wallpaper, blurred picture or a color. Blur strength
    and darkening can be set.
  - Widgets: music and video controls („Wiedergabe“, Playback), battery, keyboard layout, a custom
    message (for example „Gefunden? Bitte melden unter …“, "Found this? Please report to …"). Optionally only after a key press.
  - User: picture (normal or big), name, buttons for sleep and switching users.
- **How it is built:** Only the look is new. The unlock logic (password, fingerprint,
  sleep) stays Plasma's. If a file is broken, Plasma shows its own
  simple fallback lock screen, so you can always get back in. The image build checks that
  Plasma updates have not changed anything basic, otherwise the build stops.
- **Login screen** and **setup assistant** now show the Kestrel wallpaper
  instead of the Fedora picture.
- **Dark mode in the setup assistant:** Fedora changed the switch so that it turns on
  Fedora's own design. Then the new user would have gotten neither the Kestrel dock nor the
  Kestrel design. Now the matching Kestrel design (light or dark) is set automatically at the
  first login. A later choice of your own stays untouched.
- **Installer:** The note „Senden Sie uns Feedback“ (Send us feedback) with a QR code to Fedora's forum is gone, because
  Kestrel OS is not Fedora.

## D24 – Kestrel from login to desktop

The last KDE and Fedora traces between logging in and the desktop are gone.

- **Start screen after login:** instead of KDE's black "Plasma 30th Anniversary Edition"
  screen, Kestrel shows the softly blurred wallpaper (light or dark, matching the colour
  scheme), the white Kestrel mark and a thin progress bar, then fades into the desktop. The
  login screen shows the same wallpaper, so nothing jumps.
- **Setup wizard:** the welcome page says "Willkommen bei Kestrel OS" (Welcome to Kestrel OS)
  instead of "Plasma Desktop", with the Kestrel mark instead of the Plasma logo. The last page
  shows a Kestrel app-icon tile instead of KDE's dragon mascots. The welcome text is built into
  the program, so the name is changed in its translation files. English keeps KDE's original
  wording, because English is the program's own language and has no translation file.
- **Login screen:** now uses dark colours: white text on a softly darkened wallpaper, like the
  Mac. With light colours Plasma brightened the wallpaper to a washed-out pastel. The layout
  itself is built into Plasma's login program and stays as it is. A choice made later in System
  Settings > Login Screen is kept.
- **Checks:** the image build stops if Plasma Setup's last page or translations change shape,
  so an update can't silently bring the old look back.

## D25 – Live USB stick on Nvidia graphics

**Problem:** On a PC with a GTX 1660 Ti the live session stayed black with only a mouse
cursor. In the live session the official Nvidia driver is off (it is only switched on when
installing, D5), so the card got the free "nouveau" driver, which often can't run Plasma on
GTX 16xx and newer cards.

**What:** The live stick no longer uses nouveau at all.
- On GTX 16xx / RTX 20xx and newer, the official driver (nvidia-open) is loaded before the
  desktop starts. With Secure Boot on, this can't work in the live session, because the
  driver's signing key is only enrolled during installation (D5). Then the next point applies.
- Otherwise the picture comes straight from the firmware ("simpledrm"). It is slower (the
  processor draws everything), but it works on every card.
- Intel and AMD graphics are not affected.
- The installed system is unchanged: it picks the driver itself at the first start (D5).

**What we accept:** On older Nvidia cards, and on new ones with Secure Boot on, the live
session is slower than the installed system will be. That's fine for trying it out.

## D26 – Real rounded window corners, and a steady dock

Two problems found on a real PC:

**1. The dock shifted sideways the whole time.** To keep its glass tight, the dock measured
the panel around it and adjusted its own width to the result. On some screens (125 % scaling
in the test) the panel answers a moment late or rounds by a pixel, so the dock kept resizing
itself and never stopped. Now a measurement is only used when two of them, two seconds
apart, agree, and after the first minute it stays fixed. Tested in the VM at 125 %: the dock
no longer moves, at rest or magnified.

**2. The rounded corners were fake.** The Aurorae theme (D15) could only draw rounded shapes
on the title bar; the window content below stayed square. Aurorae has no setting for real
corners. KWin can round windows itself, cutting the application's content too, but only for
window frames that are programs and ask for it.

**What:** Kestrel now has its own small window frame program ("Kestrel", in
`image/decoration/`, about 450 lines of C++). It asks KWin for rounded corners (10 px), so every
window is cut round at all four corners, content included. It also draws:
- the title bar and the centred title,
- the traffic lights, sharp at any scaling, with the symbols on hover like the Mac,
- a soft two-layer shadow, and a hairline outline (dark on light windows, light on dark ones).

Light or dark follows the colour scheme by itself, so one frame serves "Kestrel" and "Kestrel
Dark". Maximized windows and windows snapped to a screen edge get square corners.

**Why our own and not "Klassy" or a rounded-corners add-on:** those are larger third-party
programs. Ours is small and uses only KDE's official interface for window frames.

**Updates:** a compiled frame must match the Plasma version exactly. It is built during the
image build against the very KDE libraries of that image. The build checks the versions match,
and the automatic VM test checks that KWin really loaded it (otherwise KWin would quietly fall
back to Breeze). So a Plasma update can't break it on users' computers; at worst the build stops.

## D27 – Feedback from the 4K TV test: dock settings, clock, scaling, terminal, .exe files

Tested on a PC with a 4K TV. What was wrong and what changed:

- **Everything was tiny.** Plasma picks the scale from the screen's pixel density, and a big
  TV looks like a low-density screen, so it stayed at 100 %. Now, once per screen and only
  while it is still at 100 %, a screen 3200 pixels wide or more gets 200 % if it is TV-sized
  (wider than 70 cm) and 150 % otherwise (`/usr/libexec/kestrel/auto-scale`). A scale you set
  yourself is never touched again.
- **The clock was even smaller than the rest.** Plasma's clock converts its fixed font size
  with the screen's physical density (unlike the rest of Plasma). The top bar now has its own
  small "Kestrel Clock" widget: "Do. 19. Nov.  19:40" in exactly the menus' font size; a click
  opens Plasma's calendar.
- **Dock settings.** New page in System Settings > Appearance & Style > Dock, also reachable
  with right-click > "Dock-Einstellungen …" on the Launchpad or Trash icon:
  - size (32–72 px), magnification on/off and strength, dots under open apps;
  - when it hides: "only for full-screen apps" (new default, like the Mac), "when a window
    touches it" (the old behaviour, which hid it as soon as an app was used), "always hide
    automatically", or "never, windows may go underneath".

  Changes apply at once. The panel theme leaves room for the largest size and magnification,
  so the dock's panel is taller than the visible glass. *What we accept:* with "only for
  full-screen apps", maximized windows end a bit above the glass (the room for magnified icons).
- **Window top corners were not really round.** KWin cuts only the window content round;
  the title bar belongs to the window frame, which now draws its top corners with the same
  radius.
- **Terminal.** A clean design of our own, not a Mac copy, in two versions: "Kestrel Light" (a
  light "paper" terminal, designed with a Fable 5.2 agent) and "Kestrel Dark" (calm dark grey).
  Konsole switches between them by itself when Plasma changes between light and dark mode.
  The background is the title bar colour of each mode, so title bar and terminal are one
  surface. JetBrains Mono with room around the text, no toolbars and no scroll bar, tabs only
  when there are several. The prompt is short: the folder in bold, the git branch in grey
  inside a project, and "›", which turns red after a failed command.
- **.exe files asked which app to use.** Fedora's Wine launcher claims no file types. Windows
  programs (.exe, .msi, .lnk) now open with Wine by double click. Steam games keep using Proton.

## D28 – Kestrel's own icons, WhiteSur as a choice

**What:** Kestrel now has its own icon set and uses it by default. It stays close to WhiteSur's
look (D17), but in Kestrel's colours and with the Kestrel bird where it fits:
- app icons on rounded tiles with depth: Files, Terminal, Settings, Store, Launchpad, Text
  Editor, Images, Calculator, Screenshot, Music, Videos, Archiver, and "Install Kestrel OS" on
  the live stick (its own icon name, so the generic "install software" icon stays WhiteSur's);
- the trash (empty and full);
- light Kestrel-blue folders with the kind of folder pressed into the front;
- file pages, coloured by type for PDF, archives, audio, video and Windows programs.

All drawings come from one script (`image/artwork/kestrel_icons.py`), so they share one style
and can be changed together. Everything not drawn yet (most third-party apps) still comes from
WhiteSur, which the Kestrel icons build on. At very small sizes (16 and 22 px: sidebars, menus,
file lists) WhiteSur's simple line versions are used, as in macOS. Plasma takes any size the
chosen theme has before it looks at the themes it builds on, so the build links these small
versions into the Kestrel theme itself (`40-desktop.sh`). Firefox, Steam and other brand icons stay as their makers drew them.

**Choosing:** System Settings > Colours & Themes > Icons offers "Kestrel" (default) and
"WhiteSur". Both carry the same fixes (full-colour trash in the dock, readable one-colour icons
in the top bar). The plain WhiteSur entries are hidden there, because they would lose those fixes.

## D29 – Wine: 32-bit programs, built-in .NET/HTML engines, WebView2 on request

**32-bit Windows programs:** they crashed at their first instruction (most installers are
32-bit, so this hit many programs). Fedora 44's Wine keeps its Windows DLLs under
`/usr/lib*/wine-wow64`, which Fedora's SELinux policy does not know, so they get the plain
library type. Wine has to patch the code of these DLLs when it loads them. On a classic install
the user's own rights allow that. On the image's composefs root the kernel also checks the
rights of whoever mounted it (the boot process), and those don't allow it. A small policy
module (`build/configure/45-wine.sh`) gives these files the type Fedora uses for Wine
everywhere else (`textrel_shlib_t`). The VM test now also runs a 32-bit program; the earlier
test used only a 64-bit one, which is why this went unnoticed.

**wine-mono and wine-gecko** are now in the image. The build skips weak dependencies, so Wine
came without them and asked to download them the first time a Windows program ran.

**WebView2** (Microsoft's web view that some Windows apps use for their windows or sign-in):
`kestrel webview2` downloads Microsoft's installer from Microsoft and installs it into the
user's Wine setup, with the two Wine settings from winetricks' `webview2` step (Fedora's
winetricks is older than that step). It is not in the image: Microsoft's installer fetches the
current runtime itself, and only users who need it should get its ~1.3 GB.

Tested in the VM with `test/webview2test.c`: the runtime installs, starts, loads the page and
runs JavaScript, but **the window stays white**. Wine cannot yet show what WebView2 draws in its
separate process; tried with Wine's X11 and Wayland drivers, Windows 7 and 10 mode and the usual
Chromium flags (`--disable-gpu`, `--disable-gpu-compositing`, `--disable-direct-composition`).
Others report the same, and Microsoft does not support WebView2 on Wine. So for now WebView2
helps apps that only need it to be present, or use it in the background; apps that show their
main window through it stay blank. To check again on real graphics hardware and with newer Wine
versions.

## D31 – Acer Aspire Lite 15 (AL15-45P): black screen fixed; per-model fixes

**The laptop Kestrel is built for** stayed on a black screen with every Linux (Kestrel, Fedora,
openSUSE, Debian and Linux Mint all report the same). Found with logs the live stick writes to
its own KESTRELLOG partition (D30) and the kernel's stack dumps:

- The firmware sends charger events. On each one, the AMD graphics driver takes its
  power-management lock and then asks the firmware whether the charger is in (`_PSR`).
- On this model `_PSR` also sets the processor's power limits through AMD's `ALIB` routine,
  which stalls, and every answer triggers the next charger event (5,000 in 10 minutes).
- The lock is never released, and the display server (`kwin_wayland`) waits on it forever.

**Fix:** `kestrel-quirks`, a small step in the initramfs that runs before any driver loads and
applies fixes only to models it knows (by the firmware's product name). On the AL15-45P it
detaches Linux's charger driver (built into the kernel) from the charger before the AMD driver
loads. Nobody asks `_PSR` any more; battery level and charging state still show (they come
from the battery). Nothing else is changed, so panel self refresh, adaptive backlight, USB-C
and the airplane key keep working.

**The real fix belongs in the AMD driver** (ask `_PSR` before taking the lock); a report for the
drm/amd tracker is drafted in out/. Once it is fixed upstream, the Kestrel workaround goes.

**Live session space:** the live system keeps every change in RAM (`/run`), which was only 20%
of RAM; Steam, the Flathub catalogue and Wine set-ups ran out of room. `kestrel-live-space`
raises it to 60% (memory is only used for what is written).

## D32 – Kestrel Launchpad

KDE's Application Dashboard (dark overlay, categories on the left) gave way to Kestrel's own
Launchpad, built like the one on the Mac:

- all apps in one alphabetical grid (7 × 5 on a wide screen), no categories, names under the
  icons, over the **blurred desktop**;
- a **search field** at the top: typing filters at once (names and words that start with the
  text first); Enter opens the first hit, which is highlighted;
- **pages**: swipe, scroll, arrow keys or the dots at the bottom;
- opens with a short fade-and-settle animation; Esc first clears the search, then closes; a
  click on empty space closes too.

The bird in the top bar and the Launchpad icon in the dock open it (it provides Plasma's
"launcher menu", the same hook the dock uses). It is pure QML on Plasma's own launcher
components: the app list (RootModel's "All Applications", which follows newly installed apps
and Flatpaks) and the full-screen blurred window (DashboardWindow). Both belong to Plasma's
kicker components, so a Plasma update that changes them shows in the VM test
("Kestrel Launchpad loads without errors").

**The bird opens the Kestrel menu**, like the Apple menu: About Kestrel OS, System Settings…,
App Store…, Sleep, Restart…, Shut Down…, Lock Screen, Log Out. Restart, Shut Down and Log Out
show Plasma's confirmation screen. (KDE's dashboard had these built in; the Launchpad, like the
Mac's, does not.) The Launchpad opens from the dock icon and the Meta key.

**Logout screen readable again:** Kestrel's Plasma theme (top bar and dock glass) lacked
`"X-Plasma-API": "5.0"` in its metadata, so Plasma treated it as outdated, and the confirmation
screen for Restart and Shut Down drew its names and buttons almost invisible. The theme
generator (`image/artwork/plasma_theme.py`) now writes the key and Breeze's `plasmarc`.

**Pages:** scrolling turns exactly one page per gesture: mouse wheel down or a two-finger swipe
goes to the next page; the list no longer scrolls by itself (it only shifted a little, while the
dot already showed the next page), and a touchpad's momentum does not skip pages. The list also
moves with the dots (it needs to be told where the current page
sits on screen; without that only the page number changed).

**Update (real hardware):** on the Acer AL15-45P (AMD graphics), `kestrel webview2` installed
WebView2 in the live session and a real WebView2 app **worked and drew its contents**. The white
window in the VM was down to the VM's missing graphics card. Remaining issue: a white border
around that app's window. Apps that draw their own frame leave a margin for shadow and rounded
corners that Windows makes transparent through its compositor (DWM / DirectComposition); Wine does
not do that yet, so the margin shows white. Cosmetic only.

## D33 – No grey box around the dock with maximized windows

**Problem (real hardware):** with a maximized window, a large grey box appeared around the dock and
only went away once the window was minimized. Cause: Kestrel's Plasma theme switched on Plasma's
"adaptive transparency" (copied from Breeze's `plasmarc` with the D32 logout fix). With it, panels
turn opaque as soon as a window is maximized. Kestrel's theme has no opaque panel picture, so
Plasma used Breeze's grey one, and the dock panel is much taller than its visible glass (the empty
band above the icons is where they magnify), so the whole panel became a grey box.

**Fix:** the theme switches adaptive transparency off, and its "opaque" panel picture is the same
glass as the normal one (should an opaque panel be forced in the panel settings). Top bar and
dock look the same with or without a maximized window. Checked in the VM: maximized Dolphin with
the old theme shows the grey box, with the new one only the dock glass.

**Unchanged:** the dock stays "Only for full-screen apps" (always visible, covered only by
full-screen apps; System Settings > Dock). How much room maximized windows get: D34.

## D34 – Maximized windows reach down to the dock

**Problem:** maximized windows ended about 150 px above the bottom of the screen, far above the
visible dock. Plasma reserves a panel's whole height for it, and the dock panel is taller than
its glass: the empty band above the glass is where the icons magnify. On the Mac the window ends
at the dock and the magnified icons grow over the window.

**Fix:** the dock panel itself reserves no space (Plasma's "windows go below" mode: the panel
still stays on top of normal windows, and full-screen windows cover it as before). The dock widget
adds an invisible strip at the bottom edge of its screen (a layer-shell surface, input passes
through it) that reserves exactly the height of the glass. So maximized windows end at the top
of the glass, and the magnified icons and their name labels grow over the window.

The strip also leaves a 10 px gap between the window and the glass; flush, the dock looked
glued to the window's bottom edge.

The behaviour is unchanged: always visible, only full-screen apps cover it ("Only for full-screen
apps" in System Settings > Dock: the panel in "windows go below" mode plus the dock's strip).
Docks set up before this ("none") still work and switch over when the dock settings are saved.

**Option "Let the dock float over windows"** (System Settings > Dock, off by default; not how the
Mac does it): no strip, maximized windows use the whole screen height and the dock sits on top of
them. Full-screen apps still cover the dock. The Hide choices "When a window touches the dock" and
"Always hide automatically" reserve no space anyway, so the option is greyed out with them. It
replaces the former Hide choice "Never, windows may go underneath", which did the same.

Checked in the VM: a maximized Dolphin ends 10 px above the glass, the magnified Firefox icon and
its label draw over it, a full-screen Dolphin covers the dock, and with the option on the
maximized Dolphin reaches the bottom of the screen under the dock.

## D35 – Game controllers work on the desktop

**What:** a game controller (Xbox, PlayStation, Switch, 8BitDo and others) also controls the
desktop, like a mouse and keyboard:

| Controller | Does |
|---|---|
| Left or right stick | moves the mouse pointer (the further you push, the faster) |
| Right trigger (RT/R2) / left trigger (LT/L2) | left click / right click |
| A / B | Enter / Esc (open, back, close) |
| D-pad | arrow keys |
| Start | opens the Launchpad (like the Super key) |
| Text field selected | on-screen keyboard (D39) |
| Y | space |
| LB / RB | Ctrl / Alt |

This comes from KWin itself (its "game controller" plugin since Plasma 6.6, switched off by
default in Plasma 6.8; Kestrel switches it on). Off switch: System Settings > Game Controller.
The Launchpad can now be used with arrow keys and so with the D-pad: a highlight moves over
the icons, at the edge on to the next page; Enter (A) opens, Esc (B) closes.

**Paused during games:** in games this would get in the way. Steam reads the controller in a
way KWin does not notice (KDE bug 515994), so a game would get every press twice: once as
controller and once as keyboard (B = Esc opens Rocket League's pause menu). A small Kestrel
service (`/usr/libexec/kestrel/gamepad-guard`) switches desktop control off while a game runs
(Steam games, Wine/Proton games from Heroic, Lutris or Bottles, Gamescope, common emulators)
and on again afterwards. Tested in the VM with a virtual Xbox controller (`test/tools/vpad.c`):
the stick moves the pointer over the dock, Start opens the Launchpad, the D-pad selects, A
opens the app, B closes; with a game process running the plugin is unloaded and loaded again
after it.

## D36 – Updates over the internet

**What:** installed computers get new versions of Kestrel from the internet:
- The system image is built by GitHub (`.github/workflows/image.yml`) and published on GitHub's
  container registry as `ghcr.io/needlesspage819/kestrel:latest` (free for public projects).
- Only tested versions: a version is published when I mark it as a release (git tag
  `release-…`) after the VM test passed. Once a week the newest release is rebuilt with
  Fedora's latest security fixes.
- Every image is **signed**. Installed computers accept only images with Kestrel's signature
  (`/etc/containers/policy.json`, key `/etc/pki/containers/kestrel.pub`), like Universal Blue
  does for its images. Someone who got into the registry still could not push a system onto
  your computer. The private key is a secret of the GitHub repository; it is never in git.
- Installed computers download updates in the background (the base image's automatic updates,
  policy "stage") and switch at the next restart. The previous version stays in the boot menu.
  `kestrel update` updates at once; Discover now also shows system updates.
- The installer points the new system at the online image (a step at the end of installing).
  Systems installed before this switch over with their first `kestrel update`.

**How a release is made:** run the full local build and `test/vm-test.sh`; if every check
passes, tag the commit `release-YYYYMMDD` (`-2`, `-3` for more on one day) and push the tag.
GitHub builds, publishes and signs the image in about 15 minutes.

**Checked (2026-11-27):** first release `release-20261127-2` published and signed. A Kestrel
installed in the VM from the local ISO pointed at `ghcr.io/needlesspage819/kestrel:latest`,
`bootc upgrade` downloaded only the changed layers (2.1 of 6 GB), accepted the signature, and
after a restart the VM ran the published image with the desktop, controller support and no
failed services.


## D37 – Kestrel's name everywhere, and Discover without the firmware error

Found on the Dell (GTX 1660 Ti) after the first real installation (2026-11-28):

**"About this system" showed Fedora.** The Fedora logo, the word "Kinoite" and Fedora's website
came from `/usr/lib/os-release` (`LOGO`, `VARIANT`, `HOME_URL`, ...) and from KDE's
`/etc/xdg/kcm-about-distrorc` (Fedora's logo picture). Now: the Kestrel logo (a blue app tile
with the bird, drawn by `image/artwork/kestrel_icons.py --logo`, the same picture as
`docs/icon.svg` in the README), the link to Kestrel's GitHub page, no "Kinoite", and the
computer's default name "kestrel". `ID=fedora` stays, so tools that check for Fedora still work.

**The PC's boot menu and BIOS showed "Fedora".** That is the firmware's boot entry, which the
installer creates with Fedora's name. A small step at every start (`kestrel-boot-entry.service`)
replaces the entry that starts Kestrel's own boot loader with one named "Kestrel OS", at the
same place in the boot order. Entries of other systems (Windows, other Linux installs) are not
touched. Checked in the VM: renamed, still the first entry, and the VM starts from it. Kestrel's
own boot menu (GRUB) already said "Kestrel OS 44".

**Discover showed "Failed to download metadata for lvfs: attempted previous download ...".**
The list of firmware updates (from the LVFS) was never downloaded in the background, because
fwupd's refresh timer was off. So Discover downloaded it itself at every start, from two of its
parts at the same moment, and the second one was refused. Now the system keeps the list up to
date (`fwupd-refresh.timer`, also two minutes after each start); Discover then finds a fresh list
and shows no error (checked in the VM). The empty start page on the Dell was Discover still
loading the app list from Flathub at that moment.

## D38 – No Fedora left where you see it, and HTTPS for apps built on Ubuntu

**Fedora's name and logo in the system** (after D37, a search through the finished image):
- **The system partition** was named "fedora" (Dolphin showed it). `kestrel-disk-name.service`
  renames it to "Kestrel OS" at the start. Nothing finds the partition by its name (the boot
  entry and fstab use its UUID), and a name that doesn't contain "fedora" is left alone.
- **Firefox** opened Fedora's start page, had a pinned "Fedora Project - Start Page" tile, and
  "About Firefox" said "for Fedora". Now Firefox's own start page, no pinned tile, "for Kestrel OS".
- **Wallpapers:** Fedora's wallpapers are gone from the wallpaper picker (Kestrel's was already
  the default); the build checks that nothing still uses them. The folder named "Fedora" stays:
  it is only a link to Kestrel's wallpaper, and the lock screen's default setting uses it.
- **Logo icons:** apps that ask for the system logo (`distributor-logo`, `start-here`,
  `fedora-logo-icon`) get Kestrel's logo from the Kestrel icon theme.
- **Left as is:** the three "Fedora" global themes in System Settings → Global Theme: Plasma and
  Plasma Setup need them (Plasma Setup's light/dark switch applies them; Kestrel turns that into
  Kestrel's themes on first login). `ID=fedora` and Fedora's package names stay, so software
  that checks for Fedora keeps working.

**HTTPS failed in apps that bring their own Python or OpenSSL** (for example a Nuitka or
PyInstaller app built on Ubuntu): `CERTIFICATE_VERIFY_FAILED: unable to get local issuer
certificate`. Every Linux distribution keeps the list of trusted certificates somewhere else, and
such apps only look where their build system had it, mostly `/usr/lib/ssl` (Ubuntu, Debian).
Kestrel now also offers Fedora's list there, in openSUSE's place (`/etc/ssl/ca-bundle.pem`) and
in `/usr/local/ssl` (OpenSSL built by hand), as links to the list itself, so certificates you add
yourself work there too. Checked: an HTTPS test app built with Nuitka on Ubuntu 22.04
(`test/tools/https_check.py`) failed on Kestrel and works with the links. Apps should still find
the list on their own on other systems (for example with `SSL_CERT_FILE`), but on Kestrel they
don't have to.

## D39 – On-screen keyboard with a controller, like on a console

**What:** while a game controller is connected, selecting a text field (with the pointer or,
in the Launchpad, by going up from the top row of icons) opens the on-screen keyboard. Its keys
are pressed with the pointer (stick + trigger). Without a controller nothing changes: then a
physical keyboard is used.

**Why it didn't open before:** when a text field gets the focus, KWin's input method becomes
"active", but KWin shows the keyboard by itself only after touch or pen input; controller input
counts as mouse and keyboard. The controller's X button is meant to open it, but in KWin 6.8 that
does not work yet (marked "TO-DO" in KWin's code; checked in the VM: nothing happens).

**How:** the controller service (`gamepad-guard`, D35) listens for KWin's signal that a text
field got the focus and, while a controller is connected and no game runs, asks KWin to show the
keyboard (`forceActivate`, the same call KWin's X button was meant to make). It finds controllers
in udev's device list without opening them (an opened controller would make KWin think a game
uses it). It changes no settings: KWin's own keyboard setting stays as it is.

**Launchpad:** it no longer puts the focus in its search field when it opens, else the keyboard
would cover the icons right away. Typing on a keyboard still searches at once (the window hands
the letters to the search field). Checked in the VM with the virtual controller: KWrite's text
area opens the keyboard with a controller and not without; the Launchpad opens without it, the
D-pad selects, up into the search field opens it; typing "ke" without a controller searches.

## D40 – fastfetch with Kestrel's logo; installing programs on a read-only system

**fastfetch** is part of Kestrel, with its own look (`/etc/xdg/fastfetch/config.jsonc`): the
Kestrel bird (drawn from the same shape as the logo, in the two blue and violet tones of the
icon tile) instead of Fedora's logo, Kestrel's version (`Kestrel OS 44.20261129.0`), and the real
disk: `/` is only the read-only system image on Kestrel, so fastfetch showed "42 MiB, 100 %".
`neofetch` starts fastfetch too (neofetch itself is no longer developed and no longer in
Fedora). A config in `~/.config/fastfetch/` replaces Kestrel's.

**Why `dnf install` says "read-only":** the system part (`/usr`) is one finished, signed image
(D2, D36). That is what makes updates all-or-nothing and every update undoable. `dnf install
--transient` only adds a layer in memory that is gone after the next restart. Ways to install
for good:
- apps with a window: Flatpak, in Discover (D8);
- tools that have to be part of the system: `rpm-ostree install <package>` (after a restart,
  kept through updates);
- developer tools and anything from other distributions: Distrobox or Toolbx (both included),
  a normal Linux in a container where `dnf` or `apt` work as usual;
- things everyone should have: into the Kestrel image (like fastfetch).

