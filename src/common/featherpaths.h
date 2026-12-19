#pragma once

#include <QStringList>

// Where FeatherShell's installed data lives. Data that isn't a Qt or KDE
// plugin goes in <datadir>/feathershell/<component> (e.g. /usr/share/feathershell/qml),
// found through XDG_DATA_DIRS so a build tree can stand in for an install.
namespace FeatherPaths
{
// Existing <xdg data dir>/feathershell/<component> folders, most important first.
QStringList dataDirs(const QString &component);

// Import paths for FeatherShell's QML-only modules (FeatherUI, ...).
// Apps add these to their QQmlEngine.
QStringList qmlImportPaths();
}
