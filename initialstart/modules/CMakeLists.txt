# SPDX-FileCopyrightText: 2023 Devin Lin <devin@kde.org>
# SPDX-License-Identifier: GPL-2.0-or-later

plasma_install_package(finished com.oniimediaworks.lilac.initialstart.finished mobileinitialstart)
plasma_install_package(systemnavigation com.oniimediaworks.lilac.initialstart.systemnavigation mobileinitialstart)
add_subdirectory(cellular)
add_subdirectory(prepare)
add_subdirectory(time)
add_subdirectory(wifi)
