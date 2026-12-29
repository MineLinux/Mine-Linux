#include "ShellBridge.h"

#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>

bool ShellBridge::launchDesktopEntry(const QString &desktopId)
{
    static const QRegularExpression safeId(
        QStringLiteral("^[A-Za-z0-9][A-Za-z0-9_.-]{0,127}$"));

    if (!safeId.match(desktopId).hasMatch())
        return false;

    return QProcess::startDetached(QStringLiteral("/usr/bin/gtk-launch"),
                                   {desktopId});
}

bool ShellBridge::launchTerminal()
{
    if (!QFileInfo::exists(QStringLiteral("/usr/bin/foot")))
        return false;

    return QProcess::startDetached(QStringLiteral("/usr/bin/foot"), {});
}

bool ShellBridge::launchUpdater()
{
    if (!QFileInfo::exists(QStringLiteral("/usr/bin/foot")) ||
        !QFileInfo::exists(QStringLiteral("/usr/bin/mine-update")))
        return false;

    return QProcess::startDetached(QStringLiteral("/usr/bin/foot"),
                                   {QStringLiteral("-e"),
                                    QStringLiteral("/usr/bin/mine-update"),
                                    QStringLiteral("menu")});
}
