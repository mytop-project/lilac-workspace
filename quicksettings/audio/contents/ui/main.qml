// SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick

import com.oniimediaworks.rainbow.mobileshell as MobileShell
import com.oniimediaworks.rainbow.mobileshell.state as MobileShellState
import com.oniimediaworks.rainbow.mobileshell.quicksettingsplugin as QS

QS.QuickSetting {
    text: i18n("Sound")
    icon: MobileShell.AudioInfo.icon
    status: {
        if (!MobileShell.AudioInfo.isVisible) {
            return i18n("No audio devices");
        }
        return i18n("%1%", MobileShell.AudioInfo.volumeValue);
    }
    enabled: false
    settingsCommand: "plasma-open-settings kcm_pulseaudio"

    function toggle() {
        MobileShellState.ShellDBusClient.closeActionDrawer();
        MobileShellState.ShellDBusClient.showVolumeOSD();
    }
}
