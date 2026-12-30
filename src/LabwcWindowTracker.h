#pragma once

#include <QObject>
#include <QHash>
#include <QList>
#include <QSocketNotifier>
#include <QVariantList>

struct wl_display;
struct wl_registry;
struct wl_seat;
struct wl_array;
struct wl_output;
struct zwlr_foreign_toplevel_manager_v1;
struct zwlr_foreign_toplevel_handle_v1;

class LabwcWindowTracker final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList windows READ windows NOTIFY windowsChanged)
    Q_PROPERTY(bool available READ available NOTIFY availabilityChanged)
public:
    explicit LabwcWindowTracker(QObject *parent = nullptr);
    ~LabwcWindowTracker() override;
    QVariantList windows() const;
    bool available() const;

    Q_INVOKABLE void activateWindow(const QString &appId);
    Q_INVOKABLE void closeWindow(const QString &appId);
    Q_INVOKABLE void minimizeWindow(const QString &appId);
    Q_INVOKABLE void maximizeWindow(const QString &appId);

    // Wayland's C listener tables require plain function pointers.
    static void registryGlobal(void *, wl_registry *, uint32_t, const char *, uint32_t);
    static void registryGlobalRemove(void *, wl_registry *, uint32_t);
    static void managerToplevel(void *, zwlr_foreign_toplevel_manager_v1 *, zwlr_foreign_toplevel_handle_v1 *);
    static void managerFinished(void *, zwlr_foreign_toplevel_manager_v1 *);
    static void handleTitle(void *, zwlr_foreign_toplevel_handle_v1 *, const char *);
    static void handleAppId(void *, zwlr_foreign_toplevel_handle_v1 *, const char *);
    static void handleState(void *, zwlr_foreign_toplevel_handle_v1 *, wl_array *);
    static void handleDone(void *, zwlr_foreign_toplevel_handle_v1 *);
    static void handleClosed(void *, zwlr_foreign_toplevel_handle_v1 *);
    static void handleOutput(void *, zwlr_foreign_toplevel_handle_v1 *, wl_output *);
    static void handleParent(void *, zwlr_foreign_toplevel_handle_v1 *, zwlr_foreign_toplevel_handle_v1 *);

signals:
    void windowsChanged();
    void availabilityChanged();

private:
    struct WindowState {
        QString title;
        QString appId;
        bool maximized = false;
        bool minimized = false;
        bool activated = false;
    };
    void dispatchWayland();
    void publishChange();
    void requestForApp(const QString &appId, int operation);

    wl_display *m_display = nullptr;
    wl_registry *m_registry = nullptr;
    wl_seat *m_seat = nullptr;
    zwlr_foreign_toplevel_manager_v1 *m_manager = nullptr;
    QSocketNotifier *m_notifier = nullptr;
    QHash<zwlr_foreign_toplevel_handle_v1 *, WindowState> m_windows;
    QList<zwlr_foreign_toplevel_handle_v1 *> m_windowOrder;
};
