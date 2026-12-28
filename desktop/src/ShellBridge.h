#pragma once

#include <QObject>
#include <QString>

class ShellBridge final : public QObject
{
    Q_OBJECT
public:
    explicit ShellBridge(QObject *parent = nullptr) : QObject(parent) {}

    Q_INVOKABLE bool launchDesktopEntry(const QString &desktopId);
};
