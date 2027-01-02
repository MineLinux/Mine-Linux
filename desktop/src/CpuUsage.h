#pragma once

#include <QString>
#include <QStringList>

#include <algorithm>

struct CpuCounters {
    quint64 totalTicks = 0;
    quint64 idleTicks = 0;
    bool valid = false;
};

// Linux includes guest and guest_nice in user and nice already. Exclude
// those trailing fields from the total to avoid counting guest time twice.
inline CpuCounters parseCpuStatLine(const QString &line)
{
    const QStringList fields = line.simplified().split(QLatin1Char(' '), Qt::SkipEmptyParts);
    if (fields.size() < 5 || fields.first() != QStringLiteral("cpu"))
        return {};

    CpuCounters counters;
    for (qsizetype i = 1; i < fields.size() && i <= 8; ++i) {
        bool ok = false;
        const quint64 value = fields.at(i).toULongLong(&ok);
        if (!ok) return {};
        counters.totalTicks += value;
        if (i == 4 || i == 5) counters.idleTicks += value;
    }
    counters.valid = counters.totalTicks > 0;
    return counters;
}

inline int calculateCpuUsagePercent(const CpuCounters &previous, const CpuCounters &current)
{
    if (!previous.valid || !current.valid || current.totalTicks <= previous.totalTicks)
        return 0;

    const quint64 totalDelta = current.totalTicks - previous.totalTicks;
    const quint64 idleDelta = current.idleTicks >= previous.idleTicks
        ? current.idleTicks - previous.idleTicks : 0;
    const quint64 busyDelta = totalDelta - std::min(totalDelta, idleDelta);
    return std::clamp(static_cast<int>(100.0 * static_cast<double>(busyDelta) /
                                      static_cast<double>(totalDelta)), 0, 100);
}
