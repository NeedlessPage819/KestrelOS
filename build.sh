#!/usr/bin/env bash
# Kestrel OS build. Run inside the build sandbox (see README.md), never on a daily-use system.
#
#   sudo ./build.sh image          build the system container image
#   sudo ./build.sh iso            image + live ISO (try, then install)  -> out/kestrel-<ver>-<date>.iso
#   sudo ./build.sh installer-iso  image + plain installer ISO (also BIOS) -> out/kestrel-<ver>-<date>-installer.iso
#   sudo ./build.sh test-iso       image + unattended test ISO (VM only) -> out/test/autoinstall.iso
#
# All inputs are pinned in config.env; resolved digests and the package list land in out/.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
source config.env

# Every build downloads packages. Without working name lookups it would fail only after many
# minutes with pages of "Could not resolve host"; check first, also inside a container (a VPN
# on the host broke exactly that while the host itself still resolved names).
net_ok() { getent hosts mirrors.fedoraproject.org >/dev/null &&
    podman run --rm registry.fedoraproject.org/fedora:"${FEDORA_VERSION}" \
        getent hosts mirrors.fedoraproject.org >/dev/null 2>&1; }
if [[ ${1:-} =~ ^(image|iso|installer-iso|test-iso)$ ]] && ! net_ok; then
    echo "ERROR: Fedora's servers can't be reached (name lookup failed). Is a VPN on, or the internet down?" >&2
    exit 1
fi

readonly OUT=out
readonly TAG="localhost/${IMAGE_NAME}:${FEDORA_VERSION}"
readonly LIVE_TAG="localhost/${IMAGE_NAME}-live:${FEDORA_VERSION}"

die() { echo "ERROR: $*" >&2; exit 1; }

build_image() {
    # The Nvidia driver must be built for exactly the base image's kernel. Universal Blue's
    # "main-44" tag of the driver image moves to a new kernel before the base image does
    # (2026-11-29: driver for a newer kernel, base still on 7.3.4), so use the per-kernel tag.
    podman pull -q "$BASE_IMAGE:$FEDORA_VERSION" >/dev/null
    local kernel
    kernel=$(podman run --rm "$BASE_IMAGE:$FEDORA_VERSION" rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel | head -1)
    [[ -n $kernel ]] || die "could not read the base image's kernel version"
    AKMODS_NVIDIA_TAG="main-${FEDORA_VERSION}-${kernel}"
    echo "base image kernel $kernel, Nvidia driver image $AKMODS_NVIDIA_IMAGE:$AKMODS_NVIDIA_TAG"
    podman build \
        --pull=newer \
        --build-arg FEDORA_VERSION="$FEDORA_VERSION" \
        --build-arg BASE_IMAGE="$BASE_IMAGE" \
        --build-arg AKMODS_NVIDIA_IMAGE="$AKMODS_NVIDIA_IMAGE" \
        --build-arg AKMODS_NVIDIA_TAG="$AKMODS_NVIDIA_TAG" \
        --build-arg OS_NAME="$OS_NAME" \
        --build-arg IMAGE_NAME="$IMAGE_NAME" \
        --build-arg UPDATE_SOURCE="$UPDATE_SOURCE" \
        --build-arg WHITESUR_ICONS_REPO="$WHITESUR_ICONS_REPO" \
        --build-arg WHITESUR_ICONS_TAG="$WHITESUR_ICONS_TAG" \
        --build-arg WHITESUR_ICONS_COMMIT="$WHITESUR_ICONS_COMMIT" \
        --tag "$TAG" \
        image/
    write_manifest
}

# Records exactly what went into this build, so it can be reproduced and compared.
write_manifest() {
    mkdir -p "$OUT"
    {
        echo "built:   $(date -u +%FT%TZ)"
        echo "git:     $(git rev-parse HEAD 2>/dev/null || echo unknown)$(git diff --quiet 2>/dev/null || echo ' (dirty)')"
        echo "image:   $TAG $(podman image inspect --format '{{.Digest}}' "$TAG")"
        local ref
        for ref in "$BASE_IMAGE:$FEDORA_VERSION" "$AKMODS_NVIDIA_IMAGE:$AKMODS_NVIDIA_TAG"; do
            echo "input:   $ref $(podman image inspect --format '{{.Digest}}' "$ref")"
        done
        echo "input:   $WHITESUR_ICONS_REPO $WHITESUR_ICONS_TAG $WHITESUR_ICONS_COMMIT"
    } >"$OUT/manifest.txt"
    podman run --rm "$TAG" rpm -qa --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' | sort >"$OUT/packages.txt"
}

# $1: bootc-image-builder config, $2: output directory, $3: ISO file name
build_iso() {
    local config=$1 dest=$2 name=$3
    mkdir -p "$dest"
    podman run --rm --privileged \
        --pull=newer \
        --security-opt label=type:unconfined_t \
        -v "$PWD/$config:/config.toml:ro" \
        -v "$PWD/$dest:/output" \
        -v /var/lib/containers/storage:/var/lib/containers/storage \
        "$BIB_IMAGE" \
        --type anaconda-iso \
        --rootfs btrfs \
        "$TAG"
    mv "$dest/bootiso/install.iso" "$dest/$name"
    rm -rf "$dest/bootiso"
}

# Live ISO (DECISIONS.md D22): a live image built on top of the Kestrel image, packed by
# iso/live/build-iso.sh together with the plain image as the installer's payload.
# $1: ISO file name
build_live_iso() {
    local name=$1 payload=$OUT/live/payload
    podman build         --build-arg BASE_IMAGE="$TAG"         --build-arg FEDORA_VERSION="$FEDORA_VERSION"         --tag "$LIVE_TAG"         image/live/
    rm -rf "$payload" && mkdir -p "$OUT/live"
    # zstd layers keep the ISO small (smaller than gzip); bootc and the installer read them.
    podman push --compression-format zstd --force-compression "$TAG" "oci:$payload"
    podman run --rm         --cap-add sys_admin --security-opt label=disable         --mount type=image,source="$LIVE_TAG",dst=/rootfs         -v "$PWD/$payload:/oci:ro"         -v "$PWD/iso/live:/src:ro"         -v "$PWD/$OUT:/output"         -e ISO_LABEL="Kestrel-${FEDORA_VERSION}" -e ISO_NAME="$name" -e OS_NAME="$OS_NAME"         "registry.fedoraproject.org/fedora:${FEDORA_VERSION}"         bash /src/build-iso.sh
    rm -rf "$payload"
}

[[ $EUID -eq 0 ]] || die "run as root: bootc-image-builder needs rootful podman"
# Hand build results back to the invoking user, so tests can run without root.
trap '[[ -n ${SUDO_UID:-} && -d $OUT ]] && chown -R "$SUDO_UID:$SUDO_GID" "$OUT"' EXIT

case "${1:-}" in
    image)
        build_image ;;
    iso)
        build_image
        build_live_iso "${IMAGE_NAME}-${FEDORA_VERSION}-$(date +%Y%m%d).iso" ;;
    installer-iso)
        build_image
        build_iso iso/release.toml "$OUT" "${IMAGE_NAME}-${FEDORA_VERSION}-$(date +%Y%m%d)-installer.iso" ;;
    test-iso)
        build_image
        build_iso test/autoinstall.toml "$OUT/test" autoinstall.iso ;;
    *)
        sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
        exit 2 ;;
esac
