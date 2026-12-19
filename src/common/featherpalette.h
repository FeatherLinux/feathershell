#pragma once

#include <QColor>
#include <QPalette>

// FeatherShell's colors, in one place for apps (platform theme), window
// title bars (decoration) and the shell's QML Theme.
namespace FeatherPalette
{
QPalette palette(bool dark, const QColor &accent);

// Writes the palette as a KDE color scheme (KColorScheme reads those for
// view backgrounds, selection, link colors, ...) and returns its path.
QString colorSchemeFile(bool dark, const QColor &accent);

QColor titleBar(bool dark, bool active);
QColor titleText(bool dark, bool active);
QColor titleSeparator(bool dark);
}
