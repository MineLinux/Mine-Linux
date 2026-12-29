#include "ShellBridge.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlError>
#include <QDebug>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("MineLinux Shell"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::warnings, &app, [](const QList<QQmlError> &warnings) {
        for (const QQmlError &warning : warnings)
            qWarning().noquote() << warning.toString();
    });
    ShellBridge bridge;
    engine.rootContext()->setContextProperty(QStringLiteral("shellBridge"), &bridge);
    engine.loadFromModule(QStringLiteral("MineLinux.Shell"), QStringLiteral("Main"));

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "MineLinux shell: QML engine created no root objects.";
        return 1;
    }
    qInfo() << "MineLinux shell: root QML window loaded.";

    return app.exec();
}
