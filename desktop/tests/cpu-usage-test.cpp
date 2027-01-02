#include "CpuUsage.h"

#include <iostream>

static bool expect(bool condition, const char *message)
{
    if (!condition) std::cerr << "FAIL: " << message << '\n';
    return condition;
}

int main()
{
    bool ok = true;
    const CpuCounters first = parseCpuStatLine(
        "cpu 100 20 30 400 50 10 10 5 80 5");
    const CpuCounters second = parseCpuStatLine(
        "cpu 110 20 30 400 50 10 10 5 90 5");
    ok &= expect(first.valid, "parse a valid aggregate CPU line");
    ok &= expect(first.totalTicks == 625, "exclude guest and guest_nice from total ticks");
    ok &= expect(first.idleTicks == 450, "include idle and iowait in idle ticks");
    ok &= expect(calculateCpuUsagePercent(first, second) == 100,
                 "guest-only delta must not dilute actual CPU utilization");
    ok &= expect(!parseCpuStatLine("intr 123").valid, "reject a non-CPU proc stat line");
    ok &= expect(!parseCpuStatLine("cpu 1 2 invalid 4 5").valid,
                 "reject malformed counters");
    ok &= expect(calculateCpuUsagePercent({}, second) == 0,
                 "return zero until two valid samples exist");
    if (ok) std::cout << "MineLinux CPU accounting tests passed.\n";
    return ok ? 0 : 1;
}
