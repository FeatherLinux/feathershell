#include "featherpaths.h"

#include <QStandardPaths>

namespace FeatherPaths
{

QStringList dataDirs(const QString &component)
{
    return QStandardPaths::locateAll(QStandardPaths::GenericDataLocation, QStringLiteral("feathershell/") + component,
                                     QStandardPaths::LocateDirectory);
}

QStringList qmlImportPaths()
{
    return dataDirs(QStringLiteral("qml"));
}

}
