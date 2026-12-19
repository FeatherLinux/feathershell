#pragma once

#include <QColor>
#include <QObject>
#include <QStringList>
#include <KSharedConfig>

class QFileSystemWatcher;
class QTimer;

// FeatherShell's settings, stored in ~/.config/feathershellrc (or the file in
// $FEATHERSHELL_CONFIG). Every FeatherShell process (shell, apps, platform
// theme, window decoration) reads it through this class; changes written by
// one process reach the others through a file watcher.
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

    static QColor defaultAccent() { return QColor(0x0a, 0x84, 0xff); }

Q_SIGNALS:
    // Any value changed, here or in another process.
    void changed();

private:
    explicit FeatherConfig(QObject *parent = nullptr);
    template<typename T> T read(const char *group, const char *key, const T &def) const;
    template<typename T> void write(const char *group, const char *key, const T &value);
    void watch();
    QByteArray stamp() const;

    KSharedConfig::Ptr m_config;
    QFileSystemWatcher *m_watcher;
    QTimer *m_reload;
    QByteArray m_stamp; // mtime + size of the file when last read
};
