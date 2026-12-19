// Renders FeatherShell's own wallpapers as KDE-style packages:
//   <out>/<Name>/metadata.json
//   <out>/<Name>/contents/images/<W>x<H>.jpg
//   <out>/<Name>/contents/images_dark/<W>x<H>.jpg
//
// Everything is drawn from code, so the repo holds no large images and the
// output is the same on every build (fixed random seeds).
//
// Usage: feathershell-wallgen <output folder>

#include <QDir>
#include <QFile>
#include <QImage>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLinearGradient>
#include <QPainter>
#include <QPainterPath>
#include <QRadialGradient>
#include <QRandomGenerator>
#include <QtMath>

#include <cstdio>
#include <functional>

// Designs are drawn on a 1600x900 canvas, scaled to cover the output.
static constexpr qreal CW = 1600, CH = 900;

struct Stop {
    qreal at;
    QColor color;
};

static QColor mix(const QColor &a, const QColor &b, qreal t)
{
    return QColor::fromRgbF(a.redF() + (b.redF() - a.redF()) * t, a.greenF() + (b.greenF() - a.greenF()) * t,
                            a.blueF() + (b.blueF() - a.blueF()) * t, a.alphaF() + (b.alphaF() - a.alphaF()) * t);
}

static QColor ramp(const QList<Stop> &stops, qreal t)
{
    if (t <= stops.first().at)
        return stops.first().color;
    for (int i = 1; i < stops.size(); ++i)
        if (t <= stops[i].at)
            return mix(stops[i - 1].color, stops[i].color, (t - stops[i - 1].at) / (stops[i].at - stops[i - 1].at));
    return stops.last().color;
}

static QColor alpha(QColor c, qreal a)
{
    c.setAlphaF(a);
    return c;
}

static void verticalBackground(QPainter &p, const QList<Stop> &stops)
{
    QLinearGradient g(0, 0, 0, CH);
    for (const Stop &s : stops)
        g.setColorAt(s.at, s.color);
    p.fillRect(QRectF(0, 0, CW, CH), g);
}

// A soft round glow that fades to nothing.
static void glow(QPainter &p, QPointF c, qreal r, const QColor &color, qreal strength)
{
    QRadialGradient g(c, r);
    g.setColorAt(0, alpha(color, strength));
    g.setColorAt(0.45, alpha(color, strength * 0.55));
    g.setColorAt(1, alpha(color, 0));
    p.setPen(Qt::NoPen);
    p.setBrush(g);
    p.drawEllipse(c, r, r);
}

static void vignette(QPainter &p, qreal strength)
{
    QRadialGradient g(QPointF(CW / 2, CH / 2), CW * 0.75);
    g.setColorAt(0.55, QColor(0, 0, 0, 0));
    g.setColorAt(1, QColor::fromRgbF(0, 0, 0, strength));
    p.fillRect(QRectF(0, 0, CW, CH), g);
}

// ---------------------------------------------------------------- Feather
// One large, silky feather: thousands of fine barbs along a curved shaft.

struct FeatherPalette {
    QList<Stop> sky;
    QColor glowA, glowB;
    QList<Stop> barbs; // along the shaft, base to tip
    qreal barbAlpha;
    QColor shaft;
    qreal vignette;
};

static QPointF bezier(QPointF a, QPointF b, QPointF c, QPointF d, qreal t)
{
    const qreal u = 1 - t;
    return u * u * u * a + 3 * u * u * t * b + 3 * u * t * t * c + t * t * t * d;
}

static QPointF bezierTangent(QPointF a, QPointF b, QPointF c, QPointF d, qreal t)
{
    const qreal u = 1 - t;
    const QPointF v = 3 * u * u * (b - a) + 6 * u * t * (c - b) + 3 * t * t * (d - c);
    const qreal len = std::hypot(v.x(), v.y());
    return v / len;
}

static void drawFeather(QPainter &p, const FeatherPalette &pal)
{
    verticalBackground(p, pal.sky);
    glow(p, {1250, 170}, 760, pal.glowA, 0.55);
    glow(p, {260, 820}, 700, pal.glowB, 0.45);

    QRandomGenerator rng(7);
    const QPointF A(250, 860), B(600, 700), C(1000, 470), D(1390, 120);

    // Barbs on both sides; the lower side is shorter, like a real flight feather.
    const int perSide = 900;
    for (int side : {1, -1}) {
        qreal gapShift = 0; // feathers part in a few places
        for (int i = 0; i < perSide; ++i) {
            const qreal t = 0.03 + 0.95 * i / perSide;
            if (rng.bounded(1.0) < 0.012)
                gapShift = (rng.bounded(1.0) - 0.5) * 0.35;
            gapShift *= 0.985;

            const QPointF P = bezier(A, B, C, D, t);
            const QPointF T = bezierTangent(A, B, C, D, t);
            const QPointF N = side > 0 ? QPointF(T.y(), -T.x()) : QPointF(-T.y(), T.x());

            const qreal env = std::pow(std::sin(M_PI * std::min(1.0, t * 1.04)), 0.75) * (1.0 - 0.2 * t);
            const qreal len = (side > 0 ? 300 : 210) * env * (0.92 + 0.16 * rng.bounded(1.0));
            const qreal angle = qDegreesToRadians(32.0 + 10 * gapShift * 2);
            const QPointF dir = N * std::cos(angle) + T * std::sin(angle);

            QPainterPath barb(P);
            const QPointF end = P + dir * len + T * len * 0.18;
            barb.cubicTo(P + N * len * 0.45, P + dir * len * 0.85 + N * len * 0.05, end);

            const qreal a = pal.barbAlpha * (0.55 + 0.45 * env) * (0.7 + 0.3 * rng.bounded(1.0));
            QLinearGradient g(P, end);
            const QColor c = ramp(pal.barbs, t);
            g.setColorAt(0, alpha(c, a));
            g.setColorAt(0.7, alpha(c.lighter(115), a * 0.8));
            g.setColorAt(1, alpha(c.lighter(130), 0));
            p.setPen(QPen(QBrush(g), 1.15, Qt::SolidLine, Qt::RoundCap));
            p.setBrush(Qt::NoBrush);
            p.drawPath(barb);
        }
    }

    // Down near the base: short, fluffier barbs.
    for (int i = 0; i < 260; ++i) {
        const qreal t = 0.02 + 0.14 * rng.bounded(1.0);
        const QPointF P = bezier(A, B, C, D, t);
        const qreal ang = rng.bounded(2 * M_PI);
        const qreal len = 30 + 70 * rng.bounded(1.0);
        const QPointF end = P + QPointF(std::cos(ang), std::sin(ang)) * len;
        QPainterPath fluff(P);
        fluff.quadTo(P + QPointF(std::cos(ang + 0.8), std::sin(ang + 0.8)) * len * 0.6, end);
        p.setPen(QPen(alpha(ramp(pal.barbs, 0), pal.barbAlpha * 0.5), 0.9));
        p.drawPath(fluff);
    }

    // The shaft, tapering toward the tip.
    for (int i = 0; i < 120; ++i) {
        const qreal t0 = i / 120.0, t1 = (i + 1) / 120.0;
        p.setPen(QPen(alpha(pal.shaft, 0.85 * (1 - 0.6 * t0)), 3.2 * (1 - 0.75 * t0), Qt::SolidLine, Qt::RoundCap));
        p.drawLine(bezier(A, B, C, D, t0), bezier(A, B, C, D, t1));
    }

    vignette(p, pal.vignette);
}

// ---------------------------------------------------------------- Drift
// Soft fields of color drifting into each other, like light through mist.

struct DriftPalette {
    QList<Stop> sky;
    QList<QColor> fields;
    QColor band;
    qreal bandAlpha;
    qreal vignette;
};

static void drawDrift(QPainter &p, const DriftPalette &pal)
{
    verticalBackground(p, pal.sky);
    QRandomGenerator rng(23);
    const QPointF spots[] = {{250, 200}, {1350, 160}, {800, 520}, {200, 820}, {1450, 780}, {1000, 120}, {550, 380}};
    for (int i = 0; i < int(std::size(spots)); ++i)
        glow(p, spots[i], 520 + rng.bounded(260), pal.fields[i % pal.fields.size()], 0.75);

    // Silk ribbons: each is many fine lines that drift apart and twist.
    p.setBrush(Qt::NoBrush);
    struct Ribbon { qreal y0, y1, lift, twist; int lines; };
    const Ribbon ribbons[] = {{620, 260, 260, 1.0, 160}, {760, 520, 180, -0.8, 120}, {300, 120, 140, 0.6, 90}};
    for (const Ribbon &r : ribbons) {
        for (int k = 0; k < r.lines; ++k) {
            const qreal f = qreal(k) / r.lines;              // 0..1 across the ribbon
            // The lines start close together, fan out and cross over in
            // the middle (the twist), then gather again: a sheet of silk.
            QPainterPath line(QPointF(-150, r.y0 + f * 30));
            line.cubicTo(450, r.y0 - r.lift + f * 320 * r.twist,
                         1100, r.y1 + r.lift - f * 300 * r.twist,
                         1750, r.y1 + f * 60);
            const qreal a = pal.bandAlpha * 0.5 * (0.4 + 0.6 * std::sin(f * M_PI));
            QLinearGradient g(0, 0, CW, 0);
            g.setColorAt(0, alpha(pal.band, 0));
            g.setColorAt(0.25 + 0.1 * f, alpha(pal.band, a));
            g.setColorAt(0.8 - 0.1 * f, alpha(pal.band, a * 0.8));
            g.setColorAt(1, alpha(pal.band, 0));
            p.setPen(QPen(QBrush(g), 1.0));
            p.drawPath(line);
        }
    }
    vignette(p, pal.vignette);
}

// ---------------------------------------------------------------- Dunes
// Layered hills of sand under an open sky.

struct DunesPalette {
    QList<Stop> sky;
    QColor sun;
    qreal sunStrength;
    QList<QColor> layers; // far to near
    QColor rim;
    bool stars;
};

static void drawDunes(QPainter &p, const DunesPalette &pal)
{
    verticalBackground(p, pal.sky);
    QRandomGenerator rng(41);
    if (pal.stars) {
        p.setPen(Qt::NoPen);
        for (int i = 0; i < 420; ++i) {
            const QPointF s(rng.bounded(CW), rng.bounded(CH * 0.6));
            const qreal r = 0.4 + std::pow(rng.bounded(1.0), 4) * 1.4;
            p.setBrush(QColor::fromRgbF(1, 1, 1, 0.25 + 0.6 * rng.bounded(1.0) * (1 - s.y() / (CH * 0.6))));
            p.drawEllipse(s, r, r);
        }
    }
    glow(p, {1120, 420}, 640, pal.sun, pal.sunStrength);
    glow(p, {1120, 420}, 70, pal.sun.lighter(130), std::min(1.0, pal.sunStrength * 1.6));

    const int n = pal.layers.size();
    for (int i = 0; i < n; ++i) {
        const qreal base = 470 + i * (420.0 / n);
        const qreal amp = 40 + i * 14;
        const qreal f1 = 0.0026 + rng.bounded(0.0012), f2 = 0.006 + rng.bounded(0.003);
        const qreal ph1 = rng.bounded(6.28), ph2 = rng.bounded(6.28);
        auto y = [&](qreal x) { return base - amp * std::sin(x * f1 + ph1) - amp * 0.35 * std::sin(x * f2 + ph2); };

        QPainterPath ridge(QPointF(-10, y(-10)));
        for (qreal x = 0; x <= CW + 10; x += 8)
            ridge.lineTo(x, y(x));
        QPainterPath hill = ridge;
        hill.lineTo(CW + 10, CH + 10);
        hill.lineTo(-10, CH + 10);
        hill.closeSubpath();

        QLinearGradient g(0, base - amp, 0, CH);
        g.setColorAt(0, pal.layers[i].lighter(112));
        g.setColorAt(1, pal.layers[i].darker(125));
        p.setPen(Qt::NoPen);
        p.setBrush(g);
        p.drawPath(hill);

        // Light catching the ridge line, brighter toward the sun.
        QLinearGradient rimG(0, 0, CW, 0);
        rimG.setColorAt(0, alpha(pal.rim, 0.05));
        rimG.setColorAt(0.7, alpha(pal.rim, 0.55 - i * 0.06));
        rimG.setColorAt(1, alpha(pal.rim, 0.15));
        p.setPen(QPen(QBrush(rimG), 1.6));
        p.setBrush(Qt::NoBrush);
        p.drawPath(ridge);
    }
}

// ---------------------------------------------------------------- output

// Fine noise hides gradient banding.
static void grain(QImage &img, quint32 seed, int strength)
{
    QRandomGenerator rng(seed);
    for (int y = 0; y < img.height(); ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(img.scanLine(y));
        for (int x = 0; x < img.width(); ++x) {
            const int n = int(rng.bounded(2 * strength + 1)) - strength;
            const QRgb c = line[x];
            line[x] = qRgb(qBound(0, qRed(c) + n, 255), qBound(0, qGreen(c) + n, 255), qBound(0, qBlue(c) + n, 255));
        }
    }
}

static QImage render(const std::function<void(QPainter &)> &draw, int w, int h)
{
    QImage img(w, h, QImage::Format_RGB32);
    img.fill(Qt::black);
    QPainter p(&img);
    p.setRenderHint(QPainter::Antialiasing);
    const qreal s = std::max(w / CW, h / CH);
    p.translate((w - CW * s) / 2, (h - CH * s) / 2);
    p.scale(s, s);
    draw(p);
    p.end();
    return img;
}

static bool writePackage(const QString &out, const QString &name, const std::function<void(QPainter &)> &light,
                         const std::function<void(QPainter &)> &dark)
{
    const QList<QSize> sizes{{3840, 2160}, {2560, 1440}, {1920, 1080}};
    const QString dir = out + QLatin1Char('/') + name;
    for (const auto &[sub, draw] : {std::pair{QStringLiteral("images"), light}, std::pair{QStringLiteral("images_dark"), dark}}) {
        QDir().mkpath(dir + QStringLiteral("/contents/") + sub);
        // Draw once at full size; smaller sizes are scaled down from it.
        QImage full = render(draw, sizes.first().width(), sizes.first().height());
        for (const QSize &size : sizes) {
            QImage img = size == sizes.first() ? full : full.scaled(size, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
            grain(img, qHash(name + sub) ^ size.width(), 2);
            const QString file = QStringLiteral("%1/contents/%2/%3x%4.jpg").arg(dir, sub).arg(size.width()).arg(size.height());
            if (!img.save(file, "JPG", 93)) {
                std::fprintf(stderr, "cannot write %s\n", qPrintable(file));
                return false;
            }
        }
    }
    QFile meta(dir + QStringLiteral("/metadata.json"));
    if (!meta.open(QIODevice::WriteOnly))
        return false;
    meta.write(QJsonDocument(QJsonObject{{QStringLiteral("KPlugin"),
                                          QJsonObject{{QStringLiteral("Id"), name},
                                                      {QStringLiteral("Name"), name},
                                                      {QStringLiteral("License"), QStringLiteral("MIT")},
                                                      {QStringLiteral("Authors"), QJsonArray{QJsonObject{{QStringLiteral("Name"), QStringLiteral("FeatherShell")}}}}}}})
                   .toJson());
    return true;
}

int main(int argc, char **argv)
{
    if (argc != 2) {
        std::fprintf(stderr, "usage: %s <output folder>\n", argv[0]);
        return 2;
    }
    const QString out = QString::fromLocal8Bit(argv[1]);

    const FeatherPalette featherLight{
        {{0, QColor("#dce8f8")}, {0.6, QColor("#eef0f7")}, {1, QColor("#f7eee8")}},
        QColor("#9cc8ff"), QColor("#ffc9da"),
        {{0, QColor("#2c63d8")}, {0.5, QColor("#3fa9f5")}, {1, QColor("#9b7bff")}},
        0.30, QColor("#ffffff"), 0.06};
    const FeatherPalette featherDark{
        {{0, QColor("#0a1022")}, {0.6, QColor("#0e0f22")}, {1, QColor("#170f26")}},
        QColor("#1f45a8"), QColor("#5a2370"),
        {{0, QColor("#3b7cf6")}, {0.5, QColor("#4cc3f7")}, {1, QColor("#c38bff")}},
        0.34, QColor("#e8f1ff"), 0.35};

    const DriftPalette driftLight{
        {{0, QColor("#fbe9e2")}, {1, QColor("#e4eefb")}},
        {QColor("#ffb7a1"), QColor("#8fd3e8"), QColor("#c9b6ff"), QColor("#ffd59a"), QColor("#9fe0c4"), QColor("#f7a8c8"), QColor("#b8d4ff")},
        QColor("#ffffff"), 0.55, 0.04};
    const DriftPalette driftDark{
        {{0, QColor("#06121a")}, {1, QColor("#0d0a1f")}},
        {QColor("#0f5e6e"), QColor("#2b2d8f"), QColor("#127a5a"), QColor("#4a1f6e"), QColor("#0c4f8a"), QColor("#6a2350"), QColor("#18806f")},
        QColor("#7ff5d2"), 0.22, 0.3};

    const DunesPalette dunesLight{
        {{0, QColor("#8fb8e8")}, {0.45, QColor("#f3c9b0")}, {0.62, QColor("#ffd9b5")}},
        QColor("#fff1d6"), 0.8,
        {QColor("#e9b39a"), QColor("#de9a83"), QColor("#cf8070"), QColor("#b8655f"), QColor("#9a4d52")},
        QColor("#fff4e0"), false};
    const DunesPalette dunesDark{
        {{0, QColor("#060b1d")}, {0.45, QColor("#16173a")}, {0.62, QColor("#2b2150")}},
        QColor("#8a8cff"), 0.35,
        {QColor("#2a2550"), QColor("#231f45"), QColor("#1c1938"), QColor("#15132b"), QColor("#0e0d1e")},
        QColor("#b9b6ff"), true};

    bool ok = true;
    ok &= writePackage(out, QStringLiteral("Feather"), [&](QPainter &p) { drawFeather(p, featherLight); }, [&](QPainter &p) { drawFeather(p, featherDark); });
    ok &= writePackage(out, QStringLiteral("Drift"), [&](QPainter &p) { drawDrift(p, driftLight); }, [&](QPainter &p) { drawDrift(p, driftDark); });
    ok &= writePackage(out, QStringLiteral("Dunes"), [&](QPainter &p) { drawDunes(p, dunesLight); }, [&](QPainter &p) { drawDunes(p, dunesDark); });
    return ok ? 0 : 1;
}
