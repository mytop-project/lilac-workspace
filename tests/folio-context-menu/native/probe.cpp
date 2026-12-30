// SPDX-License-Identifier: LGPL-2.1-or-later
// Native Qt/QML QVariant transport of the actual shared Rainbow application identity.
// The provider identity is synthetic; this fixture never opens a software manager or touches real apps.
#include <applicationmanagement.h>
#include <QCoreApplication>
#include <QDebug>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QVariantList>
#include <QVariantMap>
#include <memory>

class Fixture : public QObject
{
    Q_OBJECT
public:
    Fixture()
    {
        expected.storageId = QStringLiteral("org.example.Synthetic.desktop");
        expected.provider = KWorkSpace::ApplicationProviderKind::Flatpak;
        expected.flatpakRef = QStringLiteral("app/org.example.Synthetic/x86_64/stable");
        expected.flatpakInstallation = QStringLiteral("user");
        expected.flatpakDeploymentPath = QStringLiteral("/synthetic/deployment");
    }

    Q_INVOKABLE QVariantList managementActions() const
    {
        return {QVariantMap{{QStringLiteral("action"), QStringLiteral("managePermissions")},
                            {QStringLiteral("identity"), QVariant::fromValue(expected)}}};
    }

    Q_INVOKABLE bool openManagement(const QString &action, const QVariant &identity)
    {
        ++calls;
        return action == QStringLiteral("managePermissions") &&
            identity.canConvert<KWorkSpace::ApplicationIdentity>() &&
            identity.value<KWorkSpace::ApplicationIdentity>() == expected;
    }

    int calls = 0;
    KWorkSpace::ApplicationIdentity expected;
};

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);
    Fixture fixture;
    QQmlEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("fixture"), &fixture);
    QQmlComponent component(&engine);
    component.setData(R"(
import QtQml
QtObject {
    property var managementActions: fixture.managementActions()
    property bool matched: fixture.openManagement(managementActions[0].action, managementActions[0].identity)
}
)", QUrl());
    auto object = std::unique_ptr<QObject>(component.create());
    if (!object || !object->property("matched").toBool() || fixture.calls != 1) {
        qCritical() << component.errors() << "Folio typed identity did not survive QML variant transport";
        return 1;
    }
    qInfo() << "PASS: exact shared Rainbow application identity survived native QML QVariant transport";
    return 0;
}

#include "probe.moc"
