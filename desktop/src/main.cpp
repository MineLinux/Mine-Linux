#include "ApplicationFilterModel.h"
#include "ShellBridge.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QtQml>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("MineLinux Shell"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));

    qmlRegisterType<ApplicationFilterModel>("MineLinux.Models", 1, 0, "ApplicationFilterModel");

    QQmlApplicationEngine engine;
    ShellBridge bridge;
    engine.rootContext()->setContextProperty(QStringLiteral("shellBridge"), &bridge);
    engine.loadFromModule(QStringLiteral("MineLinux.Shell"), QStringLiteral("Main"));

    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}
