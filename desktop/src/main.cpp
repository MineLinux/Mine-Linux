#include "ShellBridge.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlError>
#include <QUrl>
#include <QTimer>
#include <QDebug>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("MineLinux Shell"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::warnings, &app,
                     [](const QList<QQmlError> &warnings) {
        for (const QQmlError &warning : warnings)
            qWarning().noquote() << warning.toString();
    });

    ShellBridge bridge;
    engine.rootContext()->setContextProperty(QStringLiteral("shellBridge"), &bridge);

    bool rootLoaded = false;
    bool loadFailed = false;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
                     [&app, &rootLoaded, &loadFailed](QObject *object, const QUrl &url) {
        Q_UNUSED(url);
        if (!object) {
            loadFailed = true;
            qCritical() << "MineLinux shell: QML root object creation returned null.";
            app.exit(1);
            return;
        }
        rootLoaded = true;
        qWarning() << "MineLinux shell: root QML window loaded.";
    });
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [&app, &loadFailed](const QUrl &url) {
        loadFailed = true;
        qCritical() << "MineLinux shell: QML object creation failed at" << url;
        app.exit(1);
    });

    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/MineLinux/Shell/Main.qml")));
    if (loadFailed)
        return 1;

    if (!rootLoaded) {
        QTimer::singleShot(10000, &app, [&app, &rootLoaded]() {
            if (!rootLoaded) {
                qCritical() << "MineLinux shell: timed out waiting for the root QML window.";
                app.exit(1);
            }
        });
    }

    return app.exec();
}
