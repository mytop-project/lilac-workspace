// SPDX-FileCopyrightText: 2026 Mytop contributors
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import QtQuick.Window

import org.kde.kirigami as Kirigami
import org.kde.layershell as LayerShell
import com.oniimediaworks.rainbow.taskmanager as TaskManager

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

            delegate: RowLayout {
                id: taskRow

                required property int index
                required property var model
                readonly property string windowTitle: model.display || model.AppName || i18n("Untitled window")

                width: ListView.view.width
                visible: model.IsWindow
                height: visible ? implicitHeight : 0

                function activateWindow() {
                    if (model.IsWindow) {
                        tasks.requestActivate(tasks.makeModelIndex(index));
                        root.close();
                    }
                }

                Controls.ItemDelegate {
                    Layout.fillWidth: true
                    text: taskRow.windowTitle
                    highlighted: taskRow.model.IsActive || taskRow.ListView.isCurrentItem
                    onClicked: taskRow.activateWindow()

                    contentItem: RowLayout {
                        Kirigami.Icon {
                            source: taskRow.model.decoration || "application-x-executable"
                            implicitWidth: Kirigami.Units.iconSizes.smallMedium
                            implicitHeight: implicitWidth
                        }

                        Controls.Label {
                            Layout.fillWidth: true
                            text: taskRow.windowTitle
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                        }
                    }
                }

                Controls.ToolButton {
                    Layout.minimumWidth: Kirigami.Units.gridUnit * 3
                    Layout.fillHeight: true
                    visible: taskRow.model.IsClosable
                    icon.name: "window-close"
                    Accessible.name: i18n("Close %1", taskRow.windowTitle)
                    onClicked: tasks.requestClose(tasks.makeModelIndex(taskRow.index))
                }
            }
        }
    }
}
