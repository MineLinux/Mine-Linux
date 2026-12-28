#include "ShellBridge.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QUrl>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("MineLinux Shell"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));

    QQmlApplicationEngine engine;
    ShellBridge bridge;
    engine.rootContext()->setContextProperty(QStringLiteral("shellBridge"), &bridge);
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/MineLinux/Shell/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return 1;

    return app.exec();
}
