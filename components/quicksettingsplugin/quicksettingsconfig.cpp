/*
 *  SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
 *
 *  SPDX-License-Identifier: GPL-2.0-or-later
 */

#include "quicksettingsconfig.h"

#include <QDebug>

const QString CONFIG_FILE = QStringLiteral("plasmamobilerc");
const QString QUICKSETTINGS_CONFIG_GROUP = QStringLiteral("QuickSettings");

QuickSettingsConfig::QuickSettingsConfig(QObject *parent)
    : QObject{parent}
    , m_config{KSharedConfig::openConfig(CONFIG_FILE)}
{
    m_configWatcher = KConfigWatcher::create(m_config);

    connect(m_configWatcher.data(), &KConfigWatcher::configChanged, this, [this](const KConfigGroup &group) -> void {
        if (group.name() == QUICKSETTINGS_CONFIG_GROUP) {
            Q_EMIT enabledQuickSettingsChanged();
            Q_EMIT disabledQuickSettingsChanged();
        }
    });
}

QList<QString> QuickSettingsConfig::enabledQuickSettings() const
{
    auto group = KConfigGroup{m_config, QUICKSETTINGS_CONFIG_GROUP};
    // TODO move defaults to file
    // we aren't worried about quicksettings not showing up though, any that are not specified will be automatically added to the end
    return group.readEntry("enabledQuickSettings",
                           QList<QString>{QStringLiteral("com.oniimediaworks.lilac.quicksetting.wifi"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.mobiledata"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.bluetooth"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.flashlight"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.screenrotation"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.settingsapp"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.airplanemode"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.audio"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.battery"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.record"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.nightcolor"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.screenshot"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.powermenu"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.donotdisturb"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.caffeine"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.keyboardtoggle"),
                                          QStringLiteral("com.oniimediaworks.lilac.quicksetting.hotspot")});
}

void QuickSettingsConfig::setEnabledQuickSettings(QList<QString> &list)
{
    auto group = KConfigGroup{m_config, QUICKSETTINGS_CONFIG_GROUP};
    group.writeEntry("enabledQuickSettings", list, KConfigGroup::Notify);
    m_config->sync();
}

QList<QString> QuickSettingsConfig::disabledQuickSettings() const
{
    auto group = KConfigGroup{m_config, QUICKSETTINGS_CONFIG_GROUP};
    return group.readEntry("disabledQuickSettings", QList<QString>{});
}

void QuickSettingsConfig::setDisabledQuickSettings(QList<QString> &list)
{
    auto group = KConfigGroup{m_config, QUICKSETTINGS_CONFIG_GROUP};
    group.writeEntry("disabledQuickSettings", list, KConfigGroup::Notify);
    m_config->sync();
}
