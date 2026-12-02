# Fedora 45 Plasma Mobile packaging


## Lilac 6.8.4 candidate

Stage Fedora 45 Plasma Mobile 6.8.4-1 with the spec, Fedora wallpaper
and look-and-feel patches, and the upstream archive and signature
from the same Fedora source revision. The source manifest records
SHA-512 `c533492e57e12b087e5f295cd079d0163a36580335ab8c2799b9714926de90a217b7c2abbefcda2c0e8b547c29764f1bceb19099d33a6a7a29a81b8ef6c5bfd8`
for `plasma-mobile-6.8.4.tar.xz`.

Apply [the 6.8.4 spec delta](plasma-mobile-6.8.4.spec.patch) with
`patch --fuzz=0 -p1` and stage [the downstream source patch](plasma-mobile-6.8.1-mytop.patch)
under the filename the spec references. For the lock integration,
apply [the lock spec delta](plasma-mobile-6.8.4-lock.spec.patch) after
the base spec delta and stage its three named source patches.

The RPM installs the separate **Lilac (Preview)** entry, which calls
`/usr/bin/mytop-session --native-lilac`. Use it with the matching 6.8.4
Workspace preview and the Lavender session packages. Lilac names the
Linux mobile interface. Both spec deltas applied with zero fuzz and
the resulting spec installs and owns the Lilac entry. The Fedora and
Mytop source patches also replayed with zero fuzz on a fresh archive.
The resulting lock interface matched Carabiner's version 2 definition.
RPM build and greeter verification remain pending.

## Earlier 6.8.1 packaging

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
