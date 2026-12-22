# SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
# SPDX-License-Identifier: GPL-2.0-or-later

add_definitions(-DTRANSLATION_DOMAIN=\"plasma_com.oniimediaworks.lilac.initialstart\")

add_subdirectory(modules)

add_executable(lilac-initial-start
    main.cpp
    wizard.cpp
    wizard.h
    settings.cpp
    settings.h
    utils.h
    initialstartutil.cpp
    initialstartutil.h
    initialstartmodule.cpp
    initialstartmodule.h
)

qt_add_qml_module(lilac-initial-start
    URI com.oniimediaworks.lilac.initialstart.initialstart
    VERSION 1.0
)

target_link_libraries(lilac-initial-start PUBLIC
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

qt_target_qml_sources(lilac-initial-start
    QML_FILES
        qml/Main.qml
        qml/Wizard.qml
        qml/LandingComponent.qml
)

target_include_directories(lilac-initial-start PRIVATE ${CMAKE_BINARY_DIR})
install(TARGETS lilac-initial-start ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
