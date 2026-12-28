#!/bin/sh
set -eu
root=$(CDPATH='' cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
read_manifest() { sh "$root/read-dependencies.sh" "$1"; }
test "$(read_manifest "$root/makedepends.txt" | wc -w | tr -d ' ')" -eq 34
printf '# comment\n\nqt6-qtbase-dev\nsamurai\n' > "$tmp/valid"
test "$(read_manifest "$tmp/valid")" = 'qt6-qtbase-dev samurai'
for bad in '--allow-untrusted' './package.apk' 'samurai qt6-qtbase-dev' '$(touch pretend)' 'samurai; touch pretend' 'samurai*'; do
    printf '%s\n' "$bad" > "$tmp/bad"
    if read_manifest "$tmp/bad" >/dev/null 2>&1; then
        echo "accepted invalid dependency name" >&2
        exit 1
    fi
done
printf 'samurai\nsamurai\n' > "$tmp/duplicate"
! read_manifest "$tmp/duplicate" >/dev/null 2>&1
printf '# empty\n' > "$tmp/empty"
! read_manifest "$tmp/empty" >/dev/null 2>&1
echo 'dependency manifest tests passed'
