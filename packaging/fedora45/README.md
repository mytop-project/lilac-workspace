# Archived Fedora 45 Plasma Mobile overlays

**Historical source only.** These Fedora overlays predate the separately named
Lilac shell and shared Rainbow libraries. They retain stock Plasma Mobile package
names and the old KWin dependency, rather than current side-by-side isolation and
Carabiner. Do not use them to replace a stock desktop or package the current Lilac
release. Current packaging is in [Alpine edge](../alpine-edge/); a future Fedora
port must follow the current separate namespace and compositor contracts. The
original overlay documentation and exact patch files are retained below for
historical reference, not as a qualified release.

---

# Fedora 45 Plasma Mobile packaging

This patch set uses the Fedora 45
[Plasma Mobile 6.8.1-1 source RPM](https://kojipkgs.fedoraproject.org/packages/plasma-mobile/6.8.1/1.fc45/src/plasma-mobile-6.8.1-1.fc45.src.rpm).
Its SHA-256 is
`989fffa65480c6725f46639505bafe68e5c5ca15df17fde078c1853be207813a`.

1. Verify the checksum and extract the RPM into a staging directory with
   `rpm2cpio plasma-mobile-6.8.1-1.fc45.src.rpm | cpio -id`.
2. Apply [the spec delta](plasma-mobile.spec.patch) in the staging
   directory with `patch --fuzz=0 -p1 < /path/to/plasma-mobile.spec.patch`.
3. Put [the Mytop source patch](plasma-mobile-6.8.1-mytop.patch) beside the
   original RPM sources. Keep the KDE archive, signature and Fedora
   patches from the source RPM. The spec applies the Mytop patch after
   Fedora's patches.

The spec retains the Fedora package names and uses release
`1.mytop.1.fc45`. Pair it with the
[patched Fedora 45 Plasma Workspace package set](https://github.com/mytop-project/plasma-workspace/tree/packaging/fedora45/packaging/fedora45)
for Mytop task switching and logout. The specs preserve Fedora's KWin
package dependencies. The native Mytop session starts the Mytop compositor
and Plasma Shell.

The source patch carries commits `c3c878e`, `34092c7`, `90f626e` and `95e412b`
from the 6.6.7 port. The source patch and spec delta reapplied with zero
fuzz and reproduced the staged 6.8.1 source tree
`4036f4c5def97d0b6839f10eabcbac874c25a690` and spec. Package builds
and runtime verification remain pending.
