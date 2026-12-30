#pragma once

#include <QObject>
#include <QHash>
#include <QStringList>
#include <QVariantList>

class ApplicationCatalog final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList applications READ applications NOTIFY catalogChanged)
    Q_PROPERTY(QStringList favorites READ favorites NOTIFY catalogChanged)
    Q_PROPERTY(QStringList recent READ recent NOTIFY catalogChanged)
public:
    explicit ApplicationCatalog(QObject *parent = nullptr);

    QVariantList applications() const;
    QStringList favorites() const;
    QStringList recent() const;

    Q_INVOKABLE QVariantList search(const QString &query = QString()) const;
    Q_INVOKABLE bool launch(const QString &appId);
    Q_INVOKABLE void toggleFavorite(const QString &appId);
    Q_INVOKABLE void recordRecent(const QString &appId);
    Q_INVOKABLE void refresh();

signals:
    void catalogChanged();
    void launchFailed(const QString &appId, const QString &reason);

private:
    struct Entry {
        QVariantMap metadata;
        QString desktopFile;
        QString exec;
        QString workingDirectory;
    };

    void loadPreferences();
    void savePreferences() const;
    void addBuiltin(const QString &appId, const QString &name,
                    const QString &icon, const QString &description);
    void addDesktopFile(const QString &path);
    bool isFavorite(const QString &appId) const;

    QHash<QString, Entry> m_entries;
    QStringList m_favorites;
    QStringList m_recent;
};
