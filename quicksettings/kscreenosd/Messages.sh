#! /usr/bin/env bash

# SPDX-FileCopyrightText: 2025 Sebastian Kügler <sebas@kde.org>
# SPDX-License-Identifier: GPL-2.0-or-later


$XGETTEXT `find . -name \*.js -o -name \*.qml -o -name \*.cpp` -o $podir/plasma_com.oniimediaworks.lilac.quicksetting.kscreenosd.pot

