# Folio drawer palette fixture

Run from the repository root on a development system with Qt 6 QuickTest, Ki18n
and the normal Lilac runtime QML modules (Kirigami, Plasma Components,
QtQuick.Effects and Qt5Compat.GraphicalEffects). This standalone fixture loads
the actual production header and category control; only the Folio page state is
synthetic. It exercises rendering, light/dark native palette roles, selection,
keyboard and pointer navigation, search routing/reset, and both orientations.
It is not a whole-shell or device test.

```sh
cmake -S tests/folio-drawer-palette -B /tmp/lilac-drawer-build
cmake --build /tmp/lilac-drawer-build
for theme in light dark; do
    h="$(mktemp -d)"
    mkdir -p "$h/.config"
    case "$theme" in
        light) scheme=BreezeLight ;;
        dark) scheme=BreezeDark ;;
    esac
    cp "/usr/share/color-schemes/$scheme.colors" "$h/.config/kdeglobals"
    HOME="$h" XDG_CONFIG_HOME="$h/.config" QT_QPA_PLATFORM=offscreen \
        QT_QUICK_BACKEND=software QT_QUICK_CONTROLS_STYLE=org.kde.desktop \
        LILAC_PALETTE_EXPECT="$theme" /tmp/lilac-drawer-build/drawer_palette
done
```
