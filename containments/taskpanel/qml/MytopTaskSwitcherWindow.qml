// SPDX-FileCopyrightText: 2026 Mytop contributors
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell
import org.kde.taskmanager as TaskManager

Window {
    id: root

    visible: false
    title: i18n("Open Windows")
    color: Kirigami.Theme.backgroundColor

    LayerShell.Window.scope: "mytop-task-switcher"
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight | LayerShell.Window.AnchorBottom
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityOnDemand

    onVisibleChanged: {
        if (visible) {
            tasksView.forceActiveFocus();
        }
    }

    Shortcut {
        sequence: StandardKey.Cancel
        onActivated: root.close()
    }

    TaskManager.TasksModel {
        id: tasks

        // The compositor already scopes this model to the current workspace.
        filterHidden: false
        groupMode: TaskManager.TasksModel.GroupDisabled
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing

        RowLayout {
            Layout.fillWidth: true

            Kirigami.Heading {
                Layout.fillWidth: true
                text: root.title
                level: 2
            }

            Controls.Button {
                text: i18n("Dismiss")
                onClicked: root.close()
            }
        }

        Controls.Label {
            Layout.alignment: Qt.AlignCenter
            visible: tasks.count === 0
            text: i18n("No open windows")
        }

        ListView {
            id: tasksView

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: tasks
            keyNavigationEnabled: true
            Keys.onReturnPressed: currentItem?.activateWindow()
            Keys.onEnterPressed: currentItem?.activateWindow()
            Controls.ScrollBar.vertical: Controls.ScrollBar {}

            delegate: Controls.ItemDelegate {
                required property int index
                required property var model

                width: ListView.view.width
                visible: model.IsWindow
                height: visible ? implicitHeight : 0
                text: model.display || model.AppName || i18n("Untitled window")
                highlighted: model.IsActive || ListView.isCurrentItem

                function activateWindow() {
                    if (model.IsWindow) {
                        tasks.requestActivate(tasks.makeModelIndex(index));
                        root.close();
                    }
                }

                onClicked: activateWindow()
            }
        }
    }
}
