#pragma once

#include <QObject>
#include <QString>
#include <QVariantList>

class ShellBridge final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList applications READ applications NOTIFY applicationsChanged)

public:
    explicit ShellBridge(QObject *parent = nullptr);

    QVariantList applications() const;

    Q_INVOKABLE void refreshApplications();
    Q_INVOKABLE bool launchDesktopEntry(const QString &desktopId);
    Q_INVOKABLE bool launchTerminal();
    Q_INVOKABLE bool launchUpdater();

signals:
    void applicationsChanged();

private:
    QVariantList m_applications;
};
