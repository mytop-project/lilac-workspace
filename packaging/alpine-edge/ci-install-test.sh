#!/bin/sh
# Installs onii-lilac-shell beside stock Plasma Mobile in a clean alpine:edge container and runs the name guard.
set -eu
arch=$(apk --print-arch); dir=/w/out/$arch
cp "$dir"/*.rsa.pub /etc/apk/keys/
apk add --no-cache plasma-mobile >/dev/null
if [ "${RAINBOW_WORKSPACE:-false}" = true ]; then
    . /w/packaging/alpine-edge/install-rainbow-workspace.sh
    install_rainbow_workspace runtime
fi
apk add --no-cache "$dir"/onii-lilac-shell-[0-9]*.apk
apk info -vv | LC_ALL=C sort > "$dir/install-packages.txt"
echo "--- installed: $(apk info -e onii-lilac-shell plasma-mobile | tr '\n' ' ')"
# Stock Plasma Mobile's files are untouched: apk would refuse a file owned by another package, and this lists ours.
apk info -L onii-lilac-shell | sed -n '2,$p' | sed '/^\s*$/d' > /tmp/ours.txt
grep -v -e '^usr/lib/lilac/' -e '^usr/share/dbus-1/system-services/com.oniimediaworks.lilac.' -e '^usr/share/dbus-1/system.d/com.oniimediaworks.lilac.' -e '^usr/share/polkit-1/actions/com.oniimediaworks.lilac.' /tmp/ours.txt && { echo "files outside /usr/lib/lilac" >&2; exit 1; } || true
echo "files in onii-lilac-shell: $(wc -l < /tmp/ours.txt)"
apk verify plasma-mobile >/dev/null 2>&1 && echo "stock plasma-mobile verifies" || apk audit --system 2>/dev/null | head -20
sh /w/packaging/alpine-edge/check-names.sh /usr/lib/lilac /
if [ "${RAINBOW_WORKSPACE:-false}" = true ]; then
    apk add --no-cache binutils >/dev/null
    plugin=$(find /usr/lib/lilac -type f -name '*com.oniimediaworks.lilac.homescreen.folio.so')
    test -f "$plugin"
    readelf -d "$plugin" | grep 'NEEDED.*librainbow-workspace.so.1'
    # The installed native Folio plugin must use the shared exact ATL application identity/open API.
    nm -D --undefined-only "$plugin" | grep -E 'RainbowWorkSpace.*resolveAndroidApplicationIdentity'
    nm -D --undefined-only "$plugin" | grep -E 'RainbowWorkSpace.*openAndroidApplicationInfo'
    if readelf -d "$plugin" | grep -q 'NEEDED.*libkworkspace6'; then
        echo 'Folio incorrectly links stock libkworkspace6' >&2
        exit 1
    fi
    apk info -R onii-lilac-shell | grep -Fx "onii-rainbow-workspace=$RAINBOW_PACKAGE_VERSION"
    printf 'rainbow_source=%s\nrainbow_package=%s\nfolio_plugin=%s\n' "$RAINBOW_SOURCE_SHA" "$RAINBOW_PACKAGE_VERSION" "$plugin" > "$dir/rainbow-workspace.txt"
fi
printf '%s\n' "${ALPINE_IMAGE:?ALPINE_IMAGE required}" > "$dir/alpine-image-id.txt"
