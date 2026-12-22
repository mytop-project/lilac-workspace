// SPDX-FileCopyrightText: 2025 Florian RICHER <florian.richer@protonmail.com>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick

import com.oniimediaworks.rainbow.mobileshell.dpmsplugin as DPMS
import com.oniimediaworks.rainbow.mobileshell.state as MobileShellState

QtObject {
    id: root

    function triggerLock() {
        MobileShellState.LockscreenDBusClient.lockScreen();
        __dpms.turnDpmsOff();
    }

    property DPMS.DPMSUtil __dpms: DPMS.DPMSUtil {
        id: dpms
    }
}

