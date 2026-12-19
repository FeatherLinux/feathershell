#include "systeminfo.h"

#include <QFile>
#include <QRegularExpression>
#include <QSysInfo>
#include <QThread>

static QString osRelease(const QString &key)
{
    QFile f(QStringLiteral("/etc/os-release"));
    if (!f.open(QIODevice::ReadOnly))
        return {};
    for (const QByteArray &line : f.readAll().split('\n')) {
        if (line.startsWith(key.toLatin1() + '='))
            return QString::fromUtf8(line.mid(key.size() + 1)).remove(QLatin1Char('"'));
    }
    return {};
}

QString SystemInfo::osName() const
{
    const QString name = osRelease(QStringLiteral("NAME"));
    return name.isEmpty() ? QSysInfo::prettyProductName() : name;
}

QString SystemInfo::osVersion() const
{
    const QString v = osRelease(QStringLiteral("VERSION"));
    return v.isEmpty() ? osRelease(QStringLiteral("BUILD_ID")) : v;
}

QString SystemInfo::hostName() const { return QSysInfo::machineHostName(); }
QString SystemInfo::kernel() const { return QSysInfo::kernelType() + QLatin1Char(' ') + QSysInfo::kernelVersion(); }
QString SystemInfo::qtVersion() const { return QString::fromLatin1(qVersion()); }
QString SystemInfo::shellVersion() const { return QStringLiteral("0.1"); }

QString SystemInfo::processor() const
{
    QFile f(QStringLiteral("/proc/cpuinfo"));
    if (f.open(QIODevice::ReadOnly)) {
        for (const QByteArray &line : f.readAll().split('\n')) {
            if (line.startsWith("model name")) {
                QString name = QString::fromUtf8(line.mid(line.indexOf(':') + 1)).simplified();
                name.remove(QRegularExpression(QStringLiteral("\\((R|TM)\\)")));
                return QStringLiteral("%1 × %2").arg(QThread::idealThreadCount()).arg(name);
            }
        }
    }
    return QSysInfo::currentCpuArchitecture();
}

QString SystemInfo::memory() const
{
    QFile f(QStringLiteral("/proc/meminfo"));
    if (f.open(QIODevice::ReadOnly)) {
        const QByteArray first = f.readLine(); // MemTotal:  16303616 kB
        const qint64 kb = first.simplified().split(' ').value(1).toLongLong();
        if (kb > 0)
            return QStringLiteral("%1 GB").arg(qRound(kb / 1024.0 / 1024.0));
    }
    return {};
}
