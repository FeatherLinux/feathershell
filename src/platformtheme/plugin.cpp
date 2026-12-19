#include "feathertheme.h"
#include <qpa/qplatformthemeplugin.h>

class FeatherThemePlugin : public QPlatformThemePlugin
{
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QPlatformThemeFactoryInterface_iid FILE "feathershell.json")
public:
    QPlatformTheme *create(const QString &key, const QStringList &) override
    {
        if (FeatherTheme::s_loadingPortal)
            return nullptr;
        return key.compare(QLatin1String("feathershell"), Qt::CaseInsensitive) == 0 ? new FeatherTheme : nullptr;
    }
};

#include "plugin.moc"
