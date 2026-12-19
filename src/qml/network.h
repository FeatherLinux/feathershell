#pragma once

#include <QObject>
#include <QSet>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Network state and Wi-Fi control through NetworkManager (NetworkManagerQt).
class Network : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool wifiAvailable READ wifiAvailable NOTIFY changed)
    Q_PROPERTY(bool wifiEnabled READ wifiEnabled WRITE setWifiEnabled NOTIFY changed)
    Q_PROPERTY(bool wifiConnected READ wifiConnected NOTIFY changed)
    Q_PROPERTY(QString ssid READ ssid NOTIFY changed)
    Q_PROPERTY(int signal READ signal NOTIFY changed)
    Q_PROPERTY(bool wiredConnected READ wiredConnected NOTIFY changed)
    Q_PROPERTY(bool connected READ connected NOTIFY changed)
    // [{ ssid, strength, secure, active, known }], strongest first
    Q_PROPERTY(QVariantList networks READ networks NOTIFY changed)
    Q_PROPERTY(QString connecting READ connecting NOTIFY changed)

public:
    explicit Network(QObject *parent = nullptr);

    bool wifiAvailable() const { return !m_wifiDevice.isEmpty(); }
    bool wifiEnabled() const;
    void setWifiEnabled(bool on);
    bool wifiConnected() const { return m_wifiConnected; }
    QString ssid() const { return m_ssid; }
    int signal() const { return m_signal; }
    bool wiredConnected() const { return m_wiredConnected; }
    bool connected() const { return m_wifiConnected || m_wiredConnected; }
    QVariantList networks() const { return m_networks; }
    QString connecting() const { return m_connecting; }

    Q_INVOKABLE void setWifi(bool on) { setWifiEnabled(on); }
    Q_INVOKABLE void scan();
    // Joins a network. Known networks need no password; for a new secured
    // network pass the password (WPA/WPA2/WPA3 personal).
    Q_INVOKABLE void connectTo(const QString &ssid, const QString &password = {});
    Q_INVOKABLE void disconnectWifi();
    Q_INVOKABLE void forget(const QString &ssid);

Q_SIGNALS:
    void changed();
    void connectFailed(const QString &ssid, const QString &message);

private:
    void rebuild();
    void watchDevices();
    QString knownConnection(const QString &ssid) const;

    QTimer m_rebuild;
    QString m_wifiDevice;
    QSet<QString> m_watched; // devices and access points we listen to
    bool m_wifiConnected = false;
    bool m_wiredConnected = false;
    QString m_ssid;
    int m_signal = 0;
    QString m_connecting;
    QVariantList m_networks;
};
