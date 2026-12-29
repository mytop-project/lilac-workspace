// Standalone native QML fixture; only Folio page state is synthetic.
#include <QtQuickTest/quicktest.h>
#include <QQmlEngine>
#include <QQmlContext>
#include <KLocalizedContext>

class FixtureState : public QObject {
    Q_OBJECT
    Q_PROPERTY(int currentAppDrawerPage MEMBER page NOTIFY appDrawerPageNumChanged)
    Q_PROPERTY(int viewState MEMBER view NOTIFY viewStateChanged)
    Q_PROPERTY(int swipeState MEMBER swipe NOTIFY swipeStateChanged)
public:
    enum ViewState { PageView, AppDrawerView }; Q_ENUM(ViewState)
    enum SwipeState { Idle, SwipingAppDrawerCategories }; Q_ENUM(SwipeState)
    int page = 0, view = AppDrawerView, swipe = Idle;
    Q_INVOKABLE void goToAppDrawerPage(int target, bool) {
        if (target == page) return;
        page = target; emit appDrawerPageNumChanged();
    }
    Q_INVOKABLE void closeAppDrawer() { view = PageView; emit viewStateChanged(); }
    Q_INVOKABLE void openAppDrawer() { view = AppDrawerView; emit viewStateChanged(); }
signals:
    void appDrawerPageNumChanged();
    void viewStateChanged();
    void swipeStateChanged();
};

class FixtureHome : public QObject {
    Q_OBJECT
    Q_PROPERTY(FixtureState* HomeScreenState READ state CONSTANT)
public:
    FixtureState* state() { return &m_state; }
private:
    FixtureState m_state;
};

class Setup : public QObject {
    Q_OBJECT
public slots:
    void applicationAvailable() {
        constexpr auto uri = "plasma.applet.com.oniimediaworks.lilac.homescreen.folio";
        qmlRegisterType<FixtureHome>(uri, 1, 0, "HomeScreen");
        qmlRegisterUncreatableType<FixtureState>(uri, 1, 0, "HomeScreenState", "Fixture only");
    }
    void qmlEngineAvailable(QQmlEngine *engine) {
        engine->rootContext()->setContextObject(new KLocalizedContext(engine));
        engine->rootContext()->setContextProperty("fixtureExpectsLight", qEnvironmentVariable("LILAC_PALETTE_EXPECT") == "light");
    }
};
QUICK_TEST_MAIN_WITH_SETUP(drawer_palette, Setup)
#include "test.moc"
