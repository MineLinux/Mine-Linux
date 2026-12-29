#include "SystemBridge.h"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QUrl>
#include <cstdlib>
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("MineLinux Desktop"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.1.0"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));
    QQuickStyle::setStyle(QStringLiteral("Fusion"));
    SystemBridge systemBridge;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("systemBridge"), &systemBridge);
    const QUrl mainUrl(QStringLiteral("qrc:/qt/qml/MineLinux/Desktop/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
        [mainUrl](QObject *object, const QUrl &objectUrl) {
            if (!object && objectUrl == mainUrl) QCoreApplication::exit(EXIT_FAILURE);
        }, Qt::QueuedConnection);
    engine.load(mainUrl);
    if (engine.rootObjects().isEmpty()) return EXIT_FAILURE;
    return app.exec();
}
