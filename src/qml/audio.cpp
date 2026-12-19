#include "audio.h"

#include <PulseAudioQt/Context>
#include <PulseAudioQt/Server>
#include <PulseAudioQt/Sink>
#include <PulseAudioQt/Source>
#include <algorithm>

namespace PA = PulseAudioQt;

Audio::Audio(QObject *parent)
    : QObject(parent)
{
    PA::Context::setApplicationId(QStringLiteral("org.feathershell"));
    auto *ctx = PA::Context::instance();
    connect(ctx, &PA::Context::sinkAdded, this, &Audio::devicesChanged);
    connect(ctx, &PA::Context::sinkRemoved, this, &Audio::devicesChanged);
    connect(ctx, &PA::Context::sourceAdded, this, &Audio::devicesChanged);
    connect(ctx, &PA::Context::sourceRemoved, this, &Audio::devicesChanged);
    connect(ctx->server(), &PA::Server::defaultSinkChanged, this, &Audio::defaultsChanged);
    connect(ctx->server(), &PA::Server::defaultSourceChanged, this, &Audio::defaultsChanged);
}

QList<QObject *> Audio::outputs() const
{
    QList<QObject *> out;
    for (auto *s : PA::Context::instance()->sinks())
        out << s;
    return out;
}

QList<QObject *> Audio::inputs() const
{
    QList<QObject *> out;
    // Monitors are the loopback of an output, not microphones.
    for (auto *s : PA::Context::instance()->sources())
        if (!s->name().endsWith(QLatin1String(".monitor")))
            out << s;
    return out;
}

QObject *Audio::output() const { return PA::Context::instance()->server()->defaultSink(); }
QObject *Audio::input() const { return PA::Context::instance()->server()->defaultSource(); }
qint64 Audio::normalVolume() const { return PA::normalVolume(); }

void Audio::setOutput(QObject *device)
{
    if (auto *s = qobject_cast<PA::Sink *>(device))
        PA::Context::instance()->server()->setDefaultSink(s);
}

void Audio::setInput(QObject *device)
{
    if (auto *s = qobject_cast<PA::Source *>(device))
        PA::Context::instance()->server()->setDefaultSource(s);
}

qreal Audio::level(QObject *device) const
{
    auto *v = qobject_cast<PA::VolumeObject *>(device);
    return v ? qreal(v->volume()) / PA::normalVolume() : 0;
}

void Audio::setLevel(QObject *device, qreal level)
{
    if (auto *v = qobject_cast<PA::VolumeObject *>(device))
        v->setVolume(std::clamp<qint64>(qint64(level * PA::normalVolume()), PA::minimumVolume(), PA::normalVolume()));
}
