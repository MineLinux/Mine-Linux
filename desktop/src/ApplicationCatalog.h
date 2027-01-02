#pragma once

#include <QAbstractListModel>
#include <QStringList>
#include <QVariantList>

class ApplicationCatalog final : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Role {
        DesktopIdRole = Qt::UserRole + 1,
        DisplayNameRole,
        GenericNameRole,
        IconNameRole,
        CategoriesRole,
        KeywordsRole,
        CommentRole
    };
    Q_ENUM(Role)

    explicit ApplicationCatalog(QObject *parent = nullptr);
    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;
    QVariantList snapshot() const;
    void refresh();

    static QVariantList discoverFromDirectories(const QStringList &directories);

private:
    QVariantList m_applications;
};
