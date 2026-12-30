#!/bin/sh
# Builds onii-lilac-shell in an alpine:edge container (CI only). Mounted source at /w; output in /w/out/<arch>.
set -eu
# Use reviewed dependency names, never execute a moving remote APKBUILD as root.
deps=$(sh /w/packaging/alpine-edge/read-dependencies.sh /w/packaging/alpine-edge/makedepends.txt)
echo "Reviewed Alpine plasma-mobile makedepends: $deps"
# Resolve the SDK and all build dependencies in one edge repository transaction.
# shellcheck disable=SC2086
apk add --no-cache alpine-sdk cmake $deps >/dev/null
test "$(git -c safe.directory=/w -C /w rev-parse HEAD)" = "${SOURCE_SHA:?SOURCE_SHA required}"
if [ "${RAINBOW_WORKSPACE:-false}" = true ]; then
    . /w/packaging/alpine-edge/install-rainbow-workspace.sh
    install_rainbow_workspace build
    export _rainbow_workspace=ON _rainbow_package_version="$RAINBOW_PACKAGE_VERSION"
    # Exercise the same typed QVariant transport used by the existing Folio QML menu.
    cmake -S /w/tests/folio-context-menu/native -B /tmp/folio-management-identity -G Ninja
    cmake --build /tmp/folio-management-identity
    /tmp/folio-management-identity/folio-management-identity-probe
fi
work=/root/lilac; rm -rf "$work"; mkdir -p "$work"; cp /w/packaging/alpine-edge/APKBUILD "$work/"
printf '%s\n' "$deps" > "$work/makedepends.generated"
abuild-keygen -a -n >/dev/null
key=$(find /root -name '*.rsa' | head -1); cp "$key.pub" /etc/apk/keys/
export REPODEST=/root/packages _srcroot=/w _pkgrel="${PKGREL:-0}"
(cd "$work" && abuild -F -d)
arch=$(apk --print-arch)
mkdir -p "/w/out/$arch"
cp /root/packages/*/"$arch"/*.apk "/w/out/$arch/"
cp "$key.pub" "/w/out/$arch/"
git -c safe.directory=/w -C /w rev-parse HEAD > "/w/out/$arch/source-revision.txt"
apk info -vv | LC_ALL=C sort > "/w/out/$arch/build-packages.txt"
ls -l "/w/out/$arch"
