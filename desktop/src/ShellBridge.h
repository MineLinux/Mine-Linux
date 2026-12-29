#pragma once

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QVariantMap>

#include <QTimer>

class ShellBridge final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList applications READ applications NOTIFY applicationsChanged)
    Q_PROPERTY(QVariantMap systemStats READ systemStats NOTIFY systemStatsChanged)

public:
    explicit ShellBridge(QObject *parent = nullptr);

    QVariantList applications() const;
    QVariantMap systemStats() const;

    Q_INVOKABLE void refreshApplications();
    Q_INVOKABLE void refreshSystemStats();
    Q_INVOKABLE bool launchDesktopEntry(const QString &desktopId);
    Q_INVOKABLE bool launchTerminal();
    Q_INVOKABLE bool launchUpdater();

signals:
    void applicationsChanged();
    void systemStatsChanged();

private:
    QVariantList m_applications;
    QVariantMap m_systemStats;
    QTimer m_statsTimer;
    quint64 m_previousCpuTotal = 0;
    quint64 m_previousCpuIdle = 0;
};
