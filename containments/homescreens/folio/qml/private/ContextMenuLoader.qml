// SPDX-FileCopyrightText: 2023 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import QtQuick.Window
import QtQuick.Layouts

import org.kde.plasma.components 3.0 as PC3
import org.kde.kirigami as Kirigami

Loader {
    id: root
    active: false

    property list<Kirigami.Action> actions

    // the FolioApplication this menu is for (app-only menus); null for folder menus
    property QtObject application: null
    // native management entries, snapshotted when the menu opens and cleared when it closes
    property var managementActions: []
    // show only the management entries (locked layout press-and-hold)
    property bool managementOnly: false

    function snapshotManagement() {
        root.managementActions = root.application ? root.application.managementActions() : [];
    }

    function open() {
        root.managementOnly = false;
        root.snapshotManagement();
        root.active = true;
        root.item.open();
    }

    // opens only when the shared library offers a real management action; returns whether it opened
    function openManagementOnly() {
        root.snapshotManagement();
        if (root.managementActions.length === 0) {
            return false;
        }
        root.managementOnly = true;
        root.active = true;
        root.item.open();
        return true;
    }

    function close() {
        if (root.item) {
            root.item.close();
        }
    }

    sourceComponent: PC3.Menu {
        id: menu
        title: "Context Menu"
        closePolicy: PC3.Menu.CloseOnReleaseOutside | PC3.Menu.CloseOnEscape

        Repeater {
            model: root.managementOnly ? [] : root.actions
            delegate: PC3.MenuItem {
                icon.name: modelData.icon.name
                text: modelData.text
                enabled: modelData.enabled
                onClicked: modelData.triggered()
            }
        }

        PC3.MenuSeparator {
            visible: !root.managementOnly && root.actions.length > 0 && root.managementActions.length > 0
        }

        Repeater {
            model: root.managementActions
            delegate: PC3.MenuItem {
                icon.name: modelData.icon
                text: modelData.text
                onClicked: {
                    if (root.application) root.application.openManagement(modelData.action, modelData.identity);
                }
            }
        }

        onClosed: {
            root.managementActions = [];
            root.managementOnly = false;
            root.active = false;
        }
    }
}
