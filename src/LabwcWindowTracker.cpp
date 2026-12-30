#include "LabwcWindowTracker.h"

#include <QSocketNotifier>
#include <QVariantMap>
#include <algorithm>
#include <utility>
#include <wayland-client.h>
#include "wlr-foreign-toplevel-management-unstable-v1-client-protocol.h"

namespace {
constexpr uint32_t kProtocolVersion = 3;
enum WindowOperation { Activate = 0, Close = 1, Minimize = 2, Maximize = 3 };

const zwlr_foreign_toplevel_manager_v1_listener managerListener = {
    LabwcWindowTracker::managerToplevel,
    LabwcWindowTracker::managerFinished
};
const zwlr_foreign_toplevel_handle_v1_listener handleListener = {
    LabwcWindowTracker::handleTitle,
    LabwcWindowTracker::handleAppId,
    LabwcWindowTracker::handleOutput,
    LabwcWindowTracker::handleOutput,
    LabwcWindowTracker::handleState,
    LabwcWindowTracker::handleDone,
    LabwcWindowTracker::handleClosed,
    LabwcWindowTracker::handleParent
};
}

LabwcWindowTracker::LabwcWindowTracker(QObject *parent) : QObject(parent)
{
    m_display = wl_display_connect(nullptr);
    if (!m_display) return;

    m_registry = wl_display_get_registry(m_display);
    static const wl_registry_listener listener = { registryGlobal, registryGlobalRemove };
    wl_registry_add_listener(m_registry, &listener, this);
    if (wl_display_roundtrip(m_display) < 0 || !m_manager) {
        if (m_manager) zwlr_foreign_toplevel_manager_v1_destroy(m_manager);
        if (m_seat) wl_seat_destroy(m_seat);
        if (m_registry) wl_registry_destroy(m_registry);
        wl_display_disconnect(m_display);
        m_registry = nullptr;
        m_display = nullptr;
        m_seat = nullptr;
        m_manager = nullptr;
        return;
    }

    m_notifier = new QSocketNotifier(wl_display_get_fd(m_display), QSocketNotifier::Read, this);
    connect(m_notifier, &QSocketNotifier::activated, this,
            [this](QSocketDescriptor, QSocketNotifier::Type) { dispatchWayland(); });
    dispatchWayland();
    emit availabilityChanged();
}

LabwcWindowTracker::~LabwcWindowTracker()
{
    if (m_notifier) m_notifier->setEnabled(false);
    for (auto *handle : m_windows.keys())
        zwlr_foreign_toplevel_handle_v1_destroy(handle);
    m_windows.clear();
    if (m_manager) zwlr_foreign_toplevel_manager_v1_destroy(m_manager);
    if (m_seat) wl_seat_destroy(m_seat);
    if (m_registry) wl_registry_destroy(m_registry);
    if (m_display) {
        wl_display_flush(m_display);
        wl_display_disconnect(m_display);
    }
}

bool LabwcWindowTracker::available() const { return m_display && m_manager; }

QVariantList LabwcWindowTracker::windows() const
{
    QVariantList result;
    for (auto it = m_windows.cbegin(); it != m_windows.cend(); ++it) {
        QVariantMap item;
        item.insert(QStringLiteral("title"), it->title);
        item.insert(QStringLiteral("appId"), it->appId);
        item.insert(QStringLiteral("maximized"), it->maximized);
        item.insert(QStringLiteral("minimized"), it->minimized);
        item.insert(QStringLiteral("activated"), it->activated);
        result.append(item);
    }
    return result;
}

void LabwcWindowTracker::registryGlobal(void *data, wl_registry *registry,
                                        uint32_t name, const char *interface,
                                        uint32_t version)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    if (qstrcmp(interface, zwlr_foreign_toplevel_manager_v1_interface.name) == 0) {
        const uint32_t bindVersion = std::min(version, kProtocolVersion);
        self->m_manager = static_cast<zwlr_foreign_toplevel_manager_v1 *>(
            wl_registry_bind(registry, name, &zwlr_foreign_toplevel_manager_v1_interface, bindVersion));
        zwlr_foreign_toplevel_manager_v1_add_listener(self->m_manager, &managerListener, self);
    } else if (qstrcmp(interface, wl_seat_interface.name) == 0 && !self->m_seat) {
        self->m_seat = static_cast<wl_seat *>(
            wl_registry_bind(registry, name, &wl_seat_interface, std::min(version, 7u)));
    }
}

void LabwcWindowTracker::registryGlobalRemove(void *, wl_registry *, uint32_t) {}

void LabwcWindowTracker::managerToplevel(void *data,
    zwlr_foreign_toplevel_manager_v1 *, zwlr_foreign_toplevel_handle_v1 *handle)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    self->m_windows.insert(handle, WindowState{});
    self->m_windowOrder.append(handle);
    zwlr_foreign_toplevel_handle_v1_add_listener(handle, &handleListener, self);
    self->publishChange();
}

void LabwcWindowTracker::managerFinished(void *data, zwlr_foreign_toplevel_manager_v1 *)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    for (auto *handle : self->m_windows.keys())
        zwlr_foreign_toplevel_handle_v1_destroy(handle);
    self->m_windows.clear();
    self->m_windowOrder.clear();
    self->m_manager = nullptr;
    emit self->availabilityChanged();
    self->publishChange();
}

void LabwcWindowTracker::handleTitle(void *data,
    zwlr_foreign_toplevel_handle_v1 *handle, const char *title)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    if (self->m_windows.contains(handle)) self->m_windows[handle].title = QString::fromUtf8(title);
}

void LabwcWindowTracker::handleAppId(void *data,
    zwlr_foreign_toplevel_handle_v1 *handle, const char *appId)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    if (self->m_windows.contains(handle)) self->m_windows[handle].appId = QString::fromUtf8(appId);
}

void LabwcWindowTracker::handleState(void *data,
    zwlr_foreign_toplevel_handle_v1 *handle, wl_array *states)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    if (!self->m_windows.contains(handle)) return;
    auto &window = self->m_windows[handle];
    window.maximized = window.minimized = window.activated = false;
    const auto *state = static_cast<const uint32_t *>(states->data);
    const auto *end = reinterpret_cast<const uint32_t *>(
        static_cast<const char *>(states->data) + states->size);
    for (; state < end; ++state) {
        if (*state == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_MAXIMIZED) window.maximized = true;
        if (*state == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_MINIMIZED) window.minimized = true;
        if (*state == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_ACTIVATED) window.activated = true;
    }
}

void LabwcWindowTracker::handleDone(void *data, zwlr_foreign_toplevel_handle_v1 *)
{
    static_cast<LabwcWindowTracker *>(data)->publishChange();
}

void LabwcWindowTracker::handleClosed(void *data, zwlr_foreign_toplevel_handle_v1 *handle)
{
    auto *self = static_cast<LabwcWindowTracker *>(data);
    self->m_windows.remove(handle);
    self->m_windowOrder.removeAll(handle);
    zwlr_foreign_toplevel_handle_v1_destroy(handle);
    self->publishChange();
}

void LabwcWindowTracker::handleOutput(void *, zwlr_foreign_toplevel_handle_v1 *, wl_output *) {}
void LabwcWindowTracker::handleParent(void *, zwlr_foreign_toplevel_handle_v1 *,
                                      zwlr_foreign_toplevel_handle_v1 *) {}

void LabwcWindowTracker::dispatchWayland()
{
    if (!m_display) return;
    if (wl_display_dispatch(m_display) < 0) {
        if (m_notifier) m_notifier->setEnabled(false);
        m_windows.clear();
        m_windowOrder.clear();
        m_manager = nullptr;
        emit availabilityChanged();
        publishChange();
        return;
    }
    wl_display_flush(m_display);
}

void LabwcWindowTracker::publishChange() { emit windowsChanged(); }

void LabwcWindowTracker::requestForApp(const QString &appId, int operation)
{
    if (!available()) return;
    zwlr_foreign_toplevel_handle_v1 *target = nullptr;
    for (auto *handle : std::as_const(m_windowOrder)) {
        const auto state = m_windows.constFind(handle);
        if (state != m_windows.cend() && state->appId == appId && state->activated) {
            target = handle;
            break;
        }
    }
    if (!target) {
        for (auto it = m_windowOrder.crbegin(); it != m_windowOrder.crend(); ++it) {
            const auto state = m_windows.constFind(*it);
            if (state != m_windows.cend() && state->appId == appId) {
                target = *it;
                break;
            }
        }
    }
    if (!target) return;
    const auto state = m_windows.constFind(target);
    switch (operation) {
    case Activate:
        if (m_seat) zwlr_foreign_toplevel_handle_v1_activate(target, m_seat);
        break;
    case Close:
        zwlr_foreign_toplevel_handle_v1_close(target);
        break;
    case Minimize:
        zwlr_foreign_toplevel_handle_v1_set_minimized(target);
        break;
    case Maximize:
        if (state->maximized) zwlr_foreign_toplevel_handle_v1_unset_maximized(target);
        else zwlr_foreign_toplevel_handle_v1_set_maximized(target);
        break;
    }
    wl_display_flush(m_display);
}

void LabwcWindowTracker::activateWindow(const QString &appId) { requestForApp(appId, Activate); }
void LabwcWindowTracker::closeWindow(const QString &appId) { requestForApp(appId, Close); }
void LabwcWindowTracker::minimizeWindow(const QString &appId) { requestForApp(appId, Minimize); }
void LabwcWindowTracker::maximizeWindow(const QString &appId) { requestForApp(appId, Maximize); }
