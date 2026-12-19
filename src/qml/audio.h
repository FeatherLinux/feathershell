#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

// Sound devices through PulseAudio/PipeWire (PulseAudioQt). Devices are
// PulseAudioQt objects; bind to their properties directly:
// description, name, volume (raw, see normalVolume), muted.
class Audio : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QList<QObject *> outputs READ outputs NOTIFY devicesChanged)
    Q_PROPERTY(QList<QObject *> inputs READ inputs NOTIFY devicesChanged)
    Q_PROPERTY(QObject *output READ output NOTIFY defaultsChanged)
    Q_PROPERTY(QObject *input READ input NOTIFY defaultsChanged)
    Q_PROPERTY(qint64 normalVolume READ normalVolume CONSTANT)

public:
    explicit Audio(QObject *parent = nullptr);

    QList<QObject *> outputs() const;
    QList<QObject *> inputs() const;
    QObject *output() const;
    QObject *input() const;
    qint64 normalVolume() const;

    Q_INVOKABLE void setOutput(QObject *device);
    Q_INVOKABLE void setInput(QObject *device);
    // 0..1 (1 = 100%) helpers for sliders
    Q_INVOKABLE qreal level(QObject *device) const;
    Q_INVOKABLE void setLevel(QObject *device, qreal v);

Q_SIGNALS:
    void devicesChanged();
    void defaultsChanged();
};
