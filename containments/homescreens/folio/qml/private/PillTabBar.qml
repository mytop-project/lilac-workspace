/*
    SPDX-FileCopyrightText: 2026 Micah Stanley <stanleymicah@proton.me>

    SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami

FocusScope {
    id: root

    implicitWidth: Kirigami.Units.gridUnit * 12
    implicitHeight: Kirigami.Units.gridUnit

    property var model
    property int currentIndex: 0
    property int count: repeater.count

    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.inherit: false

    property color backgroundColor: Kirigami.Theme.backgroundColor
    property color textColor: Kirigami.Theme.textColor
    property color highlightColor: Kirigami.Theme.highlightColor
    property color highlightedTextColor: Kirigami.Theme.highlightedTextColor
    property font font
    property real padding: Kirigami.Units.smallSpacing * 0.5 // internal padding around the active pill

    property bool keyboardFocus: false // used to differentiate between pointer and keyboard focus

    signal focusUpRequested()
    signal focusDownRequested()
    signal focusNextRequested()
    signal focusPreviousRequested()

    onActiveFocusChanged: {
        // reset the keyboard focus flag when focus is completely lost
        if (!activeFocus) {
            keyboardFocus = false;
        }
    }

    // keyboard navigation
    Keys.onUpPressed: (event) => {
        focusUpRequested();
        event.accepted = true;
    }
    Keys.onDownPressed: (event) => {
        focusDownRequested();
        event.accepted = true;
    }
    Keys.onTabPressed: (event) => {
        focusNextRequested();
        event.accepted = true;
    }
    Keys.onBacktabPressed: (event) => {
        focusPreviousRequested();
        event.accepted = true;
    }

    Keys.onLeftPressed: (event) => {
        root.keyboardFocus = true; // ensure visual highlight when navigating with keyboard
        if (currentIndex > 0) {
            currentIndex--;
        }
        event.accepted = true;
    }
    Keys.onRightPressed: (event) => {
        root.keyboardFocus = true; // ensure visual highlight when navigating with keyboard
        if (currentIndex < count - 1) {
            currentIndex++;
        }
        event.accepted = true;
    }

    // tabbar main background
    Rectangle {
        anchors.fill: parent
        color: root.backgroundColor
        radius: height / 2
    }

    Row {
        anchors.fill: parent

        Repeater {
            id: repeater
            model: root.model

            delegate: Item {
                id: tabButton
                readonly property bool isCurrent: index === root.currentIndex

                width: repeater.count > 0 ? Math.floor(root.width / repeater.count) : 0
                height: root.height

                // active tab highlight pill
                Rectangle {
                    objectName: tabButton.isCurrent ? "selectedCategoryPill" : "unselectedCategoryPill"
                    anchors.fill: parent
                    anchors.margins: root.padding

                    color: tabButton.isCurrent ? root.highlightColor : "transparent"
                    radius: height / 2

                    // keyboard focus outline, only on the selected pill
                    border.width: (tabButton.isCurrent && root.activeFocus && root.keyboardFocus) ? 2 : 0
                    border.color: root.highlightedTextColor

                    Behavior on color {
                        ColorAnimation {
                            duration: Kirigami.Units.shortDuration
                        }
                    }
                }

                // tab text
                Text {
                    id: label
                    objectName: tabButton.isCurrent ? "selectedCategoryLabel" : "unselectedCategoryLabel"
                    anchors.centerIn: parent

                    text: modelData

                    color: tabButton.isCurrent ? root.highlightedTextColor : root.textColor
                    font: root.font

                    width: parent.width - (root.padding * 4)
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.keyboardFocus = false; // we remove the keyboard focus highlight when the tabbar is touched or clicked on
                        root.currentIndex = index;
                        root.forceActiveFocus();
                    }
                }
            }
        }
    }
}
