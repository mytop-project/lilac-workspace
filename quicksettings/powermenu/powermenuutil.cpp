/*
 * SPDX-FileCopyrightText: 2022 by Devin Lin <devin@kde.org>
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "powermenuutil.h"

#include <QCoreApplication>
#include <QVariant>
#include <sessionmanagement.h>

PowerMenuUtil::PowerMenuUtil(QObject *parent)
    : QObject{parent}
{
}

bool PowerMenuUtil::sessionLogout() const
{
    const auto *app = QCoreApplication::instance();
    return app && app->property("_mytop_session_logout").value<QObject *>();
}

void PowerMenuUtil::openPowerMenu()
{
    SessionManagement sessionManagement;
    if (sessionLogout()) {
        sessionManagement.requestLogout(SessionManagement::ConfirmationMode::ForcePrompt);
    } else {
        sessionManagement.requestShutdown();
    }
}
