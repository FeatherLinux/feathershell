#include "featherconfig.h"

#include <KConfigGroup>
#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QLoggingCategory>
#include <QStandardPaths>
#include <QTimer>

Q_LOGGING_CATEGORY(lcConfig, "feathershell.config", QtWarningMsg)

FeatherConfig *FeatherConfig::instance()
{
    static FeatherConfig *self = new FeatherConfig(QCoreApplication::instance());
    return self;
}

QString FeatherConfig::filePath()
{
    // The FeatherShell session gives KWin its own XDG_CONFIG_HOME (so its
    // kwinrc doesn't touch Plasma's); it passes the real file path along.
    const QString env = qEnvironmentVariable("FEATHERSHELL_CONFIG");
    if (!env.isEmpty())
        return env;
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/feathershellrc");
}

FeatherConfig::FeatherConfig(QObject *parent)
    : QObject(parent)
    , m_config(KSharedConfig::openConfig(filePath(), KConfig::SimpleConfig))
    , m_watcher(nullptr)
    , m_reload(new QTimer(this))
{
    m_reload->setSingleShot(true);
    m_reload->setInterval(50);
    connect(m_reload, &QTimer::timeout, this, [this] {
        watch();
        // The folder changes for every app's config; only our file matters.
        const QByteArray now = stamp();
        if (now == m_stamp)
            return;
        m_stamp = now;
        qCDebug(lcConfig) << "reloading" << filePath();
        m_config->reparseConfiguration();
        Q_EMIT changed();
    });
    // KConfig saves by writing a new file and renaming it over the old one,
    // so watch the folder as well as the file. Don't postpone a pending
    // reload: a busy folder could otherwise delay it forever.
    m_stamp = stamp();

    // The platform theme creates this before the app has an event loop, and
    // a file watcher made then never delivers anything: start it once the
    // loop runs (queued calls wait for it).
    QMetaObject::invokeMethod(this, [this] {
        m_watcher = new QFileSystemWatcher(this);
        auto schedule = [this] {
            if (!m_reload->isActive())
                m_reload->start();
        };
        connect(m_watcher, &QFileSystemWatcher::fileChanged, this, schedule);
        connect(m_watcher, &QFileSystemWatcher::directoryChanged, this, schedule);
        watch();
        schedule(); // catch a change made before we were watching
    }, Qt::QueuedConnection);
}

void FeatherConfig::watch()
{
    if (!m_watcher)
        return;
    const QFileInfo fi(filePath());
    QDir().mkpath(fi.absolutePath());
    if (!m_watcher->directories().contains(fi.absolutePath()))
        m_watcher->addPath(fi.absolutePath());
    if (fi.exists() && !m_watcher->files().contains(fi.absoluteFilePath()))
        m_watcher->addPath(fi.absoluteFilePath());
}

QByteArray FeatherConfig::stamp() const
{
    const QFileInfo fi(filePath());
    if (!fi.exists())
        return {};
    return QByteArray::number(fi.lastModified().toMSecsSinceEpoch()) + '/' + QByteArray::number(fi.size());
}

template<typename T>
T FeatherConfig::read(const char *group, const char *key, const T &def) const
{
    return m_config->group(QString::fromLatin1(group)).readEntry(key, def);
}

template<typename T>
void FeatherConfig::write(const char *group, const char *key, const T &value)
{
    KConfigGroup g = m_config->group(QString::fromLatin1(group));
    if (g.hasKey(key) && g.readEntry(key, value) == value)
        return;
    g.writeEntry(key, value);
    m_config->sync();
    m_stamp = stamp(); // our own write: already up to date
    Q_EMIT changed();
}

bool FeatherConfig::darkMode() const { return read("Appearance", "ColorScheme", QStringLiteral("light")) == QLatin1String("dark"); }
void FeatherConfig::setDarkMode(bool on) { write("Appearance", "ColorScheme", on ? QStringLiteral("dark") : QStringLiteral("light")); }
QColor FeatherConfig::accentColor() const { return read("Appearance", "AccentColor", defaultAccent()); }
void FeatherConfig::setAccentColor(const QColor &c) { write("Appearance", "AccentColor", c); }

QStringList FeatherConfig::pinnedApps() const
{
    return read("Dock", "PinnedApps", QStringList{QStringLiteral("org.kde.dolphin"), QStringLiteral("firefox"), QStringLiteral("org.kde.konsole"),
                                                  QStringLiteral("org.kde.kate"), QStringLiteral("org.feathershell.settings")});
}
void FeatherConfig::setPinnedApps(const QStringList &apps) { write("Dock", "PinnedApps", apps); }
int FeatherConfig::dockIconSize() const { return read("Dock", "IconSize", 52); }
void FeatherConfig::setDockIconSize(int px) { write("Dock", "IconSize", px); }
bool FeatherConfig::dockMagnification() const { return read("Dock", "Magnification", true); }
void FeatherConfig::setDockMagnification(bool on) { write("Dock", "Magnification", on); }
int FeatherConfig::dockMagnifiedSize() const { return read("Dock", "MagnifiedSize", 80); }
void FeatherConfig::setDockMagnifiedSize(int px) { write("Dock", "MagnifiedSize", px); }
bool FeatherConfig::dockAutoHide() const { return read("Dock", "AutoHide", false); }
void FeatherConfig::setDockAutoHide(bool on) { write("Dock", "AutoHide", on); }

QString FeatherConfig::clockFormat() const { return read("MenuBar", "ClockFormat", QStringLiteral("ddd MMM d   h:mm AP")); }
void FeatherConfig::setClockFormat(const QString &f) { write("MenuBar", "ClockFormat", f); }
bool FeatherConfig::showWorkspaces() const { return read("MenuBar", "ShowWorkspaces", true); }
void FeatherConfig::setShowWorkspaces(bool on) { write("MenuBar", "ShowWorkspaces", on); }
bool FeatherConfig::doNotDisturb() const { return read("Notifications", "DoNotDisturb", false); }
void FeatherConfig::setDoNotDisturb(bool on) { write("Notifications", "DoNotDisturb", on); }
