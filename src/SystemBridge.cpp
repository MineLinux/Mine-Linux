#include "SystemBridge.h"
#include <QFile>
#include <QProcess>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QStorageInfo>
#include <QSysInfo>
#include <QTimer>
#include <algorithm>
SystemBridge::SystemBridge(QObject *parent)
    : QObject(parent), m_hostName(QSysInfo::machineHostName()), m_kernelVersion(QSysInfo::kernelVersion())
{
    refresh();
    auto *timer = new QTimer(this);
    timer->setInterval(5000);
    connect(timer, &QTimer::timeout, this, &SystemBridge::refresh);
    timer->start();
}
QString SystemBridge::hostName() const { return m_hostName; }
QString SystemBridge::kernelVersion() const { return m_kernelVersion; }
bool SystemBridge::wifiAvailable() const { return m_wifiAvailable; }
bool SystemBridge::wifiEnabled() const { return m_wifiEnabled; }
bool SystemBridge::audioAvailable() const { return m_audioAvailable; }
bool SystemBridge::audioMuted() const { return m_audioMuted; }
int SystemBridge::audioVolume() const { return m_audioVolume; }
bool SystemBridge::bluetoothAvailable() const { return m_bluetoothAvailable; }
bool SystemBridge::bluetoothPowered() const { return m_bluetoothPowered; }
double SystemBridge::cpuUsage() const { return m_cpuUsage; }
qulonglong SystemBridge::memoryUsedBytes() const { return m_memoryUsedBytes; }
qulonglong SystemBridge::memoryTotalBytes() const { return m_memoryTotalBytes; }
qulonglong SystemBridge::storageFreeBytes() const { return m_storageFreeBytes; }
qulonglong SystemBridge::storageTotalBytes() const { return m_storageTotalBytes; }
bool SystemBridge::runCommand(const QString &program, const QStringList &arguments, QString *standardOutput) const
{
    const QString executable = QStandardPaths::findExecutable(program);
    if (executable.isEmpty()) return false;
    QProcess process;
    process.start(executable, arguments);
    if (!process.waitForStarted(1000)) return false;
    if (!process.waitForFinished(1500)) {
        process.kill(); process.waitForFinished(500); return false;
    }
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0) return false;
    if (standardOutput) *standardOutput = QString::fromLocal8Bit(process.readAllStandardOutput()).trimmed();
    return true;
}
double SystemBridge::sampleCpuUsage()
{
    QFile file(QStringLiteral("/proc/stat"));
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) return 0.0;
    const QList<QByteArray> fields = file.readLine().simplified().split(' ');
    if (fields.size() < 5 || fields.first() != "cpu") return 0.0;
    qulonglong total = 0;
    for (qsizetype i = 1; i < fields.size(); ++i) total += fields.at(i).toULongLong();
    const qulonglong idle = fields.at(4).toULongLong()
        + (fields.size() > 5 ? fields.at(5).toULongLong() : 0);
    if (m_previousCpuTotal == 0) {
        m_previousCpuTotal = total; m_previousCpuIdle = idle; return 0.0;
    }
    const qulonglong totalDelta = total - m_previousCpuTotal;
    const qulonglong idleDelta = idle - m_previousCpuIdle;
    m_previousCpuTotal = total; m_previousCpuIdle = idle;
    if (totalDelta == 0) return 0.0;
    return std::clamp(100.0 * (1.0 - static_cast<double>(idleDelta) / static_cast<double>(totalDelta)), 0.0, 100.0);
}
void SystemBridge::refresh()
{
    const bool oldWifiAvailable = m_wifiAvailable, oldWifiEnabled = m_wifiEnabled;
    const bool oldAudioAvailable = m_audioAvailable, oldAudioMuted = m_audioMuted;
    const int oldAudioVolume = m_audioVolume;
    const bool oldBluetoothAvailable = m_bluetoothAvailable, oldBluetoothPowered = m_bluetoothPowered;
    QString output;
    m_wifiAvailable = runCommand(QStringLiteral("nmcli"), {QStringLiteral("radio"), QStringLiteral("wifi")}, &output);
    if (m_wifiAvailable) m_wifiEnabled = output.compare(QStringLiteral("enabled"), Qt::CaseInsensitive) == 0;
    output.clear();
    m_audioAvailable = runCommand(QStringLiteral("wpctl"),
        {QStringLiteral("get-volume"), QStringLiteral("@DEFAULT_AUDIO_SINK@")}, &output);
    if (m_audioAvailable) {
        const auto match = QRegularExpression(QStringLiteral("Volume:\\s*([0-9]+(?:\\.[0-9]+)?)")).match(output);
        if (match.hasMatch()) m_audioVolume = std::clamp(qRound(match.captured(1).toDouble() * 100.0), 0, 150);
        m_audioMuted = output.contains(QStringLiteral("[MUTED]"), Qt::CaseInsensitive);
    }
    output.clear();
    m_bluetoothAvailable = runCommand(QStringLiteral("bluetoothctl"), {QStringLiteral("show")}, &output);
    if (m_bluetoothAvailable) m_bluetoothPowered = output.contains(QStringLiteral("Powered: yes"), Qt::CaseInsensitive);
    m_cpuUsage = sampleCpuUsage();
    QFile memoryFile(QStringLiteral("/proc/meminfo"));
    if (memoryFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        qulonglong totalKb = 0, availableKb = 0;
        while (!memoryFile.atEnd()) {
            const QByteArray line = memoryFile.readLine();
            if (line.startsWith("MemTotal:")) totalKb = line.simplified().split(' ').value(1).toULongLong();
            else if (line.startsWith("MemAvailable:")) availableKb = line.simplified().split(' ').value(1).toULongLong();
        }
        m_memoryTotalBytes = totalKb * 1024;
        m_memoryUsedBytes = totalKb > availableKb ? (totalKb - availableKb) * 1024 : 0;
    }
    const QStorageInfo root = QStorageInfo::root();
    if (root.isValid() && root.isReady()) {
        m_storageFreeBytes = root.bytesAvailable(); m_storageTotalBytes = root.bytesTotal();
    }
    emit metricsChanged();
    if (oldWifiAvailable != m_wifiAvailable || oldWifiEnabled != m_wifiEnabled
        || oldAudioAvailable != m_audioAvailable || oldAudioMuted != m_audioMuted
        || oldAudioVolume != m_audioVolume || oldBluetoothAvailable != m_bluetoothAvailable
        || oldBluetoothPowered != m_bluetoothPowered) emit statusChanged();
}
bool SystemBridge::setWifiEnabled(bool enabled)
{
    if (!m_wifiAvailable) return false;
    const bool ok = runCommand(QStringLiteral("nmcli"),
        {QStringLiteral("radio"), QStringLiteral("wifi"), enabled ? QStringLiteral("on") : QStringLiteral("off")});
    refresh(); return ok;
}
bool SystemBridge::setAudioMuted(bool muted)
{
    if (!m_audioAvailable) return false;
    const bool ok = runCommand(QStringLiteral("wpctl"),
        {QStringLiteral("set-mute"), QStringLiteral("@DEFAULT_AUDIO_SINK@"), muted ? QStringLiteral("1") : QStringLiteral("0")});
    refresh(); return ok;
}
bool SystemBridge::setAudioVolume(int volume)
{
    if (!m_audioAvailable) return false;
    const int safeVolume = std::clamp(volume, 0, 100);
    const bool ok = runCommand(QStringLiteral("wpctl"),
        {QStringLiteral("set-volume"), QStringLiteral("@DEFAULT_AUDIO_SINK@"), QString::number(safeVolume / 100.0, 'f', 2)});
    refresh(); return ok;
}
bool SystemBridge::setBluetoothPowered(bool powered)
{
    if (!m_bluetoothAvailable) return false;
    const bool ok = runCommand(QStringLiteral("bluetoothctl"),
        {QStringLiteral("power"), powered ? QStringLiteral("on") : QStringLiteral("off")});
    refresh(); return ok;
}
bool SystemBridge::launchTerminal()
{
    const QStringList candidates{QStringLiteral("foot"), QStringLiteral("kitty"), QStringLiteral("alacritty"),
        QStringLiteral("wezterm"), QStringLiteral("konsole"), QStringLiteral("xterm")};
    for (const QString &candidate : candidates) {
        const QString executable = QStandardPaths::findExecutable(candidate);
        if (!executable.isEmpty()) return QProcess::startDetached(executable, {});
    }
    return false;
}
bool SystemBridge::launchFileManager()
{
    const QStringList candidates{QStringLiteral("thunar"), QStringLiteral("dolphin"), QStringLiteral("nautilus"),
        QStringLiteral("pcmanfm-qt"), QStringLiteral("pcmanfm")};
    for (const QString &candidate : candidates) {
        const QString executable = QStandardPaths::findExecutable(candidate);
        if (!executable.isEmpty()) return QProcess::startDetached(executable, {});
    }
    return false;
}
