#include "ApplicationFilterModel.h"
#include "ApplicationCatalog.h"

ApplicationFilterModel::ApplicationFilterModel(QObject *parent) : QSortFilterProxyModel(parent)
{
    setDynamicSortFilter(true);
    setSortCaseSensitivity(Qt::CaseInsensitive);
}

QString ApplicationFilterModel::searchText() const { return m_searchText; }
void ApplicationFilterModel::setSearchText(const QString &value)
{
    if (m_searchText == value) return;
    m_searchText = value;
    invalidateFilter();
    emit filtersChanged();
}
QString ApplicationFilterModel::category() const { return m_category; }
void ApplicationFilterModel::setCategory(const QString &value)
{
    if (m_category == value) return;
    m_category = value;
    invalidateFilter();
    emit filtersChanged();
}
QStringList ApplicationFilterModel::allowedDesktopIds() const { return m_allowedDesktopIds; }
void ApplicationFilterModel::setAllowedDesktopIds(const QStringList &value)
{
    if (m_allowedDesktopIds == value) return;
    m_allowedDesktopIds = value;
    invalidateFilter();
    emit filtersChanged();
}
bool ApplicationFilterModel::restrictToAllowedIds() const { return m_restrictToAllowedIds; }
void ApplicationFilterModel::setRestrictToAllowedIds(bool value)
{
    if (m_restrictToAllowedIds == value) return;
    m_restrictToAllowedIds = value;
    invalidateFilter();
    emit filtersChanged();
}

bool ApplicationFilterModel::filterAcceptsRow(int row, const QModelIndex &parent) const
{
    if (!sourceModel()) return false;
    const QModelIndex item = sourceModel()->index(row, 0, parent);
    const QString id = sourceModel()->data(item, ApplicationCatalog::DesktopIdRole).toString();
    if (m_restrictToAllowedIds && !m_allowedDesktopIds.contains(id)) return false;

    if (!m_category.isEmpty() && m_category.compare(QStringLiteral("All"), Qt::CaseInsensitive) != 0) {
        const QStringList categories = sourceModel()->data(item, ApplicationCatalog::CategoriesRole).toStringList();
        bool found = false;
        for (const QString &entry : categories)
            if (entry.compare(m_category, Qt::CaseInsensitive) == 0) { found = true; break; }
        if (!found) return false;
    }

    const QString term = m_searchText.trimmed();
    if (term.isEmpty()) return true;
    const QStringList fields {
        sourceModel()->data(item, ApplicationCatalog::DisplayNameRole).toString(),
        sourceModel()->data(item, ApplicationCatalog::GenericNameRole).toString(),
        sourceModel()->data(item, ApplicationCatalog::DesktopIdRole).toString(),
        sourceModel()->data(item, ApplicationCatalog::KeywordsRole).toStringList().join(QLatin1Char(' ')),
        sourceModel()->data(item, ApplicationCatalog::CommentRole).toString()
    };
    for (const QString &field : fields)
        if (field.contains(term, Qt::CaseInsensitive)) return true;
    return false;
}
