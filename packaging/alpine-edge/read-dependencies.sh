#!/bin/sh
# Manifest is data, never a sourced shell fragment. No package options/expansions.
set -eu
[ "$#" -eq 1 ] && [ -r "$1" ]
LC_ALL=C awk '
    /^#/ || /^[[:space:]]*$/ { next }
    !/^[a-z0-9][a-z0-9+.-]*$/ || seen[$0]++ { invalid=1; next }
    { deps = deps (count++ ? " " : "") $0 }
    END {
        if (invalid || !count) { print "invalid package dependency manifest" > "/dev/stderr"; exit 1 }
        print deps
    }
' "$1"
