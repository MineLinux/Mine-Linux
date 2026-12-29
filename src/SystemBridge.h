#pragma once
#include <QObject>
#include <QString>
#include <QStringList>
class SystemBridge final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString hostName READ hostName CONSTANT)
    Q_PROPERTY(QString kernelVersion READ kernelVersion CONSTANT)
    Q_PROPERTY(bool wifiAvailable READ wifiAvailable NOTIFY statusChanged)
    Q_PROPERTY(bool wifiEnabled READ wifiEnabled NOTIFY statusChanged)
    Q_PROPERTY(bool audioAvailable READ audioAvailable NOTIFY statusChanged)
    Q_PROPERTY(bool audioMuted READ audioMuted NOTIFY statusChanged)
    Q_PROPERTY(int audioVolume READ audioVolume NOTIFY statusChanged)
    Q_PROPERTY(bool bluetoothAvailable READ bluetoothAvailable NOTIFY statusChanged)
    Q_PROPERTY(bool bluetoothPowered READ bluetoothPowered NOTIFY statusChanged)
    Q_PROPERTY(double cpuUsage READ cpuUsage NOTIFY metricsChanged)
    Q_PROPERTY(qulonglong memoryUsedBytes READ memoryUsedBytes NOTIFY metricsChanged)
    Q_PROPERTY(qulonglong memoryTotalBytes READ memoryTotalBytes NOTIFY metricsChanged)
    Q_PROPERTY(qulonglong storageFreeBytes READ storageFreeBytes NOTIFY metricsChanged)
    Q_PROPERTY(qulonglong storageTotalBytes READ storageTotalBytes NOTIFY metricsChanged)
public:
    explicit SystemBridge(QObject *parent = nullptr);
    QString hostName() const; QString kernelVersion() const;
    bool wifiAvailable() const; bool wifiEnabled() const;
    bool audioAvailable() const; bool audioMuted() const; int audioVolume() const;
    bool bluetoothAvailable() const; bool bluetoothPowered() const;
    double cpuUsage() const;
    qulonglong memoryUsedBytes() const; qulonglong memoryTotalBytes() const;
    qulonglong storageFreeBytes() const; qulonglong storageTotalBytes() const;
    Q_INVOKABLE void refresh();
    Q_INVOKABLE bool setWifiEnabled(bool enabled);
    Q_INVOKABLE bool setAudioMuted(bool muted);
    Q_INVOKABLE bool setAudioVolume(int volume);
    Q_INVOKABLE bool setBluetoothPowered(bool powered);
    Q_INVOKABLE bool launchTerminal();
    Q_INVOKABLE bool launchFileManager();
signals:
    void statusChanged(); void metricsChanged();
private:
    bool runCommand(const QString &program, const QStringList &arguments, QString *standardOutput = nullptr) const;
    double sampleCpuUsage();
    QString m_hostName, m_kernelVersion;
    bool m_wifiAvailable = false, m_wifiEnabled = false;
    bool m_audioAvailable = false, m_audioMuted = false;
    int m_audioVolume = 0;
    bool m_bluetoothAvailable = false, m_bluetoothPowered = false;
    double m_cpuUsage = 0.0;
    qulonglong m_memoryUsedBytes = 0, m_memoryTotalBytes = 0;
    qulonglong m_storageFreeBytes = 0, m_storageTotalBytes = 0;
    qulonglong m_previousCpuTotal = 0, m_previousCpuIdle = 0;
};
