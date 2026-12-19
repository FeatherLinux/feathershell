#pragma once

#include <QObject>
#include <QTimer>
#include <QtQml/qqmlregistration.h>

// Screen backlight. Reads /sys/class/backlight and sets the level through
// logind (org.freedesktop.login1.Session.SetBrightness), which needs no root.
class Brightness : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool available READ available NOTIFY changed)
    Q_PROPERTY(qreal value READ value WRITE setValue NOTIFY changed)

public:
    explicit Brightness(QObject *parent = nullptr);

    bool available() const { return !m_device.isEmpty(); }
    qreal value() const;
    void setValue(qreal v);
    Q_INVOKABLE void set(qreal v) { setValue(v); }

Q_SIGNALS:
    void changed();

private:
    void read();
    QString m_device;
    int m_max = 0;
    int m_current = 0;
    QTimer m_poll;
};
