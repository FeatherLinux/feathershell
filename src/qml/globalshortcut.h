#pragma once

#include <QObject>
#include <QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

class QAction;

// A system-wide keyboard shortcut, registered with KDE's global shortcuts
// service (part of KWin). Users can rebind it in the Keyboard settings; the
// key given here is the default.
//
//   GlobalShortcut { name: "launcher"; text: "Show Launcher"; defaultKey: "Meta+Space"; onActivated: ... }
class GlobalShortcut : public QObject, public QQmlParserStatus
{
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(QString name MEMBER m_name)
    Q_PROPERTY(QString text MEMBER m_text)
    Q_PROPERTY(QString defaultKey MEMBER m_defaultKey)
    Q_PROPERTY(QString key READ key NOTIFY keyChanged)

public:
    explicit GlobalShortcut(QObject *parent = nullptr);
    ~GlobalShortcut() override;

    QString key() const;

    void classBegin() override {}
    void componentComplete() override;

Q_SIGNALS:
    void activated();
    void keyChanged();

private:
    QString m_name;
    QString m_text;
    QString m_defaultKey;
    QAction *m_action = nullptr;
};
