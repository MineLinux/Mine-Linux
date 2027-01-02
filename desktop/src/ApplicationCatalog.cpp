#include "ApplicationCatalog.h"

#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QLocale>
#include <QMap>
#include <QMetaType>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QVariantMap>

#include <algorithm>

static QStringList desktopEntryList(const QVariant &value)
{
    QStringList rawValues;
    if (value.metaType().id() == QMetaType::QStringList)
        rawValues = value.toStringList();
    else
        rawValues = {value.toString()};

    QStringList result;
    for (const QString &raw : rawValues) {
        for (const QString &part : raw.split(QLatin1Char(';'), Qt::SkipEmptyParts)) {
            const QString cleaned = part.trimmed();
            if (!cleaned.isEmpty()) result.append(cleaned);
        }
    }
    return result;
}

ApplicationCatalog::ApplicationCatalog(QObject *parent) : QAbstractListModel(parent) {}

int ApplicationCatalog::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_applications.size();
}

QVariant ApplicationCatalog::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_applications.size()) return {};
    const QVariantMap item = m_applications.at(index.row()).toMap();
    switch (role) {
    case DesktopIdRole: return item.value(QStringLiteral("id"));
    case DisplayNameRole: return item.value(QStringLiteral("name"));
    case GenericNameRole: return item.value(QStringLiteral("genericName"));
    case IconNameRole: return item.value(QStringLiteral("icon"));
    case CategoriesRole: return item.value(QStringLiteral("categories"));
    case KeywordsRole: return item.value(QStringLiteral("keywords"));
    case CommentRole: return item.value(QStringLiteral("comment"));
    default: return {};
    }
}

QHash<int, QByteArray> ApplicationCatalog::roleNames() const
{
    return {
        {DesktopIdRole, "desktopId"}, {DisplayNameRole, "displayName"},
        {GenericNameRole, "genericName"}, {IconNameRole, "iconName"},
        {CategoriesRole, "categories"}, {KeywordsRole, "keywords"},
        {CommentRole, "comment"}
    };
}

QVariantList ApplicationCatalog::snapshot() const { return m_applications; }

void ApplicationCatalog::refresh()
{
    const QVariantList updated =
        discoverFromDirectories(QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation));
    if (updated == m_applications) return;
    beginResetModel();
    m_applications = updated;
    endResetModel();
}

QVariantList ApplicationCatalog::discoverFromDirectories(const QStringList &directories)
{
    QMap<QString, QVariantMap> discovered;
    QSet<QString> seenIds;
    static const QRegularExpression safeId(QStringLiteral("^[A-Za-z0-9][A-Za-z0-9_.-]{0,127}$"));
    const QStringList currentDesktops =
        qEnvironmentVariable("XDG_CURRENT_DESKTOP").split(QLatin1Char(':'), Qt::SkipEmptyParts);

    // Search in XDG precedence order. A hidden user file still masks a system file with the same ID.
    for (const QString &directory : directories) {
        QDirIterator iterator(directory, {QStringLiteral("*.desktop")},
                              QDir::Files | QDir::Readable, QDirIterator::Subdirectories);
        while (iterator.hasNext()) {
            const QString path = iterator.next();
            QString desktopId = QDir(directory).relativeFilePath(path);
            if (desktopId.endsWith(QStringLiteral(".desktop"))) desktopId.chop(8);
            desktopId.replace(QLatin1Char('/'), QLatin1Char('-'));
            if (!safeId.match(desktopId).hasMatch() || seenIds.contains(desktopId)) continue;
            seenIds.insert(desktopId);

            QSettings entry(path, QSettings::IniFormat);
            entry.beginGroup(QStringLiteral("Desktop Entry"));
            const QString locale = QLocale::system().name();
            QString name = entry.value(QStringLiteral("Name[") + locale + QLatin1Char(']')).toString();
            if (name.isEmpty())
                name = entry.value(QStringLiteral("Name[") + locale.section(QLatin1Char('_'), 0, 0) + QLatin1Char(']')).toString();
            if (name.isEmpty()) name = entry.value(QStringLiteral("Name")).toString();
            const QString type = entry.value(QStringLiteral("Type"), QStringLiteral("Application")).toString();
            const bool hidden = entry.value(QStringLiteral("Hidden"), false).toBool();
            const bool noDisplay = entry.value(QStringLiteral("NoDisplay"), false).toBool();
            const QString tryExec = entry.value(QStringLiteral("TryExec")).toString().trimmed();
            const QStringList onlyShowIn = desktopEntryList(entry.value(QStringLiteral("OnlyShowIn")));
            const QStringList notShowIn = desktopEntryList(entry.value(QStringLiteral("NotShowIn")));
            const QString genericName = entry.value(QStringLiteral("GenericName")).toString().trimmed();
            const QString icon = entry.value(QStringLiteral("Icon")).toString().trimmed();
            const QString comment = entry.value(QStringLiteral("Comment")).toString().trimmed();
            const QStringList categories = desktopEntryList(entry.value(QStringLiteral("Categories")));
            const QStringList keywords = desktopEntryList(entry.value(QStringLiteral("Keywords")));
            entry.endGroup();

            bool desktopAllowed = onlyShowIn.isEmpty();
            for (const QString &desktop : currentDesktops)
                if (onlyShowIn.contains(desktop)) desktopAllowed = true;
            for (const QString &desktop : currentDesktops)
                if (notShowIn.contains(desktop)) desktopAllowed = false;
            if (!tryExec.isEmpty()) {
                const QFileInfo executableInfo(tryExec);
                const bool executableAvailable = executableInfo.isAbsolute()
                    ? executableInfo.isExecutable()
                    : !QStandardPaths::findExecutable(tryExec).isEmpty();
                if (!executableAvailable) desktopAllowed = false;
            }

            if (type != QStringLiteral("Application") || hidden || noDisplay ||
                !desktopAllowed || name.trimmed().isEmpty()) continue;
            discovered.insert(desktopId, {
                {QStringLiteral("id"), desktopId}, {QStringLiteral("name"), name.trimmed()},
                {QStringLiteral("genericName"), genericName}, {QStringLiteral("icon"), icon},
                {QStringLiteral("categories"), categories}, {QStringLiteral("keywords"), keywords},
                {QStringLiteral("comment"), comment}
            });
        }
    }

    QVariantList applications;
    applications.reserve(discovered.size());
    for (auto it = discovered.cbegin(); it != discovered.cend(); ++it) applications.append(it.value());
    std::sort(applications.begin(), applications.end(), [](const QVariant &left, const QVariant &right) {
        return left.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(
            right.toMap().value(QStringLiteral("name")).toString()) < 0;
    });
    return applications;
}
