#include "ShellBridge.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QMap>
#include <QProcess>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QTextStream>
#include <QThread>
#include <QVariantMap>

#include <algorithm>

ShellBridge::ShellBridge(QObject *parent)
    : QObject(parent)
{
    refreshApplications();
    connect(&m_statsTimer, &QTimer::timeout,
            this, &ShellBridge::refreshSystemStats);
    m_statsTimer.setInterval(2000);
    m_statsTimer.start();
    refreshSystemStats();
}

QVariantList ShellBridge::applications() const
{
    return m_applications;
}

QVariantMap ShellBridge::systemStats() const
{
    return m_systemStats;
}

void ShellBridge::refreshApplications()
{
    QMap<QString, QVariantMap> discovered;
    QSet<QString> seenIds;
    const QStringList directories =
        QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);

    // User application directories precede system directories. A hidden user
    // desktop entry must shadow a system entry with the same desktop-file ID.
    for (const QString &directory : directories) {
        const QDir applicationsDirectory(directory);
        const QFileInfoList entries = applicationsDirectory.entryInfoList(
            {QStringLiteral("*.desktop")},
            QDir::Files | QDir::Readable,
            QDir::Name);

        for (const QFileInfo &file : entries) {
            QString desktopId = file.fileName();
            if (desktopId.endsWith(QStringLiteral(".desktop")))
                desktopId.chop(8);
            if (seenIds.contains(desktopId))
                continue;
            seenIds.insert(desktopId);

            QSettings desktopEntry(file.absoluteFilePath(), QSettings::IniFormat);
            desktopEntry.beginGroup(QStringLiteral("Desktop Entry"));

            const QString type = desktopEntry.value(
                QStringLiteral("Type"), QStringLiteral("Application")).toString();
            const bool hidden = desktopEntry.value(QStringLiteral("Hidden"), false).toBool();
            const bool noDisplay = desktopEntry.value(
                QStringLiteral("NoDisplay"), false).toBool();
            const QString name = desktopEntry.value(QStringLiteral("Name")).toString().trimmed();
            const QString icon = desktopEntry.value(QStringLiteral("Icon")).toString().trimmed();

            desktopEntry.endGroup();

            if (type != QStringLiteral("Application") || hidden || noDisplay || name.isEmpty())
                continue;

            discovered.insert(desktopId, {
                {QStringLiteral("id"), desktopId},
                {QStringLiteral("name"), name},
                {QStringLiteral("icon"), icon}
            });
        }
    }

    QVariantList updated;
    updated.reserve(discovered.size());
    for (auto it = discovered.cbegin(); it != discovered.cend(); ++it)
        updated.append(it.value());

    std::sort(updated.begin(), updated.end(),
              [](const QVariant &left, const QVariant &right) {
        return left.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(
                   right.toMap().value(QStringLiteral("name")).toString()) < 0;
    });

    if (updated == m_applications)
        return;

    m_applications = updated;
    emit applicationsChanged();
}

void ShellBridge::refreshSystemStats()
{
    QFile statFile(QStringLiteral("/proc/stat"));
    quint64 total = 0;
    quint64 idle = 0;
    if (statFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream stream(&statFile);
        const QStringList fields = stream.readLine().simplified().split(QLatin1Char(' '));
        if (fields.size() >= 5 && fields.first() == QStringLiteral("cpu")) {
            for (qsizetype i = 1; i < fields.size(); ++i) {
                bool ok = false;
                const quint64 value = fields.at(i).toULongLong(&ok);
                if (ok)
                    total += value;
                if (ok && (i == 4 || i == 5))
                    idle += value;
            }
        }
    }

    int cpuPercent = 0;
    if (m_previousCpuTotal > 0 && total > m_previousCpuTotal) {
        const quint64 totalDelta = total - m_previousCpuTotal;
        const quint64 idleDelta = idle >= m_previousCpuIdle ? idle - m_previousCpuIdle : 0;
        cpuPercent = static_cast<int>(
            100.0 * static_cast<double>(totalDelta - qMin(totalDelta, idleDelta)) /
            static_cast<double>(totalDelta));
    }
    if (total > 0) {
        m_previousCpuTotal = total;
        m_previousCpuIdle = idle;
    }

    quint64 memoryTotalKiB = 0;
    quint64 memoryAvailableKiB = 0;
    QFile memoryFile(QStringLiteral("/proc/meminfo"));
    if (memoryFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream stream(&memoryFile);
        while (!stream.atEnd()) {
            const QString line = stream.readLine();
            if (line.startsWith(QStringLiteral("MemTotal:")))
                memoryTotalKiB = line.split(QRegularExpression(QStringLiteral("\\s+"))).value(1).toULongLong();
            else if (line.startsWith(QStringLiteral("MemAvailable:")))
                memoryAvailableKiB = line.split(QRegularExpression(QStringLiteral("\\s+"))).value(1).toULongLong();
            if (memoryTotalKiB && memoryAvailableKiB)
                break;
        }
    }

    double uptimeSeconds = 0.0;
    QFile uptimeFile(QStringLiteral("/proc/uptime"));
    if (uptimeFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream stream(&uptimeFile);
        stream >> uptimeSeconds;
    }

    const quint64 usedKiB = memoryTotalKiB > memoryAvailableKiB
        ? memoryTotalKiB - memoryAvailableKiB : 0;
    const int memoryPercent = memoryTotalKiB
        ? static_cast<int>((100 * usedKiB) / memoryTotalKiB) : 0;

    const QVariantMap updated {
        {QStringLiteral("cpuPercent"), cpuPercent},
        {QStringLiteral("logicalCores"), qMax(1, QThread::idealThreadCount())},
        {QStringLiteral("memoryUsedMiB"), static_cast<qulonglong>(usedKiB / 1024)},
        {QStringLiteral("memoryTotalMiB"), static_cast<qulonglong>(memoryTotalKiB / 1024)},
        {QStringLiteral("memoryPercent"), memoryPercent},
        {QStringLiteral("uptimeSeconds"), static_cast<qulonglong>(uptimeSeconds)}
    };

    if (updated != m_systemStats) {
        m_systemStats = updated;
        emit systemStatsChanged();
    }
}

bool ShellBridge::launchDesktopEntry(const QString &desktopId)
{
    static const QRegularExpression safeId(
        QStringLiteral("^[A-Za-z0-9][A-Za-z0-9_.-]{0,127}$"));

    if (!safeId.match(desktopId).hasMatch())
        return false;

    return QProcess::startDetached(QStringLiteral("/usr/bin/gtk-launch"),
                                   {desktopId});
}

bool ShellBridge::launchTerminal()
{
    if (!QFileInfo::exists(QStringLiteral("/usr/bin/foot")))
        return false;

    return QProcess::startDetached(QStringLiteral("/usr/bin/foot"), {});
}

bool ShellBridge::launchUpdater()
{
    if (!QFileInfo::exists(QStringLiteral("/usr/bin/foot")) ||
        !QFileInfo::exists(QStringLiteral("/usr/bin/mine-update")))
        return false;

    return QProcess::startDetached(QStringLiteral("/usr/bin/foot"),
                                   {QStringLiteral("-e"),
                                    QStringLiteral("/usr/bin/mine-update"),
                                    QStringLiteral("menu")});
}
