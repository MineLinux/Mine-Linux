#include "ShellBridge.h"

#include <QDir>
#include <QFileInfo>
#include <QMap>
#include <QProcess>
#include <QRegularExpression>
#include <QSettings>
#include <QStandardPaths>
#include <QVariantMap>

#include <algorithm>

ShellBridge::ShellBridge(QObject *parent)
    : QObject(parent)
{
    refreshApplications();
}

QVariantList ShellBridge::applications() const
{
    return m_applications;
}

void ShellBridge::refreshApplications()
{
    QMap<QString, QVariantMap> discovered;
    const QStringList directories =
        QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);

    // QStandardPaths returns user-writable locations before system locations.
    // Keep the first occurrence so per-user desktop entries override system ones.
    for (const QString &directory : directories) {
        const QDir applicationsDirectory(directory);
        const QFileInfoList entries = applicationsDirectory.entryInfoList(
            {QStringLiteral("*.desktop")},
            QDir::Files | QDir::Readable,
            QDir::Name);

        for (const QFileInfo &file : entries) {
            const QString desktopId = file.fileName();
            if (discovered.contains(desktopId))
                continue;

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
