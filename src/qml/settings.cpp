#include "settings.h"
#include "featherconfig.h"

#define CFG FeatherConfig::instance()

FeatherSettings::FeatherSettings(QObject *parent)
    : QObject(parent)
{
    connect(CFG, &FeatherConfig::changed, this, &FeatherSettings::changed);
}

bool FeatherSettings::darkMode() const { return CFG->darkMode(); }
void FeatherSettings::setDarkMode(bool v) { CFG->setDarkMode(v); }
QColor FeatherSettings::accentColor() const { return CFG->accentColor(); }
void FeatherSettings::setAccentColor(const QColor &v) { CFG->setAccentColor(v); }
QStringList FeatherSettings::pinnedApps() const { return CFG->pinnedApps(); }
void FeatherSettings::setPinnedApps(const QStringList &v) { CFG->setPinnedApps(v); }
int FeatherSettings::dockIconSize() const { return CFG->dockIconSize(); }
void FeatherSettings::setDockIconSize(int v) { CFG->setDockIconSize(v); }
bool FeatherSettings::dockMagnification() const { return CFG->dockMagnification(); }
void FeatherSettings::setDockMagnification(bool v) { CFG->setDockMagnification(v); }
int FeatherSettings::dockMagnifiedSize() const { return CFG->dockMagnifiedSize(); }
void FeatherSettings::setDockMagnifiedSize(int v) { CFG->setDockMagnifiedSize(v); }
bool FeatherSettings::dockAutoHide() const { return CFG->dockAutoHide(); }
void FeatherSettings::setDockAutoHide(bool v) { CFG->setDockAutoHide(v); }
QString FeatherSettings::clockFormat() const { return CFG->clockFormat(); }
void FeatherSettings::setClockFormat(const QString &v) { CFG->setClockFormat(v); }
bool FeatherSettings::showWorkspaces() const { return CFG->showWorkspaces(); }
void FeatherSettings::setShowWorkspaces(bool v) { CFG->setShowWorkspaces(v); }
bool FeatherSettings::doNotDisturb() const { return CFG->doNotDisturb(); }
void FeatherSettings::setDoNotDisturb(bool v) { CFG->setDoNotDisturb(v); }

void FeatherSettings::pin(const QString &appId)
{
    QStringList apps = pinnedApps();
    if (!apps.contains(appId)) {
        apps.append(appId);
        setPinnedApps(apps);
    }
}

void FeatherSettings::unpin(const QString &appId)
{
    QStringList apps = pinnedApps();
    if (apps.removeAll(appId))
        setPinnedApps(apps);
}

bool FeatherSettings::isPinned(const QString &appId) const
{
    return pinnedApps().contains(appId);
}
