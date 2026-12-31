#pragma once

#include <QStringList>
#include <QVariantList>

class ApplicationCatalog final
{
public:
    QVariantList discover() const;
    static QVariantList discoverFromDirectories(const QStringList &directories);
};
