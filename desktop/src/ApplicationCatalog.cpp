#include "ApplicationCatalog.h"

#include <QDir>
#include <QFileInfo>
#include <QMap>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QVariantMap>

#include <algorithm>

QVariantList ApplicationCatalog::discover() const
{
    return discoverFromDirectories(
        QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation));
}

QVariantList ApplicationCatalog::discoverFromDirectories(const QStringList &directories)
{
    QMap<QString, QVariantMap> discovered;
    QSet<QString> seenIds;
    static const QRegularExpression safeDesktopId(
        QStringLiteral("^[A-Za-z0-9][A-Za-z0-9_.-]{0,127}$"));

    // Search in precedence order: user entries shadow system entries with the same ID.
    for (const QString &directory : directories) {
        const QDir applicationsDirectory(directory);
        const QFileInfoList entries = applicationsDirectory.entryInfoList(
            {QStringLiteral("*.desktop")}, QDir::Files | QDir::Readable, QDir::Name);

        for (const QFileInfo &file : entries) {
            QString desktopId = file.fileName();
            if (desktopId.endsWith(QStringLiteral(".desktop")))
                desktopId.chop(8);
            if (!safeDesktopId.match(desktopId).hasMatch())
                continue;
            if (seenIds.contains(desktopId))
                continue;
            seenIds.insert(desktopId);

            QSettings desktopEntry(file.absoluteFilePath(), QSettings::IniFormat);
            desktopEntry.beginGroup(QStringLiteral("Desktop Entry"));
            const QString type = desktopEntry.value(
                QStringLiteral("Type"), QStringLiteral("Application")).toString();
            const bool hidden = desktopEntry.value(QStringLiteral("Hidden"), false).toBool();
            const bool noDisplay = desktopEntry.value(QStringLiteral("NoDisplay"), false).toBool();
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

    QVariantList applications;
    applications.reserve(discovered.size());
    for (auto it = discovered.cbegin(); it != discovered.cend(); ++it)
        applications.append(it.value());

    std::sort(applications.begin(), applications.end(),
              [](const QVariant &left, const QVariant &right) {
        return left.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(
                   right.toMap().value(QStringLiteral("name")).toString()) < 0;
    });
    return applications;
}
