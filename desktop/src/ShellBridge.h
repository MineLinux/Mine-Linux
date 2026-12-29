#pragma once
#include <QObject>
#include <QString>
#include <QStringList>
#include <QVariantList>
#include <QVariantMap>
#include <QTimer>
#include <QProcess>
#include <functional>

class ShellBridge final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList applications READ applications NOTIFY applicationsChanged)
    Q_PROPERTY(QVariantMap systemStats READ systemStats NOTIFY systemStatsChanged)
    Q_PROPERTY(QVariantMap serviceStatus READ serviceStatus NOTIFY serviceStatusChanged)
    Q_PROPERTY(QVariantList networkConnections READ networkConnections NOTIFY networkConnectionsChanged)
    Q_PROPERTY(QVariantList bluetoothDevices READ bluetoothDevices NOTIFY bluetoothDevicesChanged)
    Q_PROPERTY(QVariantList displayOutputs READ displayOutputs NOTIFY displayOutputsChanged)
    Q_PROPERTY(QVariantMap audioStatus READ audioStatus NOTIFY audioStatusChanged)
    Q_PROPERTY(bool displayChangePending READ displayChangePending NOTIFY displayChangePendingChanged)
    Q_PROPERTY(QVariantList runningWindows READ runningWindows NOTIFY runningWindowsChanged)
    Q_PROPERTY(QString activeWindowAppId READ activeWindowAppId NOTIFY runningWindowsChanged)
    Q_PROPERTY(bool windowTrackingAvailable READ windowTrackingAvailable NOTIFY runningWindowsChanged)
public:
    explicit ShellBridge(QObject *parent = nullptr);
    QVariantList applications() const;
    QVariantMap systemStats() const;
    QVariantMap serviceStatus() const;
    QVariantList networkConnections() const;
    QVariantList bluetoothDevices() const;
    QVariantList displayOutputs() const;
    QVariantMap audioStatus() const;
    bool displayChangePending() const;
    QVariantList runningWindows() const;
    QString activeWindowAppId() const;
    bool windowTrackingAvailable() const;

    Q_INVOKABLE void refreshApplications();
    Q_INVOKABLE void refreshSystemStats();
    Q_INVOKABLE void refreshServiceStatus();
    Q_INVOKABLE void refreshNetworkConnections();
    Q_INVOKABLE void refreshBluetoothDevices();
    Q_INVOKABLE void startBluetoothDiscovery();
    Q_INVOKABLE void stopBluetoothDiscovery();
    Q_INVOKABLE void refreshDisplayOutputs();
    Q_INVOKABLE void setWifiEnabled(bool enabled);
    Q_INVOKABLE void connectNetwork(const QString &uuid);
    Q_INVOKABLE void setBluetoothEnabled(bool enabled);
    Q_INVOKABLE void connectBluetoothDevice(const QString &address);
    Q_INVOKABLE void pairBluetoothDevice(const QString &address);
    Q_INVOKABLE void disconnectBluetoothDevice(const QString &address);
    Q_INVOKABLE void setAudioMuted(bool muted);
    Q_INVOKABLE void setAudioVolume(int percent);
    Q_INVOKABLE void applyDisplayConfiguration(const QString &output, const QString &mode, double scale);
    Q_INVOKABLE void confirmDisplayConfiguration();
    Q_INVOKABLE void rollbackDisplayConfiguration();
    Q_INVOKABLE bool launchDesktopEntry(const QString &desktopId);
    Q_INVOKABLE bool launchFileManager();
    Q_INVOKABLE bool launchTerminal();
    Q_INVOKABLE bool launchUpdater();
signals:
    void applicationsChanged();
    void systemStatsChanged();
    void serviceStatusChanged();
    void networkConnectionsChanged();
    void bluetoothDevicesChanged();
    void displayOutputsChanged();
    void audioStatusChanged();
    void displayChangePendingChanged();
    void runningWindowsChanged();
private:
    using CommandCallback = std::function<void(bool, const QString &, const QString &)>;
    void runCommand(const QString &program, const QStringList &arguments, CommandCallback callback);
    void runServiceCommand(const QString &key, const QString &program, const QStringList &arguments,
                           const QString &successValue = QStringLiteral("Available"));
    void setServiceValue(const QString &key, const QVariant &value);
    void updateAudioStatus(const QString &output);
    void consumeWindowTrackerOutput();
    void startWindowTracker();
    QVariantList m_applications;
    QVariantMap m_systemStats;
    QVariantMap m_serviceStatus;
    QVariantList m_networkConnections;
    QVariantList m_bluetoothDevices;
    QVariantList m_displayOutputs;
    QVariantMap m_audioStatus{{QStringLiteral("available"), false}, {QStringLiteral("volume"), 0}, {QStringLiteral("muted"), false}};
    QVariantList m_runningWindows;
    bool m_windowTrackingAvailable = false;
    QProcess m_windowTracker;
    QTimer m_statsTimer;
    QTimer m_serviceTimer;
    QTimer m_displayRollbackTimer;
    QVariantMap m_previousDisplayConfiguration;
    bool m_displayChangePending = false;
    quint64 m_previousCpuTotal = 0;
    quint64 m_previousCpuIdle = 0;
};
