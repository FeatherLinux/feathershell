#include "brightness.h"

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDir>
#include <QFile>
#include <algorithm>

static const QString backlightDir = QStringLiteral("/sys/class/backlight/");

static int readInt(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return -1;
    return f.readAll().trimmed().toInt();
}

Brightness::Brightness(QObject *parent)
    : QObject(parent)
{
    // Prefer firmware/platform interfaces over raw ones, like the kernel docs suggest.
    const QStringList devices = QDir(backlightDir).entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    int bestRank = -1;
    for (const QString &d : devices) {
        QFile typeFile(backlightDir + d + QStringLiteral("/type"));
        const QByteArray type = typeFile.open(QIODevice::ReadOnly) ? typeFile.readAll().trimmed() : QByteArray();
        const int rank = type == "firmware" ? 3 : type == "platform" ? 2 : 1;
        if (rank > bestRank) {
            bestRank = rank;
            m_device = d;
        }
    }
    if (!m_device.isEmpty())
        m_max = readInt(backlightDir + m_device + QStringLiteral("/max_brightness"));
    if (m_max <= 0)
        m_device.clear();

    // sysfs can't be watched; brightness keys may change it behind our back.
    m_poll.setInterval(2000);
    connect(&m_poll, &QTimer::timeout, this, &Brightness::read);
    if (available()) {
        read();
        m_poll.start();
    }
}

void Brightness::read()
{
    const int v = readInt(backlightDir + m_device + QStringLiteral("/brightness"));
    if (v >= 0 && v != m_current) {
        m_current = v;
        Q_EMIT changed();
    }
}

qreal Brightness::value() const
{
    return m_max > 0 ? qreal(m_current) / m_max : 1.0;
}

void Brightness::setValue(qreal v)
{
    if (!available())
        return;
    const int raw = std::clamp(int(v * m_max + 0.5), std::max(1, m_max / 100), m_max);
    auto msg = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.login1"),
                                              QStringLiteral("/org/freedesktop/login1/session/auto"),
                                              QStringLiteral("org.freedesktop.login1.Session"),
                                              QStringLiteral("SetBrightness"));
    msg << QStringLiteral("backlight") << m_device << uint(raw);
    QDBusConnection::systemBus().asyncCall(msg);
    m_current = raw;
    Q_EMIT changed();
}
