#pragma once

#include <QSortFilterProxyModel>
#include <QStringList>

class ApplicationFilterModel final : public QSortFilterProxyModel
{
    Q_OBJECT
    Q_PROPERTY(QString searchText READ searchText WRITE setSearchText NOTIFY filtersChanged)
    Q_PROPERTY(QString category READ category WRITE setCategory NOTIFY filtersChanged)
    Q_PROPERTY(QStringList allowedDesktopIds READ allowedDesktopIds WRITE setAllowedDesktopIds NOTIFY filtersChanged)
    Q_PROPERTY(bool restrictToAllowedIds READ restrictToAllowedIds WRITE setRestrictToAllowedIds NOTIFY filtersChanged)
public:
    explicit ApplicationFilterModel(QObject *parent = nullptr);
    QString searchText() const;
    void setSearchText(const QString &value);
    QString category() const;
    void setCategory(const QString &value);
    QStringList allowedDesktopIds() const;
    void setAllowedDesktopIds(const QStringList &value);
    bool restrictToAllowedIds() const;
    void setRestrictToAllowedIds(bool value);

signals:
    void filtersChanged();

protected:
    bool filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const override;

private:
    QString m_searchText;
    QString m_category;
    QStringList m_allowedDesktopIds;
    bool m_restrictToAllowedIds = false;
};
