#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

// Facts for the About page.
class SystemInfo : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString osName READ osName CONSTANT)
    Q_PROPERTY(QString osVersion READ osVersion CONSTANT)
    Q_PROPERTY(QString hostName READ hostName CONSTANT)
    Q_PROPERTY(QString processor READ processor CONSTANT)
    Q_PROPERTY(QString memory READ memory CONSTANT)
    Q_PROPERTY(QString kernel READ kernel CONSTANT)
    Q_PROPERTY(QString qtVersion READ qtVersion CONSTANT)
    Q_PROPERTY(QString shellVersion READ shellVersion CONSTANT)

public:
    using QObject::QObject;
    QString osName() const;
    QString osVersion() const;
    QString hostName() const;
    QString processor() const;
    QString memory() const;
    QString kernel() const;
    QString qtVersion() const;
    QString shellVersion() const;
};
