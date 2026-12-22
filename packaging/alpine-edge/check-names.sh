#!/bin/sh
# Lilac name guard for Alpine (tracker #1012 section 10, the Alpine form of carabiner's
# packaging/check-kde-name-overlap.sh): fails when a QML module URI, a Plasma/KPackage plugin id, a plugin file name
# or a SONAME in our package is also shipped by Alpine's stock KDE packages. Our plugins are all MODULE libraries
# loaded by URI or id, so exported C++ symbols are not compared here.
# Usage: check-names.sh OUR_ROOT STOCK_ROOT   (STOCK_ROOT: a directory with the stock packages' files, usually /)
set -eu
ours=$1; stock=$2
tmp=$(mktemp -d)
names() { # $1 root, $2 output
    root=$1
    {
        find "$root" -name qmldir -type f -exec sed -n 's/^module \([^ ]*\).*/qml:\1/p' {} +
        find "$root" -name metadata.json -type f -exec sh -c 'for f; do tr -d "\n" < "$f" | grep -o "\"Id\": *\"[^\"]*\"" | sed "s/.*\"\\([^\"]*\\)\"$/id:\\1/"; done' sh {} +
        find "$root" -path '*/plugins/*' -name '*.so' -type f -exec basename {} \; | sed 's/^/plugin:/'
        find "$root" -name '*.so.*' -type f | while read -r so; do
            n=$(readelf -d "$so" 2>/dev/null | sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p'); [ -n "$n" ] && echo "soname:$n"
        done
    } | sort -u > "$2"
}
names "$ours" "$tmp/ours"
# Stock side: only the files of Alpine's KDE packages, not the whole system.
: > "$tmp/stock-files"
for p in plasma-mobile plasma-workspace plasma-desktop libplasma plasma-nano; do
    apk info -L "$p" 2>/dev/null | sed -n '2,$p' | sed "s|^|$stock/|" >> "$tmp/stock-files" || true
done
mkdir -p "$tmp/stockroot"
while read -r f; do [ -f "$f" ] && { d="$tmp/stockroot/$(dirname "${f#"$stock"/}")"; mkdir -p "$d"; cp "$f" "$d/" 2>/dev/null || true; }; done < "$tmp/stock-files"
names "$tmp/stockroot" "$tmp/stock"
echo "names in our package: $(wc -l < "$tmp/ours"); in stock KDE packages: $(wc -l < "$tmp/stock")"
overlap=$(comm -12 "$tmp/ours" "$tmp/stock")
if [ -n "$overlap" ]; then
    echo "names shared with stock KDE packages:" >&2; echo "$overlap" >&2; exit 1
fi
echo "no shared names"
