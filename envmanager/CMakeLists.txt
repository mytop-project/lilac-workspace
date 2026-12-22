# SPDX-FileCopyrightText: 2023 Devin Lin <devin@kde.org>
# SPDX-License-Identifier: GPL-2.0-or-later

set(lilac-envmanager_SRCS
    main.cpp
    settings.cpp
    utils.cpp
    devicepresets.cpp
    config.h
)

add_executable(lilac-envmanager ${lilac-envmanager_SRCS} ${RESOURCES})
target_link_libraries(lilac-envmanager
    Qt::Qml
    Qt::Gui
    Qt::Widgets
    Qt::Quick
    KF6::I18n
    KF6::ConfigCore
    KF6::ConfigGui
    KF6::CoreAddons
    KF6::DBusAddons
    KF6::Package
)

target_include_directories(lilac-envmanager PRIVATE ${CMAKE_BINARY_DIR})
install(TARGETS lilac-envmanager ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})

