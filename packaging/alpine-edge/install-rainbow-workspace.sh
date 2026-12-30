#!/bin/sh
# Install the exact Rainbow package dependency selected by the native build.
# Published releases use the durable, already-signed package snapshot. The source-qualification job retains its native receipt.
install_rainbow_workspace() {
    case "${RAINBOW_WORKSPACE_MODE:-qualification}" in
        qualification)
            receipt=/w/rainbow/qualification-receipt.txt
            grep -qx PASS "$receipt"
            ;;
        published)
            receipt=/w/rainbow/published-workspace.txt
            ;;
        *) echo "Unknown Rainbow Workspace package mode" >&2; return 1 ;;
    esac
    test "$(sed -n 's/^source_sha=//p' "$receipt")" = "${RAINBOW_SOURCE_SHA:?Exact shared source required}"
    arch=$(apk --print-arch)
    test "$(sed -n 's/^arch=//p' "$receipt")" = "$arch"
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
