#pragma once

#include <QDBusContext>
#include <QDBusObjectPath>
#include <QObject>
#include <QQmlEngine>
#include <QTimer>
#include <QVariantList>

// D-Bus object implementing com.canonical.AppMenu.Registrar. Only X11 apps
// use its methods (they identify windows by id); Wayland apps just need the
// service to exist.
class RegistrarService : public QObject, protected QDBusContext
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "com.canonical.AppMenu.Registrar")
public:
    using QObject::QObject;
public Q_SLOTS:
    Q_SCRIPTABLE void RegisterWindow(uint windowId, const QDBusObjectPath &menuObjectPath);
    Q_SCRIPTABLE void UnregisterWindow(uint windowId);
    Q_SCRIPTABLE QString GetMenuForWindow(uint windowId, QDBusObjectPath &menuObjectPath);
private:
    QHash<uint, QPair<QString, QDBusObjectPath>> m_x11Menus;
};

// Owns com.canonical.AppMenu.Registrar on the session bus. Qt apps only
// export their menu bar over D-Bus (and announce it to KWin through the
// org_kde_kwin_appmenu protocol) while this service exists. On Plasma, kded's
// appmenu module provides it; FeatherShell provides it itself.
class AppMenuRegistrar : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool active READ active NOTIFY activeChanged)

public:
    explicit AppMenuRegistrar(QObject *parent = nullptr);
    bool active() const { return m_active; }

Q_SIGNALS:
    void activeChanged();

private:
    bool m_active = false;
    RegistrarService *m_service = nullptr;
};

// Client for one application's com.canonical.dbusmenu menu.
// `items` is a tree of maps: { id, label, enabled, visible, separator, checkable,
// checked, shortcut, children: [...] }.
class AppMenu : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString serviceName READ serviceName WRITE setServiceName NOTIFY serviceNameChanged)
    Q_PROPERTY(QString objectPath READ objectPath WRITE setObjectPath NOTIFY objectPathChanged)
    Q_PROPERTY(QVariantList items READ items NOTIFY itemsChanged)
    Q_PROPERTY(bool valid READ valid NOTIFY itemsChanged)

public:
    explicit AppMenu(QObject *parent = nullptr);

    QString serviceName() const { return m_service; }
    QString objectPath() const { return m_path; }
    void setServiceName(const QString &s);
    void setObjectPath(const QString &p);
    QVariantList items() const { return m_items; }
    bool valid() const { return !m_items.isEmpty(); }

    Q_INVOKABLE void trigger(int id);
    Q_INVOKABLE void aboutToShow(int id);
    Q_INVOKABLE void refresh();

Q_SIGNALS:
    void serviceNameChanged();
    void objectPathChanged();
    void itemsChanged();

private Q_SLOTS:
    void onLayoutUpdated(uint revision, int parent);
    void onPropertiesUpdated();

private:
    void reconnect();
    void scheduleRefresh();

    QString m_service;
    QString m_path;
    QString m_connectedService;
    QString m_connectedPath;
    QVariantList m_items;
    QTimer m_debounce;
};
