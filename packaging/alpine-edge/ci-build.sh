#!/bin/sh
# Builds onii-lilac-shell in an alpine:edge container (CI only). Mounted source at /w; output in /w/out/<arch>.
set -eu
apk add --no-cache alpine-sdk curl cmake samurai >/dev/null
# Build dependencies: exactly what Alpine builds its own plasma-mobile 6.8.4 with.
curl -fsSL -o /tmp/aports-plasma-mobile.APKBUILD \
    https://gitlab.alpinelinux.org/alpine/aports/-/raw/master/community/plasma-mobile/APKBUILD
deps=$( (cd /tmp && . ./aports-plasma-mobile.APKBUILD && set +u; echo "${makedepends:-} ${depends_dev:-}") )
echo "makedepends from Alpine's plasma-mobile: $deps"
work=/root/lilac; rm -rf "$work"; mkdir -p "$work"; cp /w/packaging/alpine-edge/APKBUILD "$work/"
echo "$deps" > "$work/makedepends.generated"
# shellcheck disable=SC2086
apk add --no-cache $deps >/dev/null
abuild-keygen -a -n >/dev/null
key=$(find /root -name '*.rsa' | head -1); cp "$key.pub" /etc/apk/keys/
export REPODEST=/root/packages _srcroot=/w _pkgrel="${PKGREL:-0}"
(cd "$work" && abuild -F -d)
arch=$(apk --print-arch)
mkdir -p "/w/out/$arch"
cp /root/packages/*/"$arch"/*.apk "/w/out/$arch/"
cp "$key.pub" "/w/out/$arch/"
git -C /w rev-parse HEAD > "/w/out/$arch/source-revision.txt" 2>/dev/null || echo "${GITHUB_SHA:-unknown}" > "/w/out/$arch/source-revision.txt"
ls -l "/w/out/$arch"
