# Kestrel instead of Fedora wherever it shows (DECISIONS.md D38). The About page, the computer
# name and the boot entries are done in 40-desktop.sh and by kestrel-boot-entry / -disk-name.
source /tmp/build/lib.sh

# Firefox: "About Firefox" said "Mozilla Firefox for Fedora". (Start page: our prefs file.)
ini=/usr/lib64/firefox/distribution/distribution.ini
if [[ -f $ini ]]; then
    sed -i 's/^about=.*/about=Mozilla Firefox for Kestrel OS/' "$ini"
fi
[[ -f /usr/lib64/firefox/browser/defaults/preferences/kestrel-default-prefs.js ]] || die "Kestrel's Firefox settings missing"

# Fedora's wallpapers only fill the wallpaper picker; Kestrel's is the default everywhere.
# Removed only if nothing uses them as a default (else this stops the build to be looked at).
# "wallpapers/Fedora" stays: it is a link to Default (= Kestrel), and the lock screen's default
# setting (kde-settings' kscreenlockerrc) finds its picture through it.
fedora_walls=(/usr/share/wallpapers/F44 /usr/share/backgrounds/f44 /usr/share/backgrounds/fedora-workstation)
users=$(grep -rlE "wallpapers/F44|backgrounds/(f44|fedora-workstation)" \
    /etc /usr/share/plasma /usr/share/kde-settings /usr/share/plymouth 2>/dev/null || true)
[[ -z $users ]] || die "Fedora wallpapers are still used by: $users"
rm -rf "${fedora_walls[@]}"
[[ $(readlink /usr/share/wallpapers/Default) == Kestrel ]] || die "default wallpaper is not Kestrel's"
[[ -f /usr/share/wallpapers/Fedora/contents/images/5120x2880.jxl ]] || die "wallpapers/Fedora no longer leads to Kestrel's wallpaper"

# The system logo icon names point at Kestrel's logo in the Kestrel icon theme (kestrel_icons.py).
[[ -f /usr/share/icons/Kestrel/apps/kestrel/distributor-logo.svg ]] || die "Kestrel system logo icons missing"

# fastfetch shows Kestrel's bird instead of Fedora's logo (D40, /etc/xdg/fastfetch/config.jsonc).
[[ -s /usr/share/kestrel/fastfetch/logo.txt && -s /etc/xdg/fastfetch/config.jsonc ]] || die "Kestrel's fastfetch config missing"
command -v fastfetch >/dev/null || die "fastfetch missing"
fastfetch --pipe true --logo none -s os 2>&1 | grep -q "Kestrel OS" || die "fastfetch does not show Kestrel OS"

