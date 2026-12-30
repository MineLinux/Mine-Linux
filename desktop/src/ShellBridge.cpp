#include "ShellBridge.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QMap>
#include <QProcess>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QTextStream>
#include <QThread>
#include <QVariantMap>

#include <algorithm>
#include <functional>

ShellBridge::ShellBridge(QObject *parent) : QObject(parent)
{
    m_serviceStatus = {
        {QStringLiteral("network"), QVariantMap{{"available", false}, {"wifiEnabled", false}, {"state", "checking"}}},
        {QStringLiteral("audio"), QVariantMap{{"available", false}, {"volume", 0}, {"muted", false}}},
        {QStringLiteral("bluetooth"), QVariantMap{{"available", false}, {"powered", false}}},
        {QStringLiteral("display"), QVariantMap{{"available", false}, {"outputs", 0}}}
    };
    connect(&m_statsTimer, &QTimer::timeout, this, &ShellBridge::refreshSystemStats);
    m_statsTimer.setInterval(2000); m_statsTimer.start();
    connect(&m_serviceTimer, &QTimer::timeout, this, &ShellBridge::refreshServiceStatus);
    m_serviceTimer.setInterval(8000); m_serviceTimer.start();
    connect(&m_displayRollbackTimer, &QTimer::timeout, this, &ShellBridge::rollbackDisplayConfiguration);
    refreshApplications(); refreshSystemStats(); refreshServiceStatus();
}
QVariantList ShellBridge::applications() const { return m_applications; }
QVariantMap ShellBridge::systemStats() const { return m_systemStats; }
QVariantMap ShellBridge::serviceStatus() const { return m_serviceStatus; }
QVariantList ShellBridge::networkConnections() const { return m_networkConnections; }
QVariantList ShellBridge::bluetoothDevices() const { return m_bluetoothDevices; }
QVariantList ShellBridge::displayOutputs() const { return m_displayOutputs; }
QVariantMap ShellBridge::audioStatus() const { return m_audioStatus; }
bool ShellBridge::displayChangePending() const { return m_displayChangePending; }

void ShellBridge::setServiceValue(const QString &key, const QVariant &value)
{
    if (m_serviceStatus.value(key) == value) return;
    m_serviceStatus.insert(key, value); emit serviceStatusChanged();
}
void ShellBridge::runCommand(const QString &program, const QStringList &arguments, CommandCallback callback)
{
    const QString executable = QStandardPaths::findExecutable(program);
    if (executable.isEmpty()) { callback(false, {}, program + " is not installed"); return; }
    auto *process = new QProcess(this);
    process->setProgram(executable); process->setArguments(arguments);
    connect(process, &QProcess::finished, this,
        [process, callback](int code, QProcess::ExitStatus status) {
            const QString out = QString::fromLocal8Bit(process->readAllStandardOutput()).trimmed();
            const QString err = QString::fromLocal8Bit(process->readAllStandardError()).trimmed();
            callback(status == QProcess::NormalExit && code == 0, out,
                     err.isEmpty() ? QString("command exited with status %1").arg(code) : err);
            process->deleteLater();
        });
    connect(process, &QProcess::errorOccurred, this, [process, callback](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) { callback(false, {}, "Could not start command"); process->deleteLater(); }
    });
    process->start();
    QTimer::singleShot(6000, process, [process]() { if (process->state() != QProcess::NotRunning) process->kill(); });
}
void ShellBridge::runServiceCommand(const QString &key, const QString &program,
                                    const QStringList &arguments, const QString &successValue)
{
    runCommand(program, arguments, [this, key, successValue](bool ok, const QString &out, const QString &err) {
        setServiceValue(key, QVariantMap{{"available", ok}, {"summary", ok ? (out.isEmpty() ? successValue : out) : err.left(160)}});
    });
}
void ShellBridge::refreshServiceStatus()
{
    runCommand("nmcli", {"-t", "-f", "WIFI,STATE", "general"}, [this](bool ok, const QString &out, const QString &err) {
        const QStringList f = out.split('\n');
        const QString wifi = f.value(0).section(':', 0, 0);
        const QString state = f.value(0).section(':', 1, 1);
        setServiceValue("network", QVariantMap{{"available",ok},{"wifiEnabled",wifi=="enabled"},{"state",state.isEmpty()?(ok?"unknown":err.left(100)):state}});
    });
    runCommand("wpctl", {"get-volume", "@DEFAULT_AUDIO_SINK@"}, [this](bool ok, const QString &out, const QString &err) { updateAudioStatus(ok ? out : err); });
    runCommand("bluetoothctl", {"show"}, [this](bool ok, const QString &out, const QString &err) {
        const bool powered = out.contains("Powered: yes");
        setServiceValue("bluetooth", QVariantMap{{"available",ok},{"powered",powered},{"summary",ok?(powered?"Powered on":"Powered off"):err.left(120)}});
    });
    refreshNetworkConnections(); refreshBluetoothDevices(); refreshDisplayOutputs();
}
void ShellBridge::updateAudioStatus(const QString &output)
{
    static const QRegularExpression re(QStringLiteral("Volume:\\s*([0-9.]+)(?:\\s+\\[(MUTED)\\])?"));
    const auto match = re.match(output);
    const bool ok = match.hasMatch();
    const double volume = ok ? match.captured(1).toDouble() : 0.0;
    const bool muted = ok && match.captured(2) == "MUTED";
    const QVariantMap next{{"available",ok},{"volume",qBound(0,qRound(volume*100.0),150)},{"muted",muted},{"summary",ok?QString("%1% · %2").arg(qRound(volume*100)).arg(muted?"muted":"unmuted"):output.left(120)}};
    if (next != m_audioStatus) { m_audioStatus = next; emit audioStatusChanged(); }
    setServiceValue("audio", next);
}
void ShellBridge::refreshNetworkConnections()
{
    runCommand("nmcli", {"-t", "--escape", "yes", "-f", "UUID,NAME,TYPE", "connection", "show"},
      [this](bool ok,const QString &out,const QString &) {
        QVariantList rows;
        if (ok) for (const QString &line : out.split('\n',Qt::SkipEmptyParts)) {
            const QStringList fields=line.split(QRegularExpression(QStringLiteral("(?<!\\\\):")));
            if(fields.size()<3) continue;
            QString name=fields.at(1); name.replace("\\:",":"); name.replace("\\\\","\\");
            rows.append(QVariantMap{{"uuid",fields.at(0)},{"name",name},{"type",fields.at(2)}});
        }
        if(rows!=m_networkConnections){m_networkConnections=rows;emit networkConnectionsChanged();}
      });
}
void ShellBridge::refreshBluetoothDevices()
{
    runCommand("bluetoothctl", {"devices"}, [this](bool ok,const QString &out,const QString &) {
        QVariantList rows;
        static const QRegularExpression mac("^(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$");
        if(ok) for(const QString &line:out.split('\n',Qt::SkipEmptyParts)) {
            const QString address=line.section(' ',1,1);
            const QString name=line.section(' ',2).trimmed();
            if(mac.match(address).hasMatch()) rows.append(QVariantMap{{"address",address},{"name",name}});
        }
        if(rows!=m_bluetoothDevices){m_bluetoothDevices=rows;emit bluetoothDevicesChanged();}
      });
}
void ShellBridge::refreshDisplayOutputs()
{
    runCommand("wlr-randr", {}, [this](bool ok,const QString &out,const QString &err) {
        QVariantList rows; QVariantMap current;
        auto flush=[&]() { if(!current.isEmpty()) rows.append(current); current.clear(); };
        if(ok) for(const QString &line:out.split('\n')) {
            if(!line.startsWith(' ') && !line.trimmed().isEmpty()) {
                flush(); const QString name=line.section(' ',0,0);
                current={{"name",name},{"modes",QVariantList{}},{"connected",true},{"scale",1.0},{"currentMode",QString{}}};
            } else if(!current.isEmpty() && line.trimmed().startsWith("Scale:")) {
                current["scale"]=line.section(':',1).trimmed().toDouble();
            } else if(!current.isEmpty() && line.contains(" Hz")) {
                const QString mode=line.trimmed().section(' ',0,0);
                QVariantList modes=current["modes"].toList();
                modes.append(mode); current["modes"]=modes;
                if(line.contains("(current)")) current["currentMode"]=mode;
            }
        }
        flush();
        if(rows!=m_displayOutputs){m_displayOutputs=rows;emit displayOutputsChanged();}
        setServiceValue("display",QVariantMap{{"available",ok},{"outputs",rows.size()},{"summary",ok?QString("%1 output(s) detected").arg(rows.size()):err.left(120)}});
      });
}
void ShellBridge::setWifiEnabled(bool enabled)
{
    runServiceCommand("network","nmcli",{"radio","wifi",enabled?"on":"off"}); QTimer::singleShot(700,this,&ShellBridge::refreshServiceStatus);
}
void ShellBridge::connectNetwork(const QString &uuid)
{
    static const QRegularExpression valid("^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$");
    if(!valid.match(uuid).hasMatch()) return;
    runServiceCommand("network","nmcli",{"connection","up","uuid",uuid},"Connection request sent");
    QTimer::singleShot(1200,this,&ShellBridge::refreshServiceStatus);
}
void ShellBridge::setBluetoothEnabled(bool enabled)
{
    runServiceCommand("bluetooth","bluetoothctl",{"power",enabled?"on":"off"}); QTimer::singleShot(700,this,&ShellBridge::refreshServiceStatus);
}
void ShellBridge::startBluetoothDiscovery()
{
    runServiceCommand("bluetooth","bluetoothctl",{"scan","on"},"Scanning for Bluetooth devices");
    QTimer::singleShot(15000,this,&ShellBridge::stopBluetoothDiscovery);
    QTimer::singleShot(3000,this,&ShellBridge::refreshBluetoothDevices);
}
void ShellBridge::stopBluetoothDiscovery()
{
    runServiceCommand("bluetooth","bluetoothctl",{"scan","off"},"Bluetooth scan stopped");
    refreshBluetoothDevices();
}
void ShellBridge::connectBluetoothDevice(const QString &address)
{
    static const QRegularExpression mac("^(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$");
    if(!mac.match(address).hasMatch()) return;
    runServiceCommand("bluetooth","bluetoothctl",{"connect",address},"Bluetooth connect requested");
}
void ShellBridge::pairBluetoothDevice(const QString &address)
{
    static const QRegularExpression mac("^(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$");
    if(!mac.match(address).hasMatch()) return;
    runServiceCommand("bluetooth","bluetoothctl",{"pair",address},"Bluetooth pairing requested");
}
void ShellBridge::disconnectBluetoothDevice(const QString &address)
{
    static const QRegularExpression mac("^(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$");
    if(!mac.match(address).hasMatch()) return;
    runServiceCommand("bluetooth","bluetoothctl",{"disconnect",address},"Bluetooth disconnect requested");
}
void ShellBridge::setAudioMuted(bool muted)
{
    runServiceCommand("audio","wpctl",{"set-mute","@DEFAULT_AUDIO_SINK@",muted?"1":"0"}); QTimer::singleShot(500,this,&ShellBridge::refreshServiceStatus);
}
void ShellBridge::setAudioVolume(int percent)
{
    runServiceCommand("audio","wpctl",{"set-volume","@DEFAULT_AUDIO_SINK@",QString::number(qBound(0,percent,100)/100.0,'f',2)}); QTimer::singleShot(500,this,&ShellBridge::refreshServiceStatus);
}
void ShellBridge::applyDisplayConfiguration(const QString &output,const QString &mode,double scale)
{
    static const QRegularExpression safeName("^[A-Za-z0-9_.:-]{1,64}$");
    static const QRegularExpression safeMode("^[0-9]{3,5}x[0-9]{3,5}@[0-9.]+Hz$|^[0-9]{3,5}x[0-9]{3,5}$");
    if(m_displayChangePending || !safeName.match(output).hasMatch() || !safeMode.match(mode).hasMatch() || scale<0.5 || scale>3.0) return;
    for(const QVariant &v:m_displayOutputs) {
        const QVariantMap item=v.toMap();
        if(item["name"].toString()==output) {
            m_previousDisplayConfiguration={{"output",output},{"mode",item["currentMode"]},{"scale",item["scale"]}};
            break;
        }
    }
    if(m_previousDisplayConfiguration.isEmpty() || m_previousDisplayConfiguration["mode"].toString().isEmpty()) return;
    m_displayChangePending=true; emit displayChangePendingChanged();
    runCommand("wlr-randr",{"--output",output,"--mode",mode,"--scale",QString::number(scale,'f',2)},
      [this](bool ok,const QString &,const QString &) {
        if(!ok) rollbackDisplayConfiguration();
        else { m_displayRollbackTimer.start(15000); refreshDisplayOutputs(); }
      });
}
void ShellBridge::confirmDisplayConfiguration()
{
    if(!m_displayChangePending) return;
    m_displayRollbackTimer.stop(); m_displayChangePending=false; m_previousDisplayConfiguration.clear(); emit displayChangePendingChanged();
}
void ShellBridge::rollbackDisplayConfiguration()
{
    if(!m_displayChangePending) return;
    const QString output=m_previousDisplayConfiguration["output"].toString();
    const QString mode=m_previousDisplayConfiguration["mode"].toString();
    const double scale=m_previousDisplayConfiguration["scale"].toDouble();
    m_displayChangePending=false; emit displayChangePendingChanged();
    m_previousDisplayConfiguration.clear();
    if(!output.isEmpty() && !mode.isEmpty())
        runCommand("wlr-randr",{"--output",output,"--mode",mode,"--scale",QString::number(scale,'f',2)},[](bool,const QString &,const QString &){});
    refreshDisplayOutputs();
}
void ShellBridge::refreshApplications()
{
    QMap<QString, QVariantMap> discovered;
    QSet<QString> seenIds;
    const QStringList directories =
        QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation);

    for (const QString &directory : directories) {
        const QDir applicationsDirectory(directory);
        const QFileInfoList entries = applicationsDirectory.entryInfoList(
            {QStringLiteral("*.desktop")}, QDir::Files | QDir::Readable, QDir::Name);
        for (const QFileInfo &file : entries) {
            QString desktopId = file.fileName();
            if (desktopId.endsWith(QStringLiteral(".desktop")))
                desktopId.chop(8);
            if (seenIds.contains(desktopId))
                continue;
            seenIds.insert(desktopId);

            QSettings desktopEntry(file.absoluteFilePath(), QSettings::IniFormat);
            desktopEntry.beginGroup(QStringLiteral("Desktop Entry"));
            const QString type = desktopEntry.value(QStringLiteral("Type"), QStringLiteral("Application")).toString();
            const bool hidden = desktopEntry.value(QStringLiteral("Hidden"), false).toBool();
            const bool noDisplay = desktopEntry.value(QStringLiteral("NoDisplay"), false).toBool();
            const QString name = desktopEntry.value(QStringLiteral("Name")).toString().trimmed();
            const QString icon = desktopEntry.value(QStringLiteral("Icon")).toString().trimmed();
            desktopEntry.endGroup();

            if (type != QStringLiteral("Application") || hidden || noDisplay || name.isEmpty())
                continue;
            discovered.insert(desktopId, {
                {QStringLiteral("id"), desktopId},
                {QStringLiteral("name"), name},
                {QStringLiteral("icon"), icon}
            });
        }
    }

    QVariantList updated;
    updated.reserve(discovered.size());
    for (auto it = discovered.cbegin(); it != discovered.cend(); ++it)
        updated.append(it.value());
    std::sort(updated.begin(), updated.end(), [](const QVariant &left, const QVariant &right) {
        return left.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(
                   right.toMap().value(QStringLiteral("name")).toString()) < 0;
    });
    if (updated == m_applications)
        return;
    m_applications = updated;
    emit applicationsChanged();
}

void ShellBridge::refreshSystemStats()
{
    QFile statFile(QStringLiteral("/proc/stat"));
    quint64 total = 0;
    quint64 idle = 0;
    if (statFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream stream(&statFile);
        const QStringList fields = stream.readLine().simplified().split(QLatin1Char(' '));
        if (fields.size() >= 5 && fields.first() == QStringLiteral("cpu")) {
            for (qsizetype i = 1; i < fields.size(); ++i) {
                bool ok = false;
                const quint64 value = fields.at(i).toULongLong(&ok);
                if (ok) total += value;
                if (ok && (i == 4 || i == 5)) idle += value;
            }
        }
    }
    int cpuPercent = 0;
    if (m_previousCpuTotal > 0 && total > m_previousCpuTotal) {
        const quint64 totalDelta = total - m_previousCpuTotal;
        const quint64 idleDelta = idle >= m_previousCpuIdle ? idle - m_previousCpuIdle : 0;
        cpuPercent = static_cast<int>(100.0 * static_cast<double>(totalDelta - qMin(totalDelta, idleDelta)) /
                                      static_cast<double>(totalDelta));
    }
    if (total > 0) { m_previousCpuTotal = total; m_previousCpuIdle = idle; }

    quint64 memoryTotalKiB = 0, memoryAvailableKiB = 0;
    QFile memoryFile(QStringLiteral("/proc/meminfo"));
    if (memoryFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream stream(&memoryFile);
        while (!stream.atEnd()) {
            const QString line = stream.readLine();
            if (line.startsWith(QStringLiteral("MemTotal:")))
                memoryTotalKiB = line.split(QRegularExpression(QStringLiteral("\\s+"))).value(1).toULongLong();
            else if (line.startsWith(QStringLiteral("MemAvailable:")))
                memoryAvailableKiB = line.split(QRegularExpression(QStringLiteral("\\s+"))).value(1).toULongLong();
            if (memoryTotalKiB && memoryAvailableKiB) break;
        }
    }
    double uptimeSeconds = 0.0;
    QFile uptimeFile(QStringLiteral("/proc/uptime"));
    if (uptimeFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QTextStream stream(&uptimeFile);
        stream >> uptimeSeconds;
    }
    const quint64 usedKiB = memoryTotalKiB > memoryAvailableKiB ? memoryTotalKiB - memoryAvailableKiB : 0;
    const int memoryPercent = memoryTotalKiB ? static_cast<int>((100 * usedKiB) / memoryTotalKiB) : 0;
    const QVariantMap updated {
        {QStringLiteral("cpuPercent"), cpuPercent},
        {QStringLiteral("logicalCores"), qMax(1, QThread::idealThreadCount())},
        {QStringLiteral("memoryUsedMiB"), static_cast<qulonglong>(usedKiB / 1024)},
        {QStringLiteral("memoryTotalMiB"), static_cast<qulonglong>(memoryTotalKiB / 1024)},
        {QStringLiteral("memoryPercent"), memoryPercent},
        {QStringLiteral("uptimeSeconds"), static_cast<qulonglong>(uptimeSeconds)}
    };
    if (updated != m_systemStats) { m_systemStats = updated; emit systemStatsChanged(); }
}

bool ShellBridge::launchDesktopEntry(const QString &desktopId)
{
    static const QRegularExpression safeId(QStringLiteral("^[A-Za-z0-9][A-Za-z0-9_.-]{0,127}$"));
    if (!safeId.match(desktopId).hasMatch()) return false;
    return QProcess::startDetached(QStringLiteral("/usr/bin/gtk-launch"), {desktopId});
}

bool ShellBridge::launchTerminal()
{
    if (!QFileInfo::exists(QStringLiteral("/usr/bin/foot"))) return false;
    return QProcess::startDetached(QStringLiteral("/usr/bin/foot"), {});
}

bool ShellBridge::launchUpdater()
{
    if (!QFileInfo::exists(QStringLiteral("/usr/bin/foot")) ||
        !QFileInfo::exists(QStringLiteral("/usr/bin/mine-update"))) return false;
    return QProcess::startDetached(QStringLiteral("/usr/bin/foot"),
                                   {QStringLiteral("-e"), QStringLiteral("/usr/bin/mine-update"),
                                    QStringLiteral("menu")});
}

QString ShellBridge::welcomeSettingsStatus() const
{
    return m_welcomeSettingsStatus;
}

void ShellBridge::applyWelcomeSettings(const QString &locale, const QString &keyboard, const QString &timezone)
{
    static const QSet<QString> allowedLocales {
        QStringLiteral("en_US.UTF-8"), QStringLiteral("en_GB.UTF-8"),
        QStringLiteral("hi_IN.UTF-8"), QStringLiteral("ml_IN.UTF-8"),
        QStringLiteral("ta_IN.UTF-8"), QStringLiteral("bn_IN.UTF-8")
    };
    static const QSet<QString> allowedKeyboards {
        QStringLiteral("Default"), QStringLiteral("English (US)"), QStringLiteral("English (UK)"),
        QStringLiteral("Malayalam"), QStringLiteral("Hindi"), QStringLiteral("Tamil")
    };
    static const QSet<QString> allowedTimezones {
        QStringLiteral("System default"), QStringLiteral("Asia/Kolkata"),
        QStringLiteral("UTC"), QStringLiteral("Europe/London"),
        QStringLiteral("America/New_York"), QStringLiteral("Asia/Tokyo")
    };
    if (!allowedLocales.contains(locale) || !allowedKeyboards.contains(keyboard) ||
        !allowedTimezones.contains(timezone)) {
        m_welcomeSettingsStatus = QStringLiteral("One or more setup choices are not supported.");
        emit welcomeSettingsStatusChanged();
        return;
    }
    const QString helper = QStringLiteral("/usr/lib/minelinux/apply-welcome-settings");
    if (!QFileInfo(helper).isExecutable()) {
        m_welcomeSettingsStatus = QStringLiteral("The system settings helper is not installed.");
        emit welcomeSettingsStatusChanged();
        return;
    }

    m_welcomeSettingsStatus = QStringLiteral("Applying system settings; approve the system prompt if requested.");
    emit welcomeSettingsStatusChanged();
    auto *process = new QProcess(this);
    process->setProgram(QStringLiteral("/usr/bin/pkexec"));
    process->setArguments({helper, locale, keyboard, timezone});
    connect(process, &QProcess::finished, this,
            [this, process](int code, QProcess::ExitStatus status) {
        const QString error = QString::fromLocal8Bit(process->readAllStandardError()).trimmed();
        if (status == QProcess::NormalExit && code == 0) {
            m_welcomeSettingsStatus = QStringLiteral("System settings applied. Locale and keyboard changes take effect next login.");
        } else {
            m_welcomeSettingsStatus = error.isEmpty()
                ? QStringLiteral("Settings were not applied. Authentication may have been cancelled.")
                : QStringLiteral("Settings were not applied: ") + error.left(240);
        }
        emit welcomeSettingsStatusChanged();
        process->deleteLater();
    });
    connect(process, &QProcess::errorOccurred, this, [this, process](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) {
            m_welcomeSettingsStatus = QStringLiteral("Could not start the system settings helper.");
            emit welcomeSettingsStatusChanged();
            process->deleteLater();
        }
    });
    process->start();
}
