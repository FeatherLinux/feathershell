// Feather: a macOS-style KWin window decoration.
// Traffic-light buttons on the left, centered title, rounded outer corners and
// a square edge where the title bar meets the window content.

#include <KDecoration3/DecoratedWindow>
#include <KDecoration3/Decoration>
#include <KDecoration3/DecorationButton>
#include <KDecoration3/DecorationSettings>
#include <KDecoration3/DecorationShadow>
#include <KPluginFactory>

#include <QPainter>
#include <QPainterPath>
#include <QImage>
#include <cmath>
#include <memory>
#include <vector>

namespace Feather
{

constexpr qreal TitleHeight = 32;
constexpr qreal Radius = 10;
constexpr qreal ButtonSize = 13;
constexpr qreal ButtonSpacing = 8;
constexpr qreal SidePadding = 13;
constexpr int ShadowSize = 36;

class Decoration;

class Button : public KDecoration3::DecorationButton
{
    Q_OBJECT
public:
    Button(KDecoration3::DecorationButtonType type, Decoration *deco);
    void paint(QPainter *painter, const QRectF &repaintArea) override;
};

class Decoration : public KDecoration3::Decoration
{
    Q_OBJECT
public:
    Decoration(QObject *parent, const QVariantList &args)
        : KDecoration3::Decoration(parent, args)
    {
    }

    bool init() override
    {
        auto *w = window();

        m_buttons.push_back(std::make_unique<Button>(KDecoration3::DecorationButtonType::Close, this));
        m_buttons.push_back(std::make_unique<Button>(KDecoration3::DecorationButtonType::Minimize, this));
        m_buttons.push_back(std::make_unique<Button>(KDecoration3::DecorationButtonType::Maximize, this));
        for (auto &b : m_buttons) {
            connect(b.get(), &KDecoration3::DecorationButton::hoveredChanged, this, [this] {
                update(titleBar());
            });
        }

        auto relayout = [this] { updateLayout(); };
        connect(w, &KDecoration3::DecoratedWindow::widthChanged, this, relayout);
        connect(w, &KDecoration3::DecoratedWindow::maximizedChanged, this, relayout);
        connect(w, &KDecoration3::DecoratedWindow::activeChanged, this, [this] { update(); });
        connect(w, &KDecoration3::DecoratedWindow::captionChanged, this, [this] { update(titleBar()); });
        connect(w, &KDecoration3::DecoratedWindow::paletteChanged, this, [this] { update(); });

        updateLayout();
        updateShadow();
        return true;
    }

    bool anyButtonHovered() const
    {
        for (auto &b : m_buttons)
            if (b->isHovered())
                return true;
        return false;
    }

    bool dark() const
    {
        return window()->palette().color(QPalette::Window).lightness() < 128;
    }

    QColor barColor() const
    {
        const bool active = window()->isActive();
        if (dark())
            return active ? QColor(0x3a, 0x3a, 0x3c) : QColor(0x2c, 0x2c, 0x2e);
        return active ? QColor(0xec, 0xec, 0xec) : QColor(0xf6, 0xf6, 0xf6);
    }

    void paint(QPainter *p, const QRectF &repaintArea) override
    {
        p->save();
        p->setRenderHint(QPainter::Antialiasing);

        const QRectF bar = titleBar();
        const bool max = window()->isMaximized();
        const qreal r = max ? 0 : Radius;

        // Title bar: rounded top corners, square bottom edge.
        QPainterPath path;
        path.moveTo(bar.left(), bar.bottom());
        path.lineTo(bar.left(), bar.top() + r);
        path.quadTo(bar.left(), bar.top(), bar.left() + r, bar.top());
        path.lineTo(bar.right() - r, bar.top());
        path.quadTo(bar.right(), bar.top(), bar.right(), bar.top() + r);
        path.lineTo(bar.right(), bar.bottom());
        path.closeSubpath();
        p->fillPath(path, barColor());

        // Hairline separating bar and content
        p->setPen(QPen(dark() ? QColor(0, 0, 0, 120) : QColor(0, 0, 0, 30), 1));
        p->drawLine(QPointF(bar.left(), bar.bottom() - 0.5), QPointF(bar.right(), bar.bottom() - 0.5));

        // Title, centered on the whole bar like macOS
        QFont f = settings()->font();
        f.setWeight(QFont::DemiBold);
        f.setPointSizeF(f.pointSizeF() * 0.95);
        p->setFont(f);
        QColor text = dark() ? QColor(0xe5, 0xe5, 0xe7) : QColor(0x4d, 0x4d, 0x4d);
        if (!window()->isActive())
            text.setAlphaF(0.5);
        p->setPen(text);
        const qreal buttonsRight = SidePadding + 3 * ButtonSize + 2 * ButtonSpacing + 12;
        const QRectF textRect(bar.left() + buttonsRight, bar.top(), bar.width() - 2 * buttonsRight, bar.height());
        const QString caption = p->fontMetrics().elidedText(window()->caption(), Qt::ElideRight, int(textRect.width()));
        p->drawText(textRect, Qt::AlignCenter, caption);

        for (auto &b : m_buttons)
            b->paint(p, repaintArea);

        p->restore();
    }

private:
    void updateLayout()
    {
        const qreal w = window()->width();
        const bool max = window()->isMaximized();

        setBorders(QMarginsF(0, TitleHeight, 0, 0));
        setResizeOnlyBorders(max ? QMarginsF() : QMarginsF(5, 5, 5, 5));
        setTitleBar(QRectF(0, 0, w, TitleHeight));
        setBorderRadius(max ? KDecoration3::BorderRadius() : KDecoration3::BorderRadius(Radius));

        qreal x = SidePadding;
        const qreal y = (TitleHeight - ButtonSize) / 2.0;
        for (auto &b : m_buttons) {
            b->setGeometry(QRectF(x, y, ButtonSize, ButtonSize));
            x += ButtonSize + ButtonSpacing;
        }
        update();
    }

    // Soft drop shadow, built once from a blurred rounded rect.
    void updateShadow()
    {
        const int pad = ShadowSize;
        const int inner = int(Radius) * 2 + 2;
        const QSize size(2 * pad + inner, 2 * pad + inner);
        QImage img(size, QImage::Format_ARGB32_Premultiplied);
        img.fill(Qt::transparent);
        {
            QPainter p(&img);
            p.setRenderHint(QPainter::Antialiasing);
            // Approximate a gaussian with stacked, increasingly faint rounded rects.
            const int steps = pad;
            for (int i = steps; i > 0; --i) {
                const qreal t = qreal(i) / steps;
                const qreal alpha = 0.55 * std::pow(1.0 - t, 2.2) / steps * 6.0;
                p.setPen(Qt::NoPen);
                p.setBrush(QColor(0, 0, 0, std::clamp(int(alpha * 255), 0, 255)));
                const QRectF rr = QRectF(pad, pad + 8, inner, inner).adjusted(-i, -i, i, i);
                p.drawRoundedRect(rr, Radius + i, Radius + i);
            }
            // Leave the area under the window empty.
            p.setCompositionMode(QPainter::CompositionMode_Clear);
            p.setBrush(Qt::black);
            p.drawRoundedRect(QRectF(pad, pad, inner, inner), Radius, Radius);
        }
        auto shadow = std::make_shared<KDecoration3::DecorationShadow>();
        shadow->setPadding(QMarginsF(pad, pad, pad, pad));
        shadow->setInnerShadowRect(QRectF(pad + Radius, pad + Radius, 2, 2));
        shadow->setShadow(img);
        setShadow(shadow);
    }

    std::vector<std::unique_ptr<Button>> m_buttons;
};

Button::Button(KDecoration3::DecorationButtonType type, Decoration *deco)
    : KDecoration3::DecorationButton(type, deco)
{
}

void Button::paint(QPainter *p, const QRectF &)
{
    if (!isVisible())
        return;
    auto *deco = static_cast<Decoration *>(decoration());
    const bool active = deco->window()->isActive();
    const bool showGlyph = deco->anyButtonHovered();

    QColor fill;
    switch (type()) {
    case KDecoration3::DecorationButtonType::Close:
        fill = QColor(0xff, 0x5f, 0x57);
        break;
    case KDecoration3::DecorationButtonType::Minimize:
        fill = QColor(0xfe, 0xbc, 0x2e);
        break;
    default:
        fill = QColor(0x28, 0xc8, 0x40);
        break;
    }
    if (!isEnabled() || (!active && !showGlyph))
        fill = deco->dark() ? QColor(0x5a, 0x5a, 0x5c) : QColor(0xd0, 0xd0, 0xd0);
    if (isPressed())
        fill = fill.darker(125);

    const QRectF g = geometry();
    p->save();
    p->setRenderHint(QPainter::Antialiasing);
    p->setPen(QPen(fill.darker(115), 0.5));
    p->setBrush(fill);
    p->drawEllipse(g.adjusted(0.25, 0.25, -0.25, -0.25));

    if (showGlyph && isEnabled()) {
        p->setPen(QPen(QColor(0, 0, 0, 150), 1.2, Qt::SolidLine, Qt::RoundCap));
        const QPointF c = g.center();
        const qreal s = g.width() * 0.22;
        switch (type()) {
        case KDecoration3::DecorationButtonType::Close:
            p->drawLine(c + QPointF(-s, -s), c + QPointF(s, s));
            p->drawLine(c + QPointF(-s, s), c + QPointF(s, -s));
            break;
        case KDecoration3::DecorationButtonType::Minimize:
            p->drawLine(c + QPointF(-s * 1.2, 0), c + QPointF(s * 1.2, 0));
            break;
        default: {
            // macOS zoom: two small triangles
            p->setPen(Qt::NoPen);
            p->setBrush(QColor(0, 0, 0, 150));
            const qreal k = s * 1.15;
            QPolygonF a({c + QPointF(-k, k * 0.35), c + QPointF(-k, -k), c + QPointF(k * 0.35, -k)});
            QPolygonF b({c + QPointF(k, -k * 0.35), c + QPointF(k, k), c + QPointF(-k * 0.35, k)});
            p->drawPolygon(a);
            p->drawPolygon(b);
            break;
        }
        }
    }
    p->restore();
}

} // namespace Feather

K_PLUGIN_FACTORY_WITH_JSON(FeatherDecorationFactory, "feather.json", registerPlugin<Feather::Decoration>();)

#include "feather.moc"
