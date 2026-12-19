#include "featherconfig.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QSettings>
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
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/feathershell/feathershell.conf");
}

// Early builds kept settings in ~/.config/feathershellrc (KConfig). Its INI
// layout reads fine with QSettings, so move it into place once.
void FeatherConfig::migrate(const QString &path)
{
    if (QFile::exists(path))
        return;
    const QString old = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + QStringLiteral("/feathershellrc");
    if (QFile::exists(old)) {
        QDir().mkpath(QFileInfo(path).absolutePath());
        QFile::rename(old, path);
    }
}

FeatherConfig::FeatherConfig(QObject *parent)
    : QObject(parent)
    , m_settings(nullptr)
    , m_watcher(nullptr)
    , m_reload(new QTimer(this))
{
    migrate(filePath());
    m_settings = new QSettings(filePath(), QSettings::IniFormat, this);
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
        m_settings->sync(); // re-reads the file
        Q_EMIT changed();
    });
    // QSettings saves by writing a new file and renaming it over the old one,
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

QVariant FeatherConfig::read(const char *key, const QVariant &def) const
{
    return m_settings->value(QLatin1String(key), def);
}

void FeatherConfig::write(const char *key, const QVariant &value)
{
    const QString k = QLatin1String(key);
    if (m_settings->contains(k) && m_settings->value(k) == value)
        return;
    m_settings->setValue(k, value);
    m_settings->sync();
    m_stamp = stamp(); // our own write: already up to date
    Q_EMIT changed();
}

bool FeatherConfig::darkMode() const { return read("Appearance/ColorScheme", QStringLiteral("light")).toString() == QLatin1String("dark"); }
void FeatherConfig::setDarkMode(bool on) { write("Appearance/ColorScheme", on ? QStringLiteral("dark") : QStringLiteral("light")); }

// Stored as "rrggbb": INI treats '#' and ',' specially. Older files hold "r,g,b".
QColor FeatherConfig::accentColor() const
{
    const QVariant v = read("Appearance/AccentColor", QVariant());
    const QStringList rgb = v.toStringList();
    if (rgb.size() == 3)
        return QColor(rgb[0].toInt(), rgb[1].toInt(), rgb[2].toInt());
    const QColor c(QLatin1Char('#') + v.toString());
    return c.isValid() ? c : defaultAccent();
}
void FeatherConfig::setAccentColor(const QColor &c) { write("Appearance/AccentColor", c.name().mid(1)); }

QStringList FeatherConfig::pinnedApps() const
{
    if (m_settings->contains(QStringLiteral("Dock/PinnedApps")))
        return read("Dock/PinnedApps", {}).toStringList();
    return {QStringLiteral("org.kde.dolphin"), QStringLiteral("firefox"), QStringLiteral("org.kde.konsole"),
            QStringLiteral("org.kde.kate"), QStringLiteral("org.feathershell.settings")};
}
void FeatherConfig::setPinnedApps(const QStringList &apps) { write("Dock/PinnedApps", apps); }
int FeatherConfig::dockIconSize() const { return read("Dock/IconSize", 52).toInt(); }
void FeatherConfig::setDockIconSize(int px) { write("Dock/IconSize", px); }
bool FeatherConfig::dockMagnification() const { return read("Dock/Magnification", true).toBool(); }
void FeatherConfig::setDockMagnification(bool on) { write("Dock/Magnification", on); }
int FeatherConfig::dockMagnifiedSize() const { return read("Dock/MagnifiedSize", 80).toInt(); }
void FeatherConfig::setDockMagnifiedSize(int px) { write("Dock/MagnifiedSize", px); }
bool FeatherConfig::dockAutoHide() const { return read("Dock/AutoHide", false).toBool(); }
void FeatherConfig::setDockAutoHide(bool on) { write("Dock/AutoHide", on); }

QString FeatherConfig::clockFormat() const { return read("MenuBar/ClockFormat", QStringLiteral("ddd MMM d   h:mm AP")).toString(); }
void FeatherConfig::setClockFormat(const QString &f) { write("MenuBar/ClockFormat", f); }
bool FeatherConfig::showWorkspaces() const { return read("MenuBar/ShowWorkspaces", true).toBool(); }
void FeatherConfig::setShowWorkspaces(bool on) { write("MenuBar/ShowWorkspaces", on); }
bool FeatherConfig::doNotDisturb() const { return read("Notifications/DoNotDisturb", false).toBool(); }
void FeatherConfig::setDoNotDisturb(bool on) { write("Notifications/DoNotDisturb", on); }

QString FeatherConfig::wallpaperType() const { return read("Wallpaper/Type", QStringLiteral("image")).toString(); }
void FeatherConfig::setWallpaperType(const QString &t) { write("Wallpaper/Type", t); }
QString FeatherConfig::wallpaperPath() const { return read("Wallpaper/Path", QString()).toString(); }
void FeatherConfig::setWallpaperPath(const QString &p) { write("Wallpaper/Path", p); }
QColor FeatherConfig::wallpaperColor() const
{
    const QColor c(QLatin1Char('#') + read("Wallpaper/Color", QStringLiteral("1c4a7a")).toString());
    return c.isValid() ? c : QColor(0x1c, 0x4a, 0x7a);
}
void FeatherConfig::setWallpaperColor(const QColor &c) { write("Wallpaper/Color", c.name().mid(1)); }
QString FeatherConfig::wallpaperFill() const { return read("Wallpaper/Fill", QStringLiteral("fill")).toString(); }
void FeatherConfig::setWallpaperFill(const QString &f) { write("Wallpaper/Fill", f); }
bool FeatherConfig::wallpaperDimInDarkMode() const { return read("Wallpaper/DimInDarkMode", false).toBool(); }
void FeatherConfig::setWallpaperDimInDarkMode(bool on) { write("Wallpaper/DimInDarkMode", on); }
