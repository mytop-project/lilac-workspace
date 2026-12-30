// SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

#pragma once

#include <QJsonObject>
#include <QObject>
#include <QQuickItem>
#include <QString>
#include <QVariant>
#include <QVariantList>

#include <KIO/ApplicationLauncherJob>
#include <KService>

#include <KWayland/Client/connection_thread.h>
#include <KWayland/Client/plasmawindowmanagement.h>
#include <KWayland/Client/registry.h>
#include <KWayland/Client/surface.h>

#include "homescreen.h"

class HomeScreen;

/**
 * @short Object that represents an application.
 */
class FolioApplication : public QObject, public std::enable_shared_from_this<FolioApplication>
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("")

    Q_PROPERTY(bool running READ running NOTIFY windowChanged)
    Q_PROPERTY(QString name READ name NOTIFY nameChanged)
    Q_PROPERTY(QString icon READ icon NOTIFY iconChanged)
    Q_PROPERTY(QString storageId READ storageId NOTIFY storageIdChanged)
    Q_PROPERTY(QStringList categories READ categories NOTIFY categoriesChanged)

public:
    typedef std::shared_ptr<FolioApplication> Ptr;

    FolioApplication(KService::Ptr service = QExplicitlySharedDataPointer<KService>{nullptr},
                     const QStringList &categories = QStringList(),
                     QObject *parent = nullptr);

    static FolioApplication::Ptr fromJson(QJsonObject &obj); // may return nullptr
    QJsonObject toJson() const;

    bool running() const;
    QString name() const;
    QString icon() const;
    QString storageId() const;
    QStringList categories() const;
    KWayland::Client::PlasmaWindow *window() const;
    KService::Ptr service() const;

    void setName(QString &name);
    void setIcon(QString &icon);
    void setStorageId(QString &storageId);
    void setWindow(KWayland::Client::PlasmaWindow *window);
    void setCategories(const QStringList &categories);

    Q_INVOKABLE void setMinimizedDelegate(QQuickItem *delegate);
    Q_INVOKABLE void unsetMinimizedDelegate(QQuickItem *delegate);

    /**
     * Snapshot of the native app-management actions for this exact current storageId, for the
     * existing context menus. Each entry is a map: action (string), text, icon, identity (typed
     * ApplicationIdentity QVariant). Empty when unsupported, when the app is not an exact existing
     * native application, and always empty when built without the Rainbow workspace library.
     */
    Q_INVOKABLE QVariantList managementActions();

    /**
     * Opens an action chosen from a managementActions() snapshot. Re-checks that the identity is
     * still this exact current storageId, then delegates to the shared open(). Never uninstalls.
     */
    Q_INVOKABLE bool openManagement(const QString &action, const QVariant &identity);

Q_SIGNALS:
    void nameChanged();
    void iconChanged();
    void storageIdChanged();
    void windowChanged();
    void categoriesChanged();

private:
    bool m_running;
    QString m_name;
    QString m_icon;
    QString m_storageId;
    QStringList m_categories;
    KWayland::Client::PlasmaWindow *m_window{nullptr};
    KService::Ptr m_service;
};
