// SPDX-FileCopyrightText: 2015 Marco Martin <mart@kde.org>
// SPDX-FileCopyrightText: 2021-2023 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick

import org.kde.kirigami as Kirigami

import org.kde.plasma.plasmoid

import com.oniimediaworks.rainbow.mobileshell as MobileShell
import com.oniimediaworks.rainbow.mobileshell.state as MobileShellState
import com.oniimediaworks.rainbow.mobileshell.shellsettingsplugin as ShellSettings

MobileShell.GesturePanel {
    id: root

    onHandlePressedAndHeld: MobileShellState.ShellDBusClient.openHomeScreen()
    onHandleClicked: Plasmoid.triggerTaskSwitcher()
}
