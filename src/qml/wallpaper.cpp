#include "wallpaper.h"
#include "featherconfig.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QScreen>
#include <QStandardPaths>
#include <algorithm>

#define CFG FeatherConfig::instance()

static const QStringList imageSuffixes{QStringLiteral("jpg"), QStringLiteral("jpeg"), QStringLiteral("png"),
                                       QStringLiteral("webp"), QStringLiteral("jxl"), QStringLiteral("avif")};

static bool isImage(const QFileInfo &fi)
{
    return fi.isFile() && imageSuffixes.contains(fi.suffix().toLower());
}

static bool isPackage(const QString &dir)
{
    return QFileInfo(dir + QStringLiteral("/contents/images")).isDir();
}

// Images in a package folder, with their size from the "WxH" file name.
struct Candidate {
    QString file;
    int w = 0, h = 0;
};
static QList<Candidate> packageImages(const QString &dir, bool dark)
{
    QString sub = dir + QStringLiteral("/contents/images");
    if (dark && QFileInfo(dir + QStringLiteral("/contents/images_dark")).isDir())
        sub = dir + QStringLiteral("/contents/images_dark");
    static const QRegularExpression size(QStringLiteral("^(\\d+)x(\\d+)$"));
    QList<Candidate> out;
    for (const QFileInfo &fi : QDir(sub).entryInfoList(QDir::Files)) {
        if (!isImage(fi))
            continue;
        const auto m = size.match(fi.completeBaseName());
        out.append({fi.absoluteFilePath(), m.hasMatch() ? m.captured(1).toInt() : 0, m.hasMatch() ? m.captured(2).toInt() : 0});
    }
    return out;
}

QString Wallpaper::resolve(const QString &path, bool dark, int targetWidth)
{
    if (path.isEmpty())
        return {};
    if (!isPackage(path))
        return QFileInfo::exists(path) ? path : QString();

    // Landscape images first; then the smallest one at least as wide as the
    // screen, or else the largest.
    QList<Candidate> images = packageImages(path, dark);
    std::sort(images.begin(), images.end(), [](const Candidate &a, const Candidate &b) {
        const bool la = a.w >= a.h, lb = b.w >= b.h;
        return la != lb ? la : a.w < b.w;
    });
    const bool anyLandscape = std::any_of(images.begin(), images.end(), [](const Candidate &c) { return c.w >= c.h; });
    for (const Candidate &c : images)
        if ((c.w >= c.h || !anyLandscape) && c.w >= targetWidth)
            return c.file;
    for (auto it = images.rbegin(); it != images.rend(); ++it)
        if (it->w >= it->h || !anyLandscape)
            return it->file;
    return images.isEmpty() ? QString() : images.first().file;
}

QString Wallpaper::defaultPath()
{
    // FeatherShell's own wallpaper (built from wallpapers/ in the repo).
    return QStandardPaths::locate(QStandardPaths::GenericDataLocation, QStringLiteral("feathershell/wallpapers/Feather"),
                                  QStandardPaths::LocateDirectory);
}

static int screenWidth()
{
    int w = 1920;
    for (const QScreen *s : QGuiApplication::screens())
        w = std::max(w, int(s->geometry().width() * s->devicePixelRatio()));
    return w;
}

Wallpaper::Wallpaper(QObject *parent)
    : QObject(parent)
{
    connect(CFG, &FeatherConfig::changed, this, &Wallpaper::changed);
}

QString Wallpaper::type() const { return CFG->wallpaperType(); }
void Wallpaper::setType(const QString &t) { CFG->setWallpaperType(t); }
QString Wallpaper::path() const { return CFG->wallpaperPath(); }
void Wallpaper::setPath(const QString &p) { CFG->setWallpaperType(QStringLiteral("image")); CFG->setWallpaperPath(p); }
QColor Wallpaper::color() const { return CFG->wallpaperColor(); }
void Wallpaper::setColor(const QColor &c) { CFG->setWallpaperType(QStringLiteral("color")); CFG->setWallpaperColor(c); }
QString Wallpaper::fillMode() const { return CFG->wallpaperFill(); }
void Wallpaper::setFillMode(const QString &f) { CFG->setWallpaperFill(f); }
bool Wallpaper::dimInDarkMode() const { return CFG->wallpaperDimInDarkMode(); }
void Wallpaper::setDimInDarkMode(bool on) { CFG->setWallpaperDimInDarkMode(on); }

QUrl Wallpaper::source() const
{
    if (type() != QLatin1String("image"))
        return {};
    QString file = resolve(path(), CFG->darkMode(), screenWidth());
    if (file.isEmpty())
        file = resolve(defaultPath(), CFG->darkMode(), screenWidth());
    return file.isEmpty() ? QUrl() : QUrl::fromLocalFile(file);
}

QVariantList Wallpaper::available()
{
    if (!m_scanned)
        scan(); // first read: no change signal while a binding is reading
    return m_available;
}

void Wallpaper::refresh()
{
    scan();
    Q_EMIT availableChanged();
}

void Wallpaper::scan()
{
    m_scanned = true;
    m_available.clear();
    QSet<QString> seen;
    // FeatherShell's own wallpapers first, then any others installed
    // (~/.local/share/wallpapers, other desktops' collections).
    QStringList roots = QStandardPaths::locateAll(QStandardPaths::GenericDataLocation, QStringLiteral("feathershell/wallpapers"), QStandardPaths::LocateDirectory);
    roots += QStandardPaths::locateAll(QStandardPaths::GenericDataLocation, QStringLiteral("wallpapers"), QStandardPaths::LocateDirectory);
    for (const QString &root : roots) {
        for (const QFileInfo &fi : QDir(root).entryInfoList(QDir::Dirs | QDir::Files | QDir::NoDotAndDotDot, QDir::Name | QDir::IgnoreCase)) {
            const QString path = fi.absoluteFilePath();
            QString name, preview;
            bool hasDark = false;
            if (fi.isDir() && isPackage(path)) {
                if (seen.contains(fi.fileName()))
                    continue; // same package in a lower-priority folder
                seen.insert(fi.fileName());
                QFile meta(path + QStringLiteral("/metadata.json"));
                if (meta.open(QIODevice::ReadOnly))
                    name = QJsonDocument::fromJson(meta.readAll()).object().value(QStringLiteral("KPlugin")).toObject().value(QStringLiteral("Name")).toString();
                if (name.isEmpty())
                    name = fi.fileName();
                preview = resolve(path, false, 640);
                hasDark = QFileInfo(path + QStringLiteral("/contents/images_dark")).isDir();
            } else if (isImage(fi)) {
                name = fi.completeBaseName().replace(QLatin1Char('-'), QLatin1Char(' ')).replace(QLatin1Char('_'), QLatin1Char(' '));
                preview = path;
            } else {
                continue;
            }
            if (preview.isEmpty())
                continue;
            m_available.append(QVariantMap{{QStringLiteral("path"), path},
                                           {QStringLiteral("name"), name},
                                           {QStringLiteral("preview"), QUrl::fromLocalFile(preview)},
                                           {QStringLiteral("hasDark"), hasDark}});
        }
    }
    // The default wallpaper goes first.
    const QString def = defaultPath();
    for (int k = 0; k < m_available.size(); ++k)
        if (m_available[k].toMap().value(QStringLiteral("path")).toString() == def) {
            m_available.move(k, 0);
            break;
        }
}

void Wallpaper::addImage(const QUrl &file)
{
    const QString src = file.toLocalFile();
    if (!isImage(QFileInfo(src)))
        return;
    const QString dir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation) + QStringLiteral("/wallpapers");
    QString dest = src;
    if (!src.startsWith(dir + QLatin1Char('/'))) {
        QDir().mkpath(dir);
        dest = dir + QLatin1Char('/') + QFileInfo(src).fileName();
        if (QFileInfo::exists(dest) && QFileInfo(dest).size() != QFileInfo(src).size())
            dest = dir + QLatin1Char('/') + QFileInfo(src).completeBaseName() + QStringLiteral("-") +
                QString::number(QFileInfo(src).lastModified().toSecsSinceEpoch()) + QLatin1Char('.') + QFileInfo(src).suffix();
        if (!QFileInfo::exists(dest))
            QFile::copy(src, dest);
    }
    setPath(dest);
    refresh();
}
