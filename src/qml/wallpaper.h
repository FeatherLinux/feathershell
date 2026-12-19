#pragma once

#include <QColor>
#include <QObject>
#include <QUrl>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// The desktop wallpaper: settings (stored in FeatherShell's settings file),
// the image to show right now, and the wallpapers installed on the system.
//
// Wallpapers are found in every <xdg data dir>/wallpapers folder
// (/usr/share/wallpapers, ~/.local/share/wallpapers, ...). Each entry is
// either an image file or a KDE-style package (Name/contents/images/WxH.png,
// optionally images_dark/ for dark mode, metadata.json for the name).
class Wallpaper : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString type READ type WRITE setType NOTIFY changed)          // "image" or "color"
    Q_PROPERTY(QString path READ path WRITE setPath NOTIFY changed)          // file or package folder; "" = default
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY changed)
    Q_PROPERTY(QString fillMode READ fillMode WRITE setFillMode NOTIFY changed) // "fill", "fit", "center"
    Q_PROPERTY(bool dimInDarkMode READ dimInDarkMode WRITE setDimInDarkMode NOTIFY changed)
    // The image file to show now (follows dark mode for packages with a dark variant).
    Q_PROPERTY(QUrl source READ source NOTIFY changed)
    // The wallpaper used while path is empty.
    Q_PROPERTY(QString defaultPath READ defaultPath CONSTANT)
    // [{ path, name, preview (url), hasDark }]
    Q_PROPERTY(QVariantList available READ available NOTIFY availableChanged)

public:
    explicit Wallpaper(QObject *parent = nullptr);

    QString type() const;
    void setType(const QString &t);
    QString path() const;
    void setPath(const QString &p);
    QColor color() const;
    void setColor(const QColor &c);
    QString fillMode() const;
    void setFillMode(const QString &f);
    bool dimInDarkMode() const;
    void setDimInDarkMode(bool on);
    QUrl source() const;
    QVariantList available();

    // Rescans the wallpaper folders.
    Q_INVOKABLE void refresh();
    // Uses an image from anywhere: it's copied into ~/.local/share/wallpapers
    // so it stays in the list (and keeps working if the original moves).
    Q_INVOKABLE void addImage(const QUrl &file);

    // Picks the image file for a wallpaper (file or package) at a size.
    static QString resolve(const QString &path, bool dark, int targetWidth);
    static QString defaultPath();

Q_SIGNALS:
    void changed();
    void availableChanged();

private:
    void scan();
    QVariantList m_available;
    bool m_scanned = false;
};
