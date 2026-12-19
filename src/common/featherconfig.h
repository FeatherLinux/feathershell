#pragma once

#include <QColor>
#include <QObject>
#include <QStringList>

class QFileSystemWatcher;
class QSettings;
class QTimer;

// FeatherShell's settings, stored with QSettings (INI) in
// ~/.config/feathershell/feathershell.conf, or the file in $FEATHERSHELL_CONFIG.
// Every FeatherShell process (shell, apps, platform theme, window decoration)
// reads it through this class; changes written by one process reach the
// others through a file watcher. Plain Qt on purpose: FeatherShell's own
// settings don't depend on KDE or on the compositor.
class FeatherConfig : public QObject
{
    Q_OBJECT
public:
    static FeatherConfig *instance();
    static QString filePath();

    bool darkMode() const;
    void setDarkMode(bool on);
    QColor accentColor() const;
    void setAccentColor(const QColor &c);

    QStringList pinnedApps() const;
    void setPinnedApps(const QStringList &apps);
    int dockIconSize() const;
    void setDockIconSize(int px);
    bool dockMagnification() const;
    void setDockMagnification(bool on);
    int dockMagnifiedSize() const;
    void setDockMagnifiedSize(int px);
    bool dockAutoHide() const;
    void setDockAutoHide(bool on);

    QString clockFormat() const;
    void setClockFormat(const QString &f);
    bool showWorkspaces() const;
    void setShowWorkspaces(bool on);
    bool doNotDisturb() const;
    void setDoNotDisturb(bool on);

    // Wallpaper: an image (a file, or a KDE-style wallpaper package folder)
    // or a solid color.
    QString wallpaperType() const; // "image" or "color"
    void setWallpaperType(const QString &t);
    QString wallpaperPath() const; // empty: the default wallpaper
    void setWallpaperPath(const QString &p);
    QColor wallpaperColor() const;
    void setWallpaperColor(const QColor &c);
    QString wallpaperFill() const; // "fill", "fit" or "center"
    void setWallpaperFill(const QString &f);
    bool wallpaperDimInDarkMode() const;
    void setWallpaperDimInDarkMode(bool on);

    static QColor defaultAccent() { return QColor(0x0a, 0x84, 0xff); }

Q_SIGNALS:
    // Any value changed, here or in another process.
    void changed();

private:
    explicit FeatherConfig(QObject *parent = nullptr);
    QVariant read(const char *key, const QVariant &def) const;
    void write(const char *key, const QVariant &value);
    static void migrate(const QString &path);
    void watch();
    QByteArray stamp() const;

    QSettings *m_settings;
    QFileSystemWatcher *m_watcher;
    QTimer *m_reload;
    QByteArray m_stamp; // mtime + size of the file when last read
};
