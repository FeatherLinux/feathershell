#include "appmenu.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDBusVariant>
#include <QKeySequence>

static const QString DBusMenuIface = QStringLiteral("com.canonical.dbusmenu");

// ---- registrar ---------------------------------------------------------------

AppMenuRegistrar::AppMenuRegistrar(QObject *parent)
    : QObject(parent)
{
    auto bus = QDBusConnection::sessionBus();
    const auto service = QStringLiteral("com.canonical.AppMenu.Registrar");
    if (bus.interface()->isServiceRegistered(service)) {
        // Someone (e.g. Plasma's kded) already provides it; apps will export menus.
        m_active = true;
        return;
    }
    m_service = new RegistrarService(this);
    if (bus.registerObject(QStringLiteral("/com/canonical/AppMenu/Registrar"), m_service, QDBusConnection::ExportScriptableSlots)
        && bus.registerService(service)) {
        m_active = true;
    } else {
        qWarning("FeatherShell: could not register %s", qPrintable(service));
    }
}

void RegistrarService::RegisterWindow(uint windowId, const QDBusObjectPath &menuObjectPath)
{
    m_x11Menus.insert(windowId, {calledFromDBus() ? message().service() : QString(), menuObjectPath});
}

void RegistrarService::UnregisterWindow(uint windowId)
{
    m_x11Menus.remove(windowId);
}

QString RegistrarService::GetMenuForWindow(uint windowId, QDBusObjectPath &menuObjectPath)
{
    const auto it = m_x11Menus.constFind(windowId);
    if (it == m_x11Menus.cend())
        return {};
    menuObjectPath = it->second;
    return it->first;
}

// ---- dbusmenu client -----------------------------------------------------------

AppMenu::AppMenu(QObject *parent)
    : QObject(parent)
{
    m_debounce.setSingleShot(true);
    m_debounce.setInterval(30);
    connect(&m_debounce, &QTimer::timeout, this, &AppMenu::refresh);
}

void AppMenu::setServiceName(const QString &s)
{
    if (s == m_service)
        return;
    m_service = s;
    Q_EMIT serviceNameChanged();
    reconnect();
}

void AppMenu::setObjectPath(const QString &p)
{
    if (p == m_path)
        return;
    m_path = p;
    Q_EMIT objectPathChanged();
    reconnect();
}

void AppMenu::reconnect()
{
    auto bus = QDBusConnection::sessionBus();
    if (!m_connectedService.isEmpty()) {
        bus.disconnect(m_connectedService, m_connectedPath, DBusMenuIface, QStringLiteral("LayoutUpdated"), this, SLOT(onLayoutUpdated(uint, int)));
        bus.disconnect(m_connectedService, m_connectedPath, DBusMenuIface, QStringLiteral("ItemsPropertiesUpdated"), this, SLOT(onPropertiesUpdated()));
    }
    m_connectedService.clear();
    m_connectedPath.clear();

    if (m_service.isEmpty() || m_path.isEmpty()) {
        if (!m_items.isEmpty()) {
            m_items.clear();
            Q_EMIT itemsChanged();
        }
        return;
    }
    m_connectedService = m_service;
    m_connectedPath = m_path;
    bus.connect(m_service, m_path, DBusMenuIface, QStringLiteral("LayoutUpdated"), this, SLOT(onLayoutUpdated(uint, int)));
    bus.connect(m_service, m_path, DBusMenuIface, QStringLiteral("ItemsPropertiesUpdated"), this, SLOT(onPropertiesUpdated()));
    refresh();
}

void AppMenu::onLayoutUpdated(uint, int)
{
    scheduleRefresh();
}

void AppMenu::onPropertiesUpdated()
{
    scheduleRefresh();
}

void AppMenu::scheduleRefresh()
{
    m_debounce.start();
}

static QString cleanLabel(QString label)
{
    // "_File" -> "File", "__" -> "_"
    QString out;
    out.reserve(label.size());
    for (int i = 0; i < label.size(); ++i) {
        if (label[i] == u'_') {
            if (i + 1 < label.size() && label[i + 1] == u'_') {
                out += u'_';
                ++i;
            }
            continue;
        }
        out += label[i];
    }
    return out;
}

static QString shortcutText(const QVariant &v)
{
    // aas, e.g. [["Control", "S"]]
    if (!v.canConvert<QDBusArgument>())
        return {};
    const auto arg = v.value<QDBusArgument>();
    QStringList combos;
    arg.beginArray();
    while (!arg.atEnd()) {
        QStringList keys;
        arg >> keys;
        for (auto &k : keys) {
            if (k == u"Control")
                k = QStringLiteral("Ctrl");
            else if (k == u"Super")
                k = QStringLiteral("Meta");
        }
        combos << keys.join(u'+');
    }
    arg.endArray();
    return combos.value(0);
}

static QVariantMap parseItem(const QDBusArgument &arg)
{
    int id = 0;
    QVariantMap props;
    QVariantList children;

    arg.beginStructure();
    arg >> id >> props;
    arg.beginArray();
    while (!arg.atEnd()) {
        QDBusVariant v;
        arg >> v;
        const auto childArg = v.variant().value<QDBusArgument>();
        children << parseItem(childArg);
    }
    arg.endArray();
    arg.endStructure();

    QVariantMap item;
    item[QStringLiteral("id")] = id;
    item[QStringLiteral("label")] = cleanLabel(props.value(QStringLiteral("label")).toString());
    item[QStringLiteral("enabled")] = props.value(QStringLiteral("enabled"), true).toBool();
    item[QStringLiteral("visible")] = props.value(QStringLiteral("visible"), true).toBool();
    item[QStringLiteral("separator")] = props.value(QStringLiteral("type")).toString() == u"separator";
    item[QStringLiteral("checkable")] = props.contains(QStringLiteral("toggle-type"));
    item[QStringLiteral("checked")] = props.value(QStringLiteral("toggle-state")).toInt() == 1;
    item[QStringLiteral("shortcut")] = shortcutText(props.value(QStringLiteral("shortcut")));
    item[QStringLiteral("submenu")] = !children.isEmpty() || props.value(QStringLiteral("children-display")).toString() == u"submenu";
    item[QStringLiteral("children")] = children;
    return item;
}

void AppMenu::refresh()
{
    if (m_service.isEmpty() || m_path.isEmpty())
        return;
    auto msg = QDBusMessage::createMethodCall(m_service, m_path, DBusMenuIface, QStringLiteral("GetLayout"));
    msg << 0 << -1 << QStringList();
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(msg), this);
    const QString service = m_service, path = m_path;
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher, service, path] {
        watcher->deleteLater();
        if (service != m_service || path != m_path)
            return; // stale reply
        const QDBusMessage reply = watcher->reply();
        if (reply.type() != QDBusMessage::ReplyMessage || reply.arguments().size() < 2) {
            if (!m_items.isEmpty()) {
                m_items.clear();
                Q_EMIT itemsChanged();
            }
            return;
        }
        const auto root = parseItem(reply.arguments().at(1).value<QDBusArgument>());
        QVariantList top;
        for (const auto &c : root.value(QStringLiteral("children")).toList())
            if (c.toMap().value(QStringLiteral("visible")).toBool())
                top << c;
        m_items = top;
        Q_EMIT itemsChanged();
    });
}

void AppMenu::trigger(int id)
{
    auto msg = QDBusMessage::createMethodCall(m_service, m_path, DBusMenuIface, QStringLiteral("Event"));
    msg << id << QStringLiteral("clicked") << QVariant::fromValue(QDBusVariant(0)) << 0u;
    QDBusConnection::sessionBus().call(msg, QDBus::NoBlock);
}

void AppMenu::aboutToShow(int id)
{
    // Lets apps populate lazily-built submenus; they answer with LayoutUpdated.
    auto msg = QDBusMessage::createMethodCall(m_service, m_path, DBusMenuIface, QStringLiteral("AboutToShow"));
    msg << id;
    QDBusConnection::sessionBus().call(msg, QDBus::NoBlock);
    auto open = QDBusMessage::createMethodCall(m_service, m_path, DBusMenuIface, QStringLiteral("Event"));
    open << id << QStringLiteral("opened") << QVariant::fromValue(QDBusVariant(0)) << 0u;
    QDBusConnection::sessionBus().call(open, QDBus::NoBlock);
}
