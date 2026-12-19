#include "featherpalette.h"

#include <QDir>
#include <QFile>
#include <QSaveFile>
#include <QStandardPaths>

namespace FeatherPalette
{

QPalette palette(bool dark, const QColor &accent)
{
    const QColor window = dark ? QColor(0x2a, 0x2a, 0x2c) : QColor(0xec, 0xec, 0xec);
    const QColor base = dark ? QColor(0x1e, 0x1e, 0x1e) : QColor(0xff, 0xff, 0xff);
    const QColor altBase = dark ? QColor(0x26, 0x26, 0x28) : QColor(0xf4, 0xf5, 0xf5);
    const QColor text = dark ? QColor(0xf5, 0xf5, 0xf7) : QColor(0x1d, 0x1d, 0x1f);
    const QColor dim = dark ? QColor(0x98, 0x98, 0x9d) : QColor(0x86, 0x86, 0x8b);
    const QColor button = dark ? QColor(0x3a, 0x3a, 0x3c) : QColor(0xff, 0xff, 0xff);

    QPalette p;
    for (auto group : {QPalette::Active, QPalette::Inactive}) {
        p.setColor(group, QPalette::Window, window);
        p.setColor(group, QPalette::WindowText, text);
        p.setColor(group, QPalette::Base, base);
        p.setColor(group, QPalette::AlternateBase, altBase);
        p.setColor(group, QPalette::Text, text);
        p.setColor(group, QPalette::PlaceholderText, dim);
        p.setColor(group, QPalette::Button, button);
        p.setColor(group, QPalette::ButtonText, text);
        p.setColor(group, QPalette::BrightText, QColor(0xff, 0x45, 0x3a));
        p.setColor(group, QPalette::ToolTipBase, dark ? QColor(0x3a, 0x3a, 0x3c) : QColor(0xff, 0xff, 0xff));
        p.setColor(group, QPalette::ToolTipText, text);
        p.setColor(group, QPalette::Highlight, accent);
        p.setColor(group, QPalette::HighlightedText, Qt::white);
        p.setColor(group, QPalette::Link, accent);
        p.setColor(group, QPalette::LinkVisited, accent.darker(120));
        p.setColor(group, QPalette::Accent, accent);
        p.setColor(group, QPalette::Light, dark ? QColor(0x4a, 0x4a, 0x4c) : QColor(0xff, 0xff, 0xff));
        p.setColor(group, QPalette::Midlight, dark ? QColor(0x40, 0x40, 0x42) : QColor(0xe0, 0xe0, 0xe0));
        p.setColor(group, QPalette::Mid, dark ? QColor(0x30, 0x30, 0x32) : QColor(0xc8, 0xc8, 0xc8));
        p.setColor(group, QPalette::Dark, dark ? QColor(0x18, 0x18, 0x1a) : QColor(0xa0, 0xa0, 0xa0));
        p.setColor(group, QPalette::Shadow, QColor(0, 0, 0, dark ? 160 : 80));
    }
    // Selections in unfocused windows go gray, as on macOS.
    p.setColor(QPalette::Inactive, QPalette::Highlight, dark ? QColor(0x46, 0x46, 0x48) : QColor(0xdc, 0xdc, 0xdc));
    p.setColor(QPalette::Inactive, QPalette::HighlightedText, text);

    p = QPalette(p);
    const QColor disabledText = dark ? QColor(0x63, 0x63, 0x66) : QColor(0xb0, 0xb0, 0xb3);
    for (int role = 0; role < QPalette::NColorRoles; ++role)
        p.setColor(QPalette::Disabled, QPalette::ColorRole(role), p.color(QPalette::Active, QPalette::ColorRole(role)));
    for (auto role : {QPalette::WindowText, QPalette::Text, QPalette::ButtonText, QPalette::PlaceholderText})
        p.setColor(QPalette::Disabled, role, disabledText);
    p.setColor(QPalette::Disabled, QPalette::Highlight, dark ? QColor(0x46, 0x46, 0x48) : QColor(0xdc, 0xdc, 0xdc));
    return p;
}

QColor titleBar(bool dark, bool active)
{
    if (dark)
        return active ? QColor(0x3a, 0x3a, 0x3c) : QColor(0x2c, 0x2c, 0x2e);
    return active ? QColor(0xec, 0xec, 0xec) : QColor(0xf6, 0xf6, 0xf6);
}

QColor titleText(bool dark, bool active)
{
    QColor c = dark ? QColor(0xe5, 0xe5, 0xe7) : QColor(0x4d, 0x4d, 0x4d);
    if (!active)
        c.setAlpha(140);
    return c;
}

QColor titleSeparator(bool dark)
{
    return dark ? QColor(0, 0, 0, 120) : QColor(0, 0, 0, 30);
}

QString colorSchemeFile(bool dark, const QColor &accent)
{
    const QPalette p = palette(dark, accent);
    auto c = [](const QColor &col) {
        return QStringLiteral("%1,%2,%3").arg(col.red()).arg(col.green()).arg(col.blue());
    };
    const QColor negative(0xff, 0x45, 0x3a), neutral(0xff, 0x9f, 0x0a), positive(0x30, 0xd1, 0x58);

    auto group = [&](const QString &name, const QColor &bg, const QColor &bgAlt, const QColor &fg) {
        return QStringLiteral("[Colors:%1]\n"
                              "BackgroundNormal=%2\nBackgroundAlternate=%3\n"
                              "ForegroundNormal=%4\nForegroundInactive=%5\nForegroundActive=%6\n"
                              "ForegroundLink=%6\nForegroundVisited=%7\n"
                              "ForegroundNegative=%8\nForegroundNeutral=%9\nForegroundPositive=%10\n"
                              "DecorationFocus=%6\nDecorationHover=%6\n\n")
            .arg(name, c(bg), c(bgAlt), c(fg), c(p.color(QPalette::PlaceholderText)), c(accent), c(accent.darker(120)),
                 c(negative), c(neutral))
            .arg(c(positive));
    };

    const QString name = dark ? QStringLiteral("FeatherDark") : QStringLiteral("FeatherLight");
    QString text = QStringLiteral("[General]\nColorScheme=%1\nName=Feather %2\n\n[KDE]\ncontrast=4\n\n"
                                  "[ColorEffects:Inactive]\nEnable=false\n\n[ColorEffects:Disabled]\nEnable=false\n\n")
                       .arg(name, dark ? QStringLiteral("Dark") : QStringLiteral("Light"));
    const QColor text1 = p.color(QPalette::Text);
    text += group(QStringLiteral("Window"), p.color(QPalette::Window), p.color(QPalette::AlternateBase), text1);
    text += group(QStringLiteral("View"), p.color(QPalette::Base), p.color(QPalette::AlternateBase), text1);
    text += group(QStringLiteral("Button"), p.color(QPalette::Button), p.color(QPalette::Midlight), text1);
    text += group(QStringLiteral("Header"), p.color(QPalette::Window), p.color(QPalette::Window), text1);
    text += group(QStringLiteral("Selection"), accent, accent.darker(110), Qt::white);
    text += group(QStringLiteral("Tooltip"), p.color(QPalette::ToolTipBase), p.color(QPalette::ToolTipBase), p.color(QPalette::ToolTipText));
    text += group(QStringLiteral("Complementary"), QColor(0x1e, 0x1e, 0x1e), QColor(0x2a, 0x2a, 0x2c), QColor(0xf5, 0xf5, 0xf7));

    QString dir = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
    if (dir.isEmpty())
        dir = QDir::tempPath();
    dir += QStringLiteral("/feathershell");
    QDir().mkpath(dir);
    const QString path = QStringLiteral("%1/%2-%3.colors").arg(dir, name, accent.name().mid(1));
    if (!QFile::exists(path)) {
        QSaveFile f(path);
        if (f.open(QIODevice::WriteOnly)) {
            f.write(text.toUtf8());
            f.commit();
        }
    }
    return path;
}

}
