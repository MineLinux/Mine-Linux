#include "ShellBridge.h"

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQmlError>
#include <QUrl>
#include <QEventLoop>
#include <QTimer>
#include <QDirIterator>
#include <QFile>
#include <QDebug>
#include <cstdio>

int main(int argc, char *argv[])
{
    const bool traceStartup = qEnvironmentVariableIsSet("MINELINUX_DEBUG_STARTUP");
    if (traceStartup) std::fprintf(stderr, "MineLinux startup: entering QGuiApplication.\\n");
    QGuiApplication app(argc, argv);
    if (traceStartup) std::fprintf(stderr, "MineLinux startup: QGuiApplication ready.\\n");
    QGuiApplication::setApplicationName(QStringLiteral("MineLinux Shell"));
    QGuiApplication::setOrganizationName(QStringLiteral("MineLinux"));

    if (traceStartup) {
        QDirIterator resources(QStringLiteral(":/"), QDirIterator::Subdirectories);
        while (resources.hasNext()) std::fprintf(stderr, "MineLinux resource: %s\\n", resources.next().toUtf8().constData());
    }
    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::warnings, &app, [](const QList<QQmlError> &warnings) {
        for (const QQmlError &warning : warnings) {
            qWarning().noquote() << warning.toString();
            std::fprintf(stderr, "MineLinux QML warning: %s\\n", warning.toString().toUtf8().constData());
        }
    });
    ShellBridge bridge;
    engine.rootContext()->setContextProperty(QStringLiteral("shellBridge"), &bridge);
    QEventLoop qmlLoadLoop;
    bool qmlLoadFinished = false;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
                     [&qmlLoadLoop, &qmlLoadFinished](QObject *object, const QUrl &url) {
        qmlLoadFinished = true;
        std::fprintf(stderr, "MineLinux QML objectCreated: object=%p url=%s\\n", static_cast<void *>(object), url.toString().toUtf8().constData());
        qmlLoadLoop.quit();
    });
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [&qmlLoadLoop, &qmlLoadFinished](const QUrl &url) {
        qmlLoadFinished = true;
        std::fprintf(stderr, "MineLinux QML objectCreationFailed: url=%s\\n", url.toString().toUtf8().constData());
        qmlLoadLoop.quit();
    });
    if (traceStartup) std::fprintf(stderr, "MineLinux startup: loading QML module.\\n");
    QFile qmlResource(QStringLiteral(":/qt/qml/MineLinux/Shell/Main.qml"));
    if (traceStartup) std::fprintf(stderr, "MineLinux startup: qml resource open=%d\\n", qmlResource.open(QIODevice::ReadOnly));
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/MineLinux/Shell/Main.qml")));
    if (!qmlLoadFinished && engine.rootObjects().isEmpty()) {
        QTimer::singleShot(10000, &qmlLoadLoop, &QEventLoop::quit);
        qmlLoadLoop.exec();
    }
    if (traceStartup) std::fprintf(stderr, "MineLinux startup: root object count=%lld.\\n", static_cast<long long>(engine.rootObjects().size()));

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "MineLinux shell: QML engine created no root objects.";
        return 1;
    }
    qInfo() << "MineLinux shell: root QML window loaded.";

    return app.exec();
}
