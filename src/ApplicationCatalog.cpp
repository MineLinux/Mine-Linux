#include "ApplicationCatalog.h"

#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>
#include <QSettings>
#include <QStandardPaths>
#include <algorithm>
#include <utility>

ApplicationCatalog::ApplicationCatalog(QObject *parent) : QObject(parent)
{
    loadPreferences();
    refresh();
}

void ApplicationCatalog::loadPreferences()
{
    QSettings settings(QStringLiteral("MineLinux"), QStringLiteral("MineDE"));
    m_favorites = settings.value(QStringLiteral("launcher/favorites"),
        QStringList{QStringLiteral("settings"), QStringLiteral("monitor"),
                    QStringLiteral("files"), QStringLiteral("terminal")}).toStringList();
    m_recent = settings.value(QStringLiteral("launcher/recent")).toStringList();
}

void ApplicationCatalog::savePreferences() const
{
    QSettings settings(QStringLiteral("MineLinux"), QStringLiteral("MineDE"));
    settings.setValue(QStringLiteral("launcher/favorites"), m_favorites);
    settings.setValue(QStringLiteral("launcher/recent"), m_recent);
    settings.sync();
}

void ApplicationCatalog::addBuiltin(const QString &appId, const QString &name,
                                    const QString &icon, const QString &description)
{
    Entry entry;
    entry.metadata = {
        {QStringLiteral("appId"), appId},
        {QStringLiteral("name"), name},
        {QStringLiteral("icon"), icon},
        {QStringLiteral("description"), description},
        {QStringLiteral("builtin"), true},
        {QStringLiteral("favorite"), isFavorite(appId)}
    };
    m_entries.insert(appId, entry);
}

void ApplicationCatalog::addDesktopFile(const QString &path)
{
    QSettings desktop(path, QSettings::IniFormat);
    desktop.beginGroup(QStringLiteral("Desktop Entry"));
    const QString type = desktop.value(QStringLiteral("Type")).toString();
    const QString name = desktop.value(QStringLiteral("Name")).toString().trimmed();
    const QString exec = desktop.value(QStringLiteral("Exec")).toString().trimmed();
    const bool hidden = desktop.value(QStringLiteral("Hidden"), false).toBool();
    const bool noDisplay = desktop.value(QStringLiteral("NoDisplay"), false).toBool();
    const bool terminal = desktop.value(QStringLiteral("Terminal"), false).toBool();
    const QString icon = desktop.value(QStringLiteral("Icon")).toString();
    const QString comment = desktop.value(QStringLiteral("Comment")).toString();
    const QString genericName = desktop.value(QStringLiteral("GenericName")).toString();
    const QString tryExec = desktop.value(QStringLiteral("TryExec")).toString();
    const QString workingDirectory = desktop.value(QStringLiteral("Path")).toString();
    desktop.endGroup();

    if (type != QStringLiteral("Application") || name.isEmpty() || exec.isEmpty()
        || hidden || noDisplay || terminal) return;
    if (!tryExec.isEmpty() && QStandardPaths::findExecutable(tryExec).isEmpty()
        && !QFileInfo(tryExec).isExecutable()) return;

    const QString appId = QFileInfo(path).fileName();
    if (m_entries.contains(appId)) return;
    Entry entry;
    entry.desktopFile = path;
    entry.exec = exec;
    entry.workingDirectory = workingDirectory;
    entry.metadata = {
        {QStringLiteral("appId"), appId},
        {QStringLiteral("name"), name},
        {QStringLiteral("icon"), icon},
        {QStringLiteral("description"), comment.isEmpty() ? genericName : comment},
        {QStringLiteral("builtin"), false},
        {QStringLiteral("favorite"), isFavorite(appId)}
    };
    m_entries.insert(appId, entry);
}

void ApplicationCatalog::refresh()
{
    m_entries.clear();
    addBuiltin(QStringLiteral("settings"), QStringLiteral("Mine Settings"),
               QStringLiteral("preferences-system"), QStringLiteral("Customize your desktop and system."));
    addBuiltin(QStringLiteral("monitor"), QStringLiteral("Mine Monitor"),
               QStringLiteral("utilities-system-monitor"), QStringLiteral("View live system resources."));
    addBuiltin(QStringLiteral("files"), QStringLiteral("Mine Explorer"),
               QStringLiteral("system-file-manager"), QStringLiteral("Browse files and mounted locations."));
    addBuiltin(QStringLiteral("terminal"), QStringLiteral("Mine Terminal"),
               QStringLiteral("utilities-terminal"), QStringLiteral("Open a terminal session."));

    QStringList directories{
        QStringLiteral("/usr/share/applications"),
        QDir::homePath() + QStringLiteral("/.local/share/applications")
    };
    const QString dataHome = qEnvironmentVariable("XDG_DATA_HOME");
    if (!dataHome.isEmpty())
        directories.prepend(dataHome + QStringLiteral("/applications"));

    for (const QString &directory : std::as_const(directories)) {
        if (!QDir(directory).exists()) continue;
        QDirIterator it(directory, {QStringLiteral("*.desktop")},
                        QDir::Files, QDirIterator::Subdirectories);
        while (it.hasNext()) addDesktopFile(it.next());
    }

    for (auto it = m_entries.begin(); it != m_entries.end(); ++it)
        it->metadata.insert(QStringLiteral("favorite"), isFavorite(it.key()));
    emit catalogChanged();
}

QVariantList ApplicationCatalog::search(const QString &query) const
{
    const QString needle = query.trimmed();
    struct RankedEntry { int rank; QString name; QVariantMap value; };
    QList<RankedEntry> matches;
    for (auto it = m_entries.cbegin(); it != m_entries.cend(); ++it) {
        const QVariantMap item = it->metadata;
        const QString name = item.value(QStringLiteral("name")).toString();
        const QString description = item.value(QStringLiteral("description")).toString();
        if (!needle.isEmpty()
            && !name.contains(needle, Qt::CaseInsensitive)
            && !description.contains(needle, Qt::CaseInsensitive)
            && !it.key().contains(needle, Qt::CaseInsensitive)) continue;

        int rank = 100000;
        const int favoriteIndex = m_favorites.indexOf(it.key());
        const int recentIndex = m_recent.indexOf(it.key());
        if (favoriteIndex >= 0) rank = favoriteIndex;
        else if (recentIndex >= 0) rank = 1000 + recentIndex;
        matches.append({rank, name, item});
    }
    std::sort(matches.begin(), matches.end(), [](const RankedEntry &a, const RankedEntry &b) {
        if (a.rank != b.rank) return a.rank < b.rank;
        return a.name.compare(b.name, Qt::CaseInsensitive) < 0;
    });

    QVariantList result;
    result.reserve(matches.size());
    for (const auto &entry : matches) result.append(entry.value);
    return result;
}

QVariantList ApplicationCatalog::applications() const { return search(); }
QStringList ApplicationCatalog::favorites() const { return m_favorites; }
QStringList ApplicationCatalog::recent() const { return m_recent; }
bool ApplicationCatalog::isFavorite(const QString &appId) const { return m_favorites.contains(appId); }

void ApplicationCatalog::toggleFavorite(const QString &appId)
{
    if (!m_entries.contains(appId)) return;
    if (m_favorites.contains(appId)) m_favorites.removeAll(appId);
    else m_favorites.prepend(appId);
    while (m_favorites.size() > 24) m_favorites.removeLast();
    savePreferences();
    refresh();
}

bool ApplicationCatalog::launch(const QString &appId)
{
    const auto it = m_entries.constFind(appId);
    if (it == m_entries.cend() || it->metadata.value(QStringLiteral("builtin")).toBool())
        return false;

    QStringList arguments = QProcess::splitCommand(it->exec);
    if (arguments.isEmpty()) {
        emit launchFailed(appId, QStringLiteral("The desktop entry has no executable command."));
        return false;
    }
    const QString program = arguments.takeFirst();
    static const QRegularExpression fieldCode(QStringLiteral("%[fFuUdDnNickvm]"));
    for (QString &argument : arguments) {
        argument.remove(fieldCode);
        argument.replace(QStringLiteral("%%"), QStringLiteral("%"));
    }
    arguments.erase(std::remove_if(arguments.begin(), arguments.end(),
        [](const QString &value) { return value.isEmpty(); }), arguments.end());

    const QString executable = QStandardPaths::findExecutable(program);
    if (executable.isEmpty() && !QFileInfo(program).isExecutable()) {
        emit launchFailed(appId, QStringLiteral("The application executable is not installed or not executable."));
        return false;
    }
    const QString workingDirectory = it->workingDirectory.isEmpty()
        ? QDir::homePath() : it->workingDirectory;
    if (!QProcess::startDetached(executable.isEmpty() ? program : executable,
                                 arguments, workingDirectory)) {
        emit launchFailed(appId, QStringLiteral("The application process could not be started."));
        return false;
    }

    recordRecent(appId);
    return true;
}

void ApplicationCatalog::recordRecent(const QString &appId)
{
    if (!m_entries.contains(appId)) return;
    m_recent.removeAll(appId);
    m_recent.prepend(appId);
    while (m_recent.size() > 12) m_recent.removeLast();
    savePreferences();
    emit catalogChanged();
}
