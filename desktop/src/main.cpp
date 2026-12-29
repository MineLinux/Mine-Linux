#include "ShellBridge.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlError>
#include <QUrl>
#include <QEventLoop>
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

    QEventLoop qmlLoadLoop;
    bool qmlLoadFinished = false;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
                     [&qmlLoadLoop, &qmlLoadFinished](QObject *object, const QUrl &url) {
        Q_UNUSED(url);
        qmlLoadFinished = true;
        if (!object)
            qCritical() << "MineLinux shell: QML root object creation returned null.";
        qmlLoadLoop.quit();
    });
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [&qmlLoadLoop, &qmlLoadFinished](const QUrl &url) {
        qmlLoadFinished = true;
        qCritical() << "MineLinux shell: QML object creation failed at" << url;
        qmlLoadLoop.quit();
    });

    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/MineLinux/Shell/Main.qml")));
    if (!qmlLoadFinished && engine.rootObjects().isEmpty()) {
        QTimer::singleShot(10000, &qmlLoadLoop, &QEventLoop::quit);
        qmlLoadLoop.exec();
    }

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "MineLinux shell: QML engine created no root objects.";
        return 1;
    }
    qInfo() << "MineLinux shell: root QML window loaded.";

    return app.exec();
}
