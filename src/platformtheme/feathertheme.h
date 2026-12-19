#pragma once

#include <QFont>
#include <QPalette>
#include <QtGui/private/qgenericunixtheme_p.h>

// QT_QPA_PLATFORMTHEME=feathershell: makes every Qt app follow FeatherShell's
// settings (light/dark, accent color), fonts and dialog conventions.
// Built on Qt's generic Unix theme, which keeps the global menu (DBusMenu)
// and tray icons (StatusNotifierItem) working; file dialogs go through the
// desktop portal (the KDE file picker in a FeatherShell session).
class FeatherTheme : public QGenericUnixTheme
{
public:
    FeatherTheme();
    ~FeatherTheme() override;

    const QPalette *palette(Palette type = SystemPalette) const override;
    const QFont *font(Font type = SystemFont) const override;
    QVariant themeHint(ThemeHint hint) const override;
    Qt::ColorScheme colorScheme() const override;

    bool usePlatformNativeDialog(DialogType type) const override;
    QPlatformDialogHelper *createPlatformDialogHelper(DialogType type) const override;

    static bool s_loadingPortal;

private:
    void reload();

    QPalette m_palette;
    QFont m_font;
    QFont m_smallFont;
    QFont m_fixedFont;
    QFont m_titleFont;
    QPlatformTheme *m_portal = nullptr;
};
