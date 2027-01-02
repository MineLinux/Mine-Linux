#include "ApplicationFilterModel.h"
#include "ApplicationCatalog.h"

#include <QCoreApplication>
#include <QStandardItemModel>
#include <iostream>

static bool require(bool condition, const char *message)
{
    if (!condition) std::cerr << "FAIL: " << message << '\n';
    return condition;
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    QStandardItemModel source;
    auto add = [&](const QString &id, const QString &name, const QString &generic,
                   const QStringList &categories, const QStringList &keywords) {
        auto *item = new QStandardItem(name);
        item->setData(id, ApplicationCatalog::DesktopIdRole);
        item->setData(name, ApplicationCatalog::DisplayNameRole);
        item->setData(generic, ApplicationCatalog::GenericNameRole);
        item->setData(categories, ApplicationCatalog::CategoriesRole);
        item->setData(keywords, ApplicationCatalog::KeywordsRole);
        item->setData(QString(), ApplicationCatalog::CommentRole);
        source.appendRow(item);
    };
    add("org.example.editor", "Voxel Editor", "Image editor", {"Graphics", "Utility"}, {"pixel", "texture"});
    add("org.example.terminal", "Terminal", "Terminal emulator", {"System"}, {"shell", "command"});
    add("org.example.browser", "Browser", "Web browser", {"Network"}, {"internet"});

    ApplicationFilterModel filter;
    filter.setSourceModel(&source);
    bool ok = true;
    ok &= require(filter.rowCount() == 3, "all applications visible by default");
    filter.setSearchText("texture");
    ok &= require(filter.rowCount() == 1, "search matches keywords");
    filter.setSearchText({});
    filter.setCategory("System");
    ok &= require(filter.rowCount() == 1, "category filter works");
    filter.setCategory("All");
    filter.setRestrictToAllowedIds(true);
    filter.setAllowedDesktopIds({"org.example.browser"});
    ok &= require(filter.rowCount() == 1, "stable desktop ID allowlist works");
    filter.setAllowedDesktopIds({});
    ok &= require(filter.rowCount() == 0, "empty favourites/recent collection is empty");
    if (ok) std::cout << "MineLinux application filter tests passed.\n";
    return ok ? 0 : 1;
}
