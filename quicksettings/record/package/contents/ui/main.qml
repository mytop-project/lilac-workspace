// SPDX-FileCopyrightText: 2022-2025 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: LGPL-2.0-or-later

import QtQuick
import QtQuick.Window

import com.oniimediaworks.rainbow.mobileshell.state as MobileShellState
import com.oniimediaworks.rainbow.taskmanager as TaskManager
import com.oniimediaworks.lilac.quicksetting.record
import com.oniimediaworks.rainbow.mobileshell.quicksettingsplugin as QS

QS.QuickSetting {
    id: root

    text: RecordUtil.quickSettingText
    status: RecordUtil.quickSettingStatus
    icon: "camera-video-symbolic"
    enabled: RecordUtil.isRecording
    available: true

    function toggle() {
        if (RecordUtil.isRecording) {
            RecordUtil.stopRecording();
            waylandItem.outputName = '';
        } else {
            // Start recording only when waylandItem's nodeId updates
            waylandItem.startRecordingRequest = true;
            waylandItem.outputName = Screen.name;
        }
    }

    TaskManager.ScreencastingRequest {
        id: waylandItem
        property bool startRecordingRequest: false

        onNodeIdChanged: {
            if (startRecordingRequest) {
                let status = RecordUtil.startRecording(waylandItem.nodeId);
                if (status) {
                    MobileShellState.ShellDBusClient.closeActionDrawer();
                } else {
                    waylandItem.outputName = '';
                }

                startRecordingRequest = false;
            }
        }
    }
}
