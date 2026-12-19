#include "network.h"

#include <NetworkManagerQt/AccessPoint>
#include <NetworkManagerQt/ActiveConnection>
#include <NetworkManagerQt/Connection>
#include <NetworkManagerQt/ConnectionSettings>
#include <NetworkManagerQt/Manager>
#include <NetworkManagerQt/Settings>
#include <NetworkManagerQt/WirelessDevice>
#include <NetworkManagerQt/WirelessNetwork>
#include <NetworkManagerQt/WirelessSetting>
#include <QDBusPendingCallWatcher>
#include <algorithm>

namespace NM = NetworkManager;

static NM::WirelessDevice::Ptr wifiDevice(const QString &uni)
{
    return uni.isEmpty() ? NM::WirelessDevice::Ptr() : NM::findNetworkInterface(uni).objectCast<NM::WirelessDevice>();
}

Network::Network(QObject *parent)
    : QObject(parent)
{
    m_rebuild.setSingleShot(true);
    m_rebuild.setInterval(150);
    connect(&m_rebuild, &QTimer::timeout, this, &Network::rebuild);
    auto later = [this] { m_rebuild.start(); };

    auto *n = NM::notifier();
    connect(n, &NM::Notifier::wirelessEnabledChanged, this, later);
    connect(n, &NM::Notifier::wirelessHardwareEnabledChanged, this, later);
    connect(n, &NM::Notifier::primaryConnectionChanged, this, later);
    connect(n, &NM::Notifier::activeConnectionsChanged, this, later);
    connect(n, &NM::Notifier::deviceAdded, this, [this] { watchDevices(); m_rebuild.start(); });
    connect(n, &NM::Notifier::deviceRemoved, this, [this] { watchDevices(); m_rebuild.start(); });
    connect(NM::settingsNotifier(), &NM::SettingsNotifier::connectionAdded, this, later);
    connect(NM::settingsNotifier(), &NM::SettingsNotifier::connectionRemoved, this, later);
    watchDevices();
    rebuild();
}

void Network::watchDevices()
{
    m_wifiDevice.clear();
    for (const auto &dev : NM::networkInterfaces()) {
        auto wifi = dev.objectCast<NM::WirelessDevice>();
        if (!wifi)
            continue;
        if (m_wifiDevice.isEmpty())
            m_wifiDevice = wifi->uni();
        if (m_watched.contains(wifi->uni()))
            continue;
        m_watched.insert(wifi->uni());
        auto later = [this] { m_rebuild.start(); };
        connect(wifi.data(), &NM::WirelessDevice::networkAppeared, this, later);
        connect(wifi.data(), &NM::WirelessDevice::networkDisappeared, this, later);
        connect(wifi.data(), &NM::WirelessDevice::activeAccessPointChanged, this, later);
        connect(wifi.data(), &NM::Device::stateChanged, this, later);
    }
}

bool Network::wifiEnabled() const
{
    return NM::isWirelessEnabled();
}

void Network::setWifiEnabled(bool on)
{
    NM::setWirelessEnabled(on);
}

QString Network::knownConnection(const QString &ssid) const
{
    for (const auto &c : NM::listConnections()) {
        const auto s = c->settings();
        if (s->connectionType() != NM::ConnectionSettings::Wireless)
            continue;
        const auto w = s->setting(NM::Setting::Wireless).staticCast<NM::WirelessSetting>();
        if (w && QString::fromUtf8(w->ssid()) == ssid)
            return c->path();
    }
    return {};
}

void Network::rebuild()
{
    m_wiredConnected = false;
    m_wifiConnected = false;
    for (const auto &ac : NM::activeConnections()) {
        if (ac->state() != NM::ActiveConnection::Activated)
            continue;
        if (ac->type() == NM::ConnectionSettings::Wired)
            m_wiredConnected = true;
    }

    m_ssid.clear();
    m_signal = 0;
    m_networks.clear();
    if (auto wifi = wifiDevice(m_wifiDevice)) {
        const auto ap = wifi->activeAccessPoint();
        if (ap && wifi->state() == NM::Device::Activated) {
            m_wifiConnected = true;
            m_ssid = ap->ssid();
            m_signal = ap->signalStrength();
            if (!m_watched.contains(ap->uni())) {
                m_watched.insert(ap->uni());
                connect(ap.data(), &NM::AccessPoint::signalStrengthChanged, this, [this] { m_rebuild.start(); });
            }
        }
        if (m_connecting == m_ssid || wifi->state() == NM::Device::Disconnected || wifi->state() == NM::Device::Failed)
            m_connecting.clear();

        QSet<QString> known;
        for (const auto &c : NM::listConnections()) {
            const auto s = c->settings();
            if (s->connectionType() != NM::ConnectionSettings::Wireless)
                continue;
            if (const auto w = s->setting(NM::Setting::Wireless).staticCast<NM::WirelessSetting>())
                known.insert(QString::fromUtf8(w->ssid()));
        }

        QList<QVariantMap> list;
        for (const auto &net : wifi->networks()) {
            const QString ssid = net->ssid();
            if (ssid.isEmpty())
                continue;
            const auto ref = net->referenceAccessPoint();
            const bool secure = ref && (ref->capabilities() & NM::AccessPoint::Privacy || ref->wpaFlags() || ref->rsnFlags());
            list.append({{QStringLiteral("ssid"), ssid},
                         {QStringLiteral("strength"), net->signalStrength()},
                         {QStringLiteral("secure"), secure},
                         {QStringLiteral("active"), m_wifiConnected && ssid == m_ssid},
                         {QStringLiteral("known"), known.contains(ssid)}});
        }
        std::sort(list.begin(), list.end(), [](const QVariantMap &a, const QVariantMap &b) {
            if (a[QStringLiteral("active")] != b[QStringLiteral("active")])
                return a[QStringLiteral("active")].toBool();
            return a[QStringLiteral("strength")].toInt() > b[QStringLiteral("strength")].toInt();
        });
        for (const auto &m : list)
            m_networks.append(m);
    }
    Q_EMIT changed();
}

void Network::scan()
{
    if (auto wifi = wifiDevice(m_wifiDevice))
        wifi->requestScan();
}

void Network::connectTo(const QString &ssid, const QString &password)
{
    auto wifi = wifiDevice(m_wifiDevice);
    if (!wifi)
        return;
    QString apPath;
    bool secure = false;
    if (const auto net = wifi->findNetwork(ssid)) {
        if (const auto ap = net->referenceAccessPoint()) {
            apPath = ap->uni();
            secure = ap->capabilities() & NM::AccessPoint::Privacy || ap->wpaFlags() || ap->rsnFlags();
        }
    }

    QDBusPendingCall call = QDBusPendingReply<>();
    const QString known = knownConnection(ssid);
    if (!known.isEmpty() && password.isEmpty()) {
        call = NM::activateConnection(known, wifi->uni(), apPath);
    } else {
        NMVariantMapMap settings;
        settings[QStringLiteral("connection")] = {{QStringLiteral("id"), ssid}, {QStringLiteral("type"), QStringLiteral("802-11-wireless")}};
        settings[QStringLiteral("802-11-wireless")] = {{QStringLiteral("ssid"), ssid.toUtf8()}, {QStringLiteral("mode"), QStringLiteral("infrastructure")}};
        if (secure)
            settings[QStringLiteral("802-11-wireless-security")] = {{QStringLiteral("key-mgmt"), QStringLiteral("wpa-psk")}, {QStringLiteral("psk"), password}};
        if (!known.isEmpty())
            forget(ssid); // replace the saved connection that had the old password
        call = NM::addAndActivateConnection(settings, wifi->uni(), apPath);
    }
    m_connecting = ssid;
    Q_EMIT changed();

    auto *watcher = new QDBusPendingCallWatcher(call, this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, ssid](QDBusPendingCallWatcher *w) {
        if (w->isError()) {
            m_connecting.clear();
            Q_EMIT connectFailed(ssid, w->error().message());
            Q_EMIT changed();
        }
        w->deleteLater();
    });
}

void Network::disconnectWifi()
{
    if (auto wifi = wifiDevice(m_wifiDevice))
        wifi->disconnectInterface();
}

void Network::forget(const QString &ssid)
{
    for (const auto &c : NM::listConnections()) {
        const auto s = c->settings();
        if (s->connectionType() != NM::ConnectionSettings::Wireless)
            continue;
        const auto w = s->setting(NM::Setting::Wireless).staticCast<NM::WirelessSetting>();
        if (w && QString::fromUtf8(w->ssid()) == ssid)
            c->remove();
    }
}
