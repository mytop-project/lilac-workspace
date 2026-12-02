/*
 * SPDX-FileCopyrightText: 2022 by Devin Lin <devin@kde.org>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

#pragma once

#include <QObject>
#include <qqmlregistration.h>

class PowerMenuUtil : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool sessionLogout READ sessionLogout CONSTANT)

public:
    PowerMenuUtil(QObject *parent = nullptr);

    bool sessionLogout() const;
    Q_INVOKABLE void openPowerMenu();
};
