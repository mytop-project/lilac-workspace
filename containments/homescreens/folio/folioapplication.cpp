// SPDX-FileCopyrightText: 2022 Devin Lin <devin@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later

#include "folioapplication.h"
#include "windowlistener.h"

#include <QQuickWindow>
#include <QFileInfo>
#include <QUrl>
#include <QIcon>

#include <KLocalizedString>

#ifdef LILAC_HAS_APPLICATION_MANAGEMENT
#include <applicationmanagement.h>
#endif

static bool isIconValid(const QString &iconNameOrPath)
{
    if (iconNameOrPath.isEmpty()) {
        return false;
    }

    if (iconNameOrPath.startsWith(QStringLiteral("file://"))) {
        return QFileInfo::exists(QUrl(iconNameOrPath).toLocalFile());
    } else if (iconNameOrPath.startsWith(QLatin1Char('/'))) {
        return QFileInfo::exists(iconNameOrPath);
    }

    return QIcon::hasThemeIcon(iconNameOrPath);
}

FolioApplication::FolioApplication(KService::Ptr service, const QStringList &categories, QObject *parent)
: QObject{parent}
, m_running{false}
, m_name{service ? service->name() : QString()}
, m_icon{service && isIconValid(service->icon()) ? service->icon() : QStringLiteral("unknown")}
, m_storageId{service ? service->storageId() : QString()}
, m_categories{categories}
, m_service{service}
{
    if (service && !service->property<QString>(QStringLiteral("X-KDE-PlasmaMobileName")).isEmpty()) {
        m_name = service->property<QString>(QStringLiteral("X-KDE-PlasmaMobileName"));
    }

    auto windows = WindowListener::instance()->windowsFromStorageId(m_storageId);
    if (windows.empty()) {
        m_window = nullptr;
    } else {
        m_window = windows[0];
    }

    connect(WindowListener::instance(), &WindowListener::windowChanged, this, [this](QString storageId) {
        if (storageId == m_storageId) {
            auto windows = WindowListener::instance()->windowsFromStorageId(m_storageId);
            if (windows.empty()) {
                setWindow(nullptr);
            } else {
                setWindow(windows[0]);
            }
        }
    });
}

FolioApplication::Ptr FolioApplication::fromJson(QJsonObject &obj)
{
    QString storageId = obj[QStringLiteral("storageId")].toString();
    if (KService::Ptr service = KService::serviceByStorageId(storageId)) {
        return std::make_shared<FolioApplication>(service);
    }
    return nullptr;
}

QJsonObject FolioApplication::toJson() const
{
    QJsonObject obj;
    obj[QStringLiteral("type")] = "application";
    obj[QStringLiteral("storageId")] = m_storageId;
    return obj;
}

bool FolioApplication::running() const
{
    return m_window != nullptr;
}

QString FolioApplication::name() const
{
    return m_name;
}

QString FolioApplication::icon() const
{
    return m_icon;
}

QStringList FolioApplication::categories() const
{
    return m_categories;
}

QString FolioApplication::storageId() const
{
    return m_storageId;
}

KWayland::Client::PlasmaWindow *FolioApplication::window() const
{
    return m_window;
}

KService::Ptr FolioApplication::service() const
{
    return m_service;
}

void FolioApplication::setName(QString &name)
{
    m_name = name;
    Q_EMIT nameChanged();
}

void FolioApplication::setIcon(QString &icon)
{
    m_icon = icon;
    Q_EMIT iconChanged();
}

void FolioApplication::setStorageId(QString &storageId)
{
    m_storageId = storageId;
    Q_EMIT storageIdChanged();
}

void FolioApplication::setWindow(KWayland::Client::PlasmaWindow *window)
{
    m_window = window;
    Q_EMIT windowChanged();
}

void FolioApplication::setCategories(const QStringList &categories)
{
    if (m_categories != categories) {
        m_categories = categories;
        Q_EMIT categoriesChanged();
    }
}

void FolioApplication::setMinimizedDelegate(QQuickItem *delegate)
{
    QWindow *delegateWindow = delegate->window();
    if (!delegateWindow) {
        return;
    }
    if (!m_window) {
        return;
    }

    KWayland::Client::Surface *surface = KWayland::Client::Surface::fromWindow(delegateWindow);
    if (!surface) {
        return;
    }

    QRect rect = delegate->mapRectToScene(QRectF(0, 0, delegate->width(), delegate->height())).toRect();
    m_window->setMinimizedGeometry(surface, rect);
}

void FolioApplication::unsetMinimizedDelegate(QQuickItem *delegate)
{
    QWindow *delegateWindow = delegate->window();
    if (!delegateWindow) {
        return;
    }
    if (!m_window) {
        return;
    }

    KWayland::Client::Surface *surface = KWayland::Client::Surface::fromWindow(delegateWindow);
    if (!surface) {
        return;
    }

    m_window->unsetMinimizedGeometry(surface);
}

#ifdef LILAC_HAS_APPLICATION_MANAGEMENT
namespace
{
const QString s_viewInSoftwareManager = QStringLiteral("viewInSoftwareManager");
const QString s_managePermissions = QStringLiteral("managePermissions");
const QString s_androidAppInfo = QStringLiteral("androidAppInfo");

}
#endif

QVariantList FolioApplication::managementActions()
{
    QVariantList result;
#ifdef LILAC_HAS_APPLICATION_MANAGEMENT
    if (m_storageId.isEmpty()) {
        return result;
    }
    const auto androidIdentity = KWorkSpace::resolveAndroidApplicationIdentity(m_storageId);
    if (androidIdentity.isValid() && androidIdentity.storageId == m_storageId) {
        if (KWorkSpace::canOpenAndroidApplicationInfo(androidIdentity)) {
            result.append(QVariantMap{
                {QStringLiteral("action"), s_androidAppInfo},
                {QStringLiteral("text"), i18n("App Info…")},
                {QStringLiteral("icon"), QStringLiteral("application-vnd.android.package-archive")},
                {QStringLiteral("identity"), QVariant::fromValue(androidIdentity)},
            });
        }
        return result; // An exact ATL target is not a generic host package or a Flatpak.
    }
    const KWorkSpace::ApplicationIdentity identity = KWorkSpace::resolveApplicationIdentity(m_storageId);
    if (!identity.isValid() || identity.storageId != m_storageId) {
        return result;
    }
    const auto caps = KWorkSpace::capabilities(identity);
    if (caps.canViewInSoftwareManager) {
        result.append(QVariantMap{
            {QStringLiteral("action"), s_viewInSoftwareManager},
            {QStringLiteral("text"), i18n("View in Software Manager…")},
            {QStringLiteral("icon"), caps.softwareManagerIcon},
            {QStringLiteral("identity"), QVariant::fromValue(identity)},
        });
    }
    if (caps.canManagePermissions) {
        result.append(QVariantMap{
            {QStringLiteral("action"), s_managePermissions},
            {QStringLiteral("text"), i18n("Application Permissions…")},
            {QStringLiteral("icon"), QStringLiteral("preferences-system-application-permissions")},
            {QStringLiteral("identity"), QVariant::fromValue(identity)},
        });
    }
#endif
    return result;
}

bool FolioApplication::openManagement(const QString &action, const QVariant &identityVariant)
{
#ifdef LILAC_HAS_APPLICATION_MANAGEMENT
    if (action == s_androidAppInfo) {
        if (!identityVariant.canConvert<KWorkSpace::AndroidApplicationIdentity>()) {
            return false;
        }
        const auto identity = identityVariant.value<KWorkSpace::AndroidApplicationIdentity>();
        return identity.isValid() && identity.storageId == m_storageId && KWorkSpace::openAndroidApplicationInfo(identity);
    }
    if (!identityVariant.canConvert<KWorkSpace::ApplicationIdentity>()) {
        return false;
    }
    const auto identity = identityVariant.value<KWorkSpace::ApplicationIdentity>();
    if (!identity.isValid() || identity.storageId != m_storageId) {
        return false;
    }
    // The shared open() re-resolves the exact provider and returns the real dispatch result.
    if (action == s_viewInSoftwareManager) {
        return KWorkSpace::open(identity, KWorkSpace::ApplicationManagementAction::ViewInSoftwareManager);
    }
    if (action == s_managePermissions) {
        return KWorkSpace::open(identity, KWorkSpace::ApplicationManagementAction::ManagePermissions);
    }
    return false;
#else
    Q_UNUSED(action)
    Q_UNUSED(identityVariant)
    return false;
#endif
}
