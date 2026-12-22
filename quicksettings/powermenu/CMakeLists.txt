# SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
# SPDX-License-Identifier: GPL-2.0-or-later


ecm_add_qml_module(powermenuplugin URI "com.oniimediaworks.lilac.quicksetting.powermenu" GENERATE_PLUGIN_SOURCE)

target_sources(powermenuplugin PRIVATE powermenuutil.cpp)

target_link_libraries(powermenuplugin PRIVATE
    Qt::Core
    Qt::Qml
    Qt::Quick
    KF6::CoreAddons
    ${LILAC_WORKSPACE_TARGET}
)

ecm_finalize_qml_module(powermenuplugin)

plasma_install_package(package com.oniimediaworks.lilac.quicksetting.powermenu quicksettings)

