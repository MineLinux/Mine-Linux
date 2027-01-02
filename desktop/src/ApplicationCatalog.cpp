#include "ApplicationCatalog.h"

#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QFile>
#include <QTextStream>
#include <QStringConverter>
#include <QLocale>
#include <QMap>
#include <QMetaType>
#include <QRegularExpression>
#include <QSet>
#include <QStandardPaths>
#include <QVariantMap>

#include <algorithm>

static QString desktopEntryUnescape(QString value)
{
    QString result;
    for (qsizetype i = 0; i < value.size(); ++i) {
        if (value.at(i) != QLatin1Char('\\') || i + 1 >= value.size()) {
            result.append(value.at(i));
            continue;
        }
        const QChar escaped = value.at(++i);
        if (escaped == QLatin1Char('s')) result.append(QLatin1Char(' '));
        else if (escaped == QLatin1Char('n')) result.append(QLatin1Char('\n'));
        else if (escaped == QLatin1Char('t')) result.append(QLatin1Char('\t'));
        else if (escaped == QLatin1Char('r')) result.append(QLatin1Char('\r'));
        else if (escaped == QLatin1Char('\\') || escaped == QLatin1Char(';')) result.append(escaped);
        else { result.append(QLatin1Char('\\')); result.append(escaped); }
    }
    return result;
}

static QMap<QString, QString> readDesktopEntryKeys(const QString &path)
{
    QFile file(path);
    QMap<QString, QString> values;
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) return values;
    QTextStream stream(&file);
    stream.setEncoding(QStringConverter::Utf8);
    bool inDesktopEntry = false;
    while (!stream.atEnd()) {
        const QString line = stream.readLine();
        const QString trimmed = line.trimmed();
        if (trimmed.startsWith(QLatin1Char('[')) && trimmed.endsWith(QLatin1Char(']'))) {
            inDesktopEntry = trimmed == QStringLiteral("[Desktop Entry]");
            continue;
        }
        if (!inDesktopEntry || trimmed.isEmpty() || trimmed.startsWith(QLatin1Char('#'))) continue;
        const qsizetype equals = line.indexOf(QLatin1Char('='));
        if (equals <= 0) continue;
        const QString key = line.left(equals).trimmed();
        if (!key.isEmpty()) values.insert(key, line.mid(equals + 1));
    }
    return values;
}

static QStringList desktopEntryList(const QString &rawValue)
{
    // An empty value is an empty list. A trailing semicolon terminates the
    // final item; consecutive separators still represent intentional empties.
    if (rawValue.isEmpty()) return {};

    QStringList result;
    QString item;
    bool escaped = false;
    for (const QChar ch : rawValue) {
        if (escaped) { item.append(QLatin1Char('\\')); item.append(ch); escaped = false; }
        else if (ch == QLatin1Char('\\')) escaped = true;
        else if (ch == QLatin1Char(';')) { result.append(desktopEntryUnescape(item)); item.clear(); }
        else item.append(ch);
    }
    if (escaped) item.append(QLatin1Char('\\'));
    if (!item.isEmpty() || !rawValue.endsWith(QLatin1Char(';')))
        result.append(desktopEntryUnescape(item));
    return result;
}

static QString localizedDesktopRawValue(const QMap<QString, QString> &values,
                                        const QString &key, const QLocale &locale)
{
    const QString full = locale.name();
    const QString language = full.section(QLatin1Char('_'), 0, 0);
    const QStringList candidates = {
        key + QLatin1Char('[') + full + QLatin1Char(']'),
        key + QLatin1Char('[') + language + QLatin1Char(']'),
        key
    };
    for (const QString &candidate : candidates) {
        const auto it = values.constFind(candidate);
        if (it != values.cend()) return it.value();
    }
    return {};
}

static QString localizedDesktopValue(const QMap<QString, QString> &values,
                                     const QString &key, const QLocale &locale)
{
    return desktopEntryUnescape(localizedDesktopRawValue(values, key, locale));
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
        const QString root = QDir(directory).absolutePath();
        const QDir rootDirectory(root);
        // Do not constrain the iterator with a name filter: recurse through
        // every directory and filter desktop-entry suffixes in the loop below.
        // This also keeps traversal independent of filesystem name-filter quirks.
        QDirIterator iterator(root, QDir::Files | QDir::Readable,
                              QDirIterator::Subdirectories);
        while (iterator.hasNext()) {
            const QString path = iterator.next();
            if (!path.endsWith(QStringLiteral(".desktop"), Qt::CaseInsensitive)) continue;
            QString desktopId = rootDirectory.relativeFilePath(path);
            if (desktopId.endsWith(QStringLiteral(".desktop"))) desktopId.chop(8);
            desktopId.replace(QLatin1Char('/'), QLatin1Char('-'));
            if (!safeId.match(desktopId).hasMatch() || seenIds.contains(desktopId)) continue;
            seenIds.insert(desktopId);

            const QMap<QString, QString> raw = readDesktopEntryKeys(path);
            const auto value = [&raw](const QString &key, const QString &fallback = QString()) {
                const auto it = raw.constFind(key);
                return it == raw.cend() ? fallback : desktopEntryUnescape(it.value());
            };
            const QLocale locale;
            const QString name = localizedDesktopValue(raw, QStringLiteral("Name"), locale);
            const QString type = value(QStringLiteral("Type"), QStringLiteral("Application")).trimmed();
            const bool hidden = value(QStringLiteral("Hidden")).trimmed().compare(QStringLiteral("true"), Qt::CaseInsensitive) == 0;
            const bool noDisplay = value(QStringLiteral("NoDisplay")).trimmed().compare(QStringLiteral("true"), Qt::CaseInsensitive) == 0;
            const QString tryExec = value(QStringLiteral("TryExec")).trimmed();
            const QStringList onlyShowIn = desktopEntryList(raw.value(QStringLiteral("OnlyShowIn")));
            const QStringList notShowIn = desktopEntryList(raw.value(QStringLiteral("NotShowIn")));
            const QString genericName = localizedDesktopValue(raw, QStringLiteral("GenericName"), locale).trimmed();
            const QString icon = value(QStringLiteral("Icon")).trimmed();
            const QString comment = localizedDesktopValue(raw, QStringLiteral("Comment"), locale).trimmed();
            const QStringList categories = desktopEntryList(raw.value(QStringLiteral("Categories")));
            // Keywords is a localized string list; select the locale before splitting so
            // escaped semicolons remain data rather than becoming separators.
            const QStringList keywords =
                desktopEntryList(localizedDesktopRawValue(raw, QStringLiteral("Keywords"), locale));

            bool desktopAllowed = onlyShowIn.isEmpty();
            for (const QString &desktop : currentDesktops)
                if (onlyShowIn.contains(desktop)) desktopAllowed = true;
            for (const QString &desktop : currentDesktops)
                if (notShowIn.contains(desktop)) desktopAllowed = false;
            if (!tryExec.isEmpty()) {
                const QFileInfo executableInfo(tryExec);
                const bool executableAvailable = executableInfo.isAbsolute()
                    ? (executableInfo.isFile() && executableInfo.isExecutable())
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
