#include "ShellBridge.h"
#include <QCoreApplication>
#include <QElapsedTimer>
#include <QThread>
#include <cstdlib>
#include <iostream>

static void waitMs(int duration)
{
    QElapsedTimer timer; timer.start();
    while (timer.elapsed() < duration) {
        QCoreApplication::processEvents();
        QThread::msleep(10);
    }
}
static bool require(bool condition, const char *message)
{
    if (!condition) std::cerr << "FAIL: " << message << '\n';
    return condition;
}
int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    ShellBridge bridge;
    waitMs(500);
    bool ok = true;
    const auto network = bridge.serviceStatus().value("network").toMap();
    const auto audio = bridge.audioStatus();
    const auto bluetooth = bridge.serviceStatus().value("bluetooth").toMap();
    ok &= require(network.value("available").toBool(), "NetworkManager status available");
    ok &= require(network.value("wifiEnabled").toBool(), "Wi-Fi enabled state parsed");
    ok &= require(network.value("state").toString() == "connected", "Network state parsed");
    ok &= require(bridge.networkConnections().size() == 1, "saved network profile discovered");
    ok &= require(bridge.networkConnections().value(0).toMap().value("uuid").toString() == "12345678-1234-1234-1234-123456789abc", "network UUID parsed");
    ok &= require(audio.value("available").toBool() && audio.value("volume").toInt() == 42, "PipeWire volume parsed");
    ok &= require(audio.value("muted").toBool(), "PipeWire mute state parsed");
    ok &= require(bluetooth.value("available").toBool() && bluetooth.value("powered").toBool(), "BlueZ power state parsed");
    ok &= require(bridge.bluetoothDevices().size() == 1, "Bluetooth device discovered");
    ok &= require(bridge.displayOutputs().size() == 1, "Wayland output discovered");
    const auto display = bridge.displayOutputs().value(0).toMap();
    ok &= require(display.value("currentMode").toString() == "1920x1080", "current display mode parsed");
    ok &= require(qAbs(display.value("scale").toDouble() - 1.25) < 0.001, "display scale parsed");

    bridge.connectNetwork("12345678-1234-1234-1234-123456789abc");
    bridge.connectNetwork("not-a-uuid");
    bridge.setAudioVolume(64);
    bridge.pairBluetoothDevice("AA:BB:CC:DD:EE:FF");
    bridge.connectBluetoothDevice("AA:BB:CC:DD:EE:FF");
    bridge.applyDisplayConfiguration("eDP-1", "1280x720", 1.5);
    waitMs(150);
    ok &= require(bridge.displayChangePending(), "display change awaits user confirmation");
    bridge.rollbackDisplayConfiguration();
    ok &= require(!bridge.displayChangePending(), "display rollback clears pending state");
    bridge.applyWelcomeSettings("en_US.UTF-8", "../../unsafe", "UTC");
    ok &= require(bridge.welcomeSettingsStatus().contains("not supported"), "welcome settings reject unapproved values");
    waitMs(150);
    if (!ok) return 1;
    std::cout << "MineLinux service bridge integration tests passed.\n";
    return 0;
}
