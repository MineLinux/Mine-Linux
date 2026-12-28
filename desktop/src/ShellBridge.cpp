#include "ShellBridge.h"

#include <QProcess>
#include <QRegularExpression>

bool ShellBridge::launchDesktopEntry(const QString &desktopId)
{
    static const QRegularExpression safeId(
        QStringLiteral("^[A-Za-z0-9][A-Za-z0-9_.-]{0,127}$"));

    if (!safeId.match(desktopId).hasMatch())
        return false;

    // Pass the desktop ID as a separate argv item; never invoke a shell.
    return QProcess::startDetached(QStringLiteral("/usr/bin/gtk-launch"),
                                   {desktopId});
}
