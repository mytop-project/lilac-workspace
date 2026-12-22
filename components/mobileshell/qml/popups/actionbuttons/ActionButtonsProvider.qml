/*
 *  SPDX-FileCopyrightText: 2025 Micah Stanley <stanleymicah@proton.me>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

import QtQuick
import QtQuick.Layouts

import com.oniimediaworks.rainbow.mobileshell.state as MobileShellState
import com.oniimediaworks.rainbow.mobileshell as MobileShell

/**
 * This sets up the popup action buttons.
 */
QtObject {
    id: component

    property var rotationButton: RotationButton {}
}

