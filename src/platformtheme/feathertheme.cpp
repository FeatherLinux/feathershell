#include "feathertheme.h"
#include "featherconfig.h"
#include "featherpalette.h"

#include <QCoreApplication>
#include <QDir>
#include <QGuiApplication>
#include <QIcon>
#include <QPluginLoader>
#include <qpa/qplatformthemeplugin.h>
#include <qpa/qwindowsysteminterface.h>

bool FeatherTheme::s_loadingPortal = false;

// Qt's portal theme ships as a plugin of its own; borrow its dialogs. It
// creates a "base" theme for the desktop, which would be this theme again:
// while it loads, FeatherThemePlugin declines, so it uses Qt's generic one.
static QPlatformTheme *loadPortalTheme()
{
    FeatherTheme::s_loadingPortal = true;
    QPlatformTheme *theme = nullptr;
    for (const QString &dir : QCoreApplication::libraryPaths()) {
        QPluginLoader loader(dir + QStringLiteral("/platformthemes/libqxdgdesktopportal.so"));
        if (auto *plugin = qobject_cast<QPlatformThemePlugin *>(loader.instance())) {
            theme = plugin->create(QStringLiteral("xdgdesktopportal"), {});
            break;
        }
    }
    FeatherTheme::s_loadingPortal = false;
    return theme;
}

FeatherTheme::FeatherTheme()
{
    // Kirigami / Qt Quick Controls apps: the desktop style follows our palette.
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE"))
        qputenv("QT_QUICK_CONTROLS_STYLE", "org.kde.desktop");

    m_portal = loadPortalTheme();
    reload();
    QObject::connect(FeatherConfig::instance(), &FeatherConfig::changed, FeatherConfig::instance(), [this] {
        const bool wasDark = colorScheme() == Qt::ColorScheme::Dark;
        reload();
        QWindowSystemInterface::handleThemeChange();
        // KDE apps set their palette explicitly at startup (from the color
        // scheme), so a theme change alone doesn't reach them.
        if (qGuiApp)
            QGuiApplication::setPalette(m_palette);
        if (wasDark != (colorScheme() == Qt::ColorScheme::Dark))
            QIcon::setThemeName(themeHint(SystemIconThemeName).toString());
    });
}

FeatherTheme::~FeatherTheme()
{
    delete m_portal;
}

void FeatherTheme::reload()
{
    auto *cfg = FeatherConfig::instance();
    m_palette = FeatherPalette::palette(cfg->darkMode(), cfg->accentColor());

    // KDE apps take many colors from a KDE color scheme rather than the Qt
    // palette. Point them at one generated from the same palette, without
    // touching kdeglobals (which a Plasma session on this account also uses).
    const QString scheme = FeatherPalette::colorSchemeFile(cfg->darkMode(), cfg->accentColor());
    if (auto *app = QCoreApplication::instance())
        app->setProperty("KDE_COLOR_SCHEME_PATH", scheme);

    m_font = QFont(QStringLiteral("Inter"), 10);
    m_smallFont = QFont(QStringLiteral("Inter"), 9);
    m_fixedFont = QFont(QStringLiteral("monospace"), 10);
    m_fixedFont.setStyleHint(QFont::TypeWriter);
    m_titleFont = m_font;
    m_titleFont.setWeight(QFont::DemiBold);
}

const QPalette *FeatherTheme::palette(Palette type) const
{
    return type == SystemPalette ? &m_palette : nullptr;
}

const QFont *FeatherTheme::font(Font type) const
{
    switch (type) {
    case FixedFont:
        return &m_fixedFont;
    case SmallFont:
    case MiniFont:
    case TipLabelFont:
        return &m_smallFont;
    case TitleBarFont:
    case DockWidgetTitleFont:
        return &m_titleFont;
    default:
        return &m_font;
    }
}

Qt::ColorScheme FeatherTheme::colorScheme() const
{
    return FeatherConfig::instance()->darkMode() ? Qt::ColorScheme::Dark : Qt::ColorScheme::Light;
}

QVariant FeatherTheme::themeHint(ThemeHint hint) const
{
    switch (hint) {
    case SystemIconThemeName:
        return FeatherConfig::instance()->darkMode() ? QStringLiteral("breeze-dark") : QStringLiteral("breeze");
    case SystemIconFallbackThemeName:
        return QStringLiteral("hicolor");
    case StyleNames:
        return QStringList{QStringLiteral("Breeze"), QStringLiteral("Fusion")};
    case DialogButtonBoxLayout:
        return 1; // QDialogButtonBox::MacLayout: Cancel on the left, the default action on the right
    case DialogButtonBoxButtonsHaveIcons:
        return false;
    case ShowShortcutsInContextMenus:
        return true;
    case ToolButtonStyle:
        return Qt::ToolButtonIconOnly;
    case ToolBarIconSize:
        return 22;
    case WheelScrollLines:
        return 3;
    case UiEffects:
        return int(AnimateMenuUiEffect | FadeMenuUiEffect | AnimateComboUiEffect | AnimateTooltipUiEffect | FadeTooltipUiEffect);
    default:
        return QGenericUnixTheme::themeHint(hint);
    }
}

bool FeatherTheme::usePlatformNativeDialog(DialogType type) const
{
    if (type == FileDialog && m_portal)
        return m_portal->usePlatformNativeDialog(type);
    return QGenericUnixTheme::usePlatformNativeDialog(type);
}

QPlatformDialogHelper *FeatherTheme::createPlatformDialogHelper(DialogType type) const
{
    if (type == FileDialog && m_portal)
        return m_portal->createPlatformDialogHelper(type);
    return QGenericUnixTheme::createPlatformDialogHelper(type);
}
