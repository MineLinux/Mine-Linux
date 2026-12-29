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
    Q_PROPERTY(QVariantMap serviceStatus READ serviceStatus NOTIFY serviceStatusChanged)

public:
    explicit ShellBridge(QObject *parent = nullptr);

    QVariantList applications() const;
    QVariantMap systemStats() const;
    QVariantMap serviceStatus() const;

    Q_INVOKABLE void refreshApplications();
    Q_INVOKABLE void refreshSystemStats();
    Q_INVOKABLE void refreshServiceStatus();
    Q_INVOKABLE void setWifiEnabled(bool enabled);
    Q_INVOKABLE void setBluetoothEnabled(bool enabled);
    Q_INVOKABLE void setAudioMuted(bool muted);
    Q_INVOKABLE void setAudioVolume(int percent);
    Q_INVOKABLE void setDisplayPower(const QString &outputName, bool enabled);
    Q_INVOKABLE bool launchDesktopEntry(const QString &desktopId);
    Q_INVOKABLE bool launchTerminal();
    Q_INVOKABLE bool launchUpdater();

signals:
    void applicationsChanged();
    void systemStatsChanged();
    void serviceStatusChanged();

private:
    void setServiceValue(const QString &key, const QVariant &value);
    void runServiceCommand(const QString &key, const QString &program,
                           const QStringList &arguments,
                           const QString &successValue = QStringLiteral("Available"));

    QVariantList m_applications;
    QVariantMap m_systemStats;
    QVariantMap m_serviceStatus;
    QTimer m_statsTimer;
    QTimer m_serviceTimer;
    quint64 m_previousCpuTotal = 0;
    quint64 m_previousCpuIdle = 0;
};
