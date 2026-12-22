/*
 *   SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
 *
 *   SPDX-License-Identifier: LGPL-2.0-or-later
 */

import com.oniimediaworks.lilac.quicksetting.powermenu as PowerMenu
import com.oniimediaworks.rainbow.mobileshell.quicksettingsplugin as QS

QS.QuickSetting {
    readonly property bool sessionLogout: PowerMenu.PowerMenuUtil.sessionLogout
    text: sessionLogout ? i18n("Log Out") : i18n("Shut Down")
    icon: sessionLogout ? "system-log-out-symbolic" : "system-shutdown-symbolic"
    status: sessionLogout ? i18n("End the Mytop desktop session") : i18n("Open power menu")
    enabled: false

    function toggle() {
        PowerMenu.PowerMenuUtil.openPowerMenu();
    }
}

