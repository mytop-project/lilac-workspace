#!/bin/sh
# Source this helper only in the native same-run Rainbow qualification lane.
# No provider is installed or advertised in the ordinary stock-only build.
install_rainbow_workspace() {
    receipt=/w/rainbow/qualification-receipt.txt
    test "$(sed -n 's/^source_sha=//p' "$receipt")" = "${RAINBOW_SOURCE_SHA:?Exact shared source required}"
    arch=$(apk --print-arch)
    test "$(sed -n 's/^arch=//p' "$receipt")" = "$arch"
    grep -qx PASS "$receipt"
    RAINBOW_PACKAGE_VERSION=$(sed -n 's/^package_version=//p' "$receipt")
    test -n "$RAINBOW_PACKAGE_VERSION"
    rainbow_dir=/w/rainbow/repo/onii/$arch
    cp /w/rainbow/signing-key/*.rsa.pub /etc/apk/keys/
    runtime="$rainbow_dir/onii-rainbow-workspace-$RAINBOW_PACKAGE_VERSION.apk"
    if [ "$1" = build ]; then
        apk add --no-cache "$runtime" "$rainbow_dir/onii-rainbow-workspace-dev-$RAINBOW_PACKAGE_VERSION.apk"
    else
        apk add --no-cache "$runtime"
    fi
}
