#pragma once

#include <QColor>
#include <QObject>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// FeatherSettings: the shared settings file (see FeatherConfig), for QML.
class FeatherSettings : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool darkMode READ darkMode WRITE setDarkMode NOTIFY changed)
    Q_PROPERTY(QColor accentColor READ accentColor WRITE setAccentColor NOTIFY changed)
    Q_PROPERTY(QStringList pinnedApps READ pinnedApps WRITE setPinnedApps NOTIFY changed)
    Q_PROPERTY(int dockIconSize READ dockIconSize WRITE setDockIconSize NOTIFY changed)
    Q_PROPERTY(bool dockMagnification READ dockMagnification WRITE setDockMagnification NOTIFY changed)
    Q_PROPERTY(int dockMagnifiedSize READ dockMagnifiedSize WRITE setDockMagnifiedSize NOTIFY changed)
    Q_PROPERTY(bool dockAutoHide READ dockAutoHide WRITE setDockAutoHide NOTIFY changed)
    Q_PROPERTY(QString clockFormat READ clockFormat WRITE setClockFormat NOTIFY changed)
    Q_PROPERTY(bool showWorkspaces READ showWorkspaces WRITE setShowWorkspaces NOTIFY changed)
    Q_PROPERTY(bool doNotDisturb READ doNotDisturb WRITE setDoNotDisturb NOTIFY changed)

public:
    explicit FeatherSettings(QObject *parent = nullptr);
    static FeatherSettings *create(QQmlEngine *, QJSEngine *) { return new FeatherSettings; }

    bool darkMode() const;
    void setDarkMode(bool v);
    QColor accentColor() const;
    void setAccentColor(const QColor &v);
    QStringList pinnedApps() const;
    void setPinnedApps(const QStringList &v);
    int dockIconSize() const;
    void setDockIconSize(int v);
    bool dockMagnification() const;
    void setDockMagnification(bool v);
    int dockMagnifiedSize() const;
    void setDockMagnifiedSize(int v);
    bool dockAutoHide() const;
    void setDockAutoHide(bool v);
    QString clockFormat() const;
    void setClockFormat(const QString &v);
    bool showWorkspaces() const;
    void setShowWorkspaces(bool v);
    bool doNotDisturb() const;
    void setDoNotDisturb(bool v);

    Q_INVOKABLE void pin(const QString &appId);
    Q_INVOKABLE void unpin(const QString &appId);
    Q_INVOKABLE bool isPinned(const QString &appId) const;

Q_SIGNALS:
    void changed();
};
