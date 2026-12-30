#include "SystemBridge.h"
#include "LabwcWindowTracker.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QUrl>
#include <cstdlib>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("MineDE"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.2.0"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));
    QQuickStyle::setStyle(QStringLiteral("Fusion"));

    SystemBridge systemBridge;
    LabwcWindowTracker windowTracker;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("systemBridge"), &systemBridge);
    engine.rootContext()->setContextProperty(QStringLiteral("windowTracker"), &windowTracker);

    const QUrl mainUrl(QStringLiteral("qrc:/qt/qml/MineLinux/Desktop/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
        [mainUrl](QObject *object, const QUrl &objectUrl) {
            if (!object && objectUrl == mainUrl) QCoreApplication::exit(EXIT_FAILURE);
        }, Qt::QueuedConnection);
    engine.load(mainUrl);
    if (engine.rootObjects().isEmpty()) return EXIT_FAILURE;
    return app.exec();
}
