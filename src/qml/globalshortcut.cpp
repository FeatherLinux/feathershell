#include "globalshortcut.h"

#include <KGlobalAccel>
#include <QAction>

GlobalShortcut::GlobalShortcut(QObject *parent)
    : QObject(parent)
{
}

GlobalShortcut::~GlobalShortcut()
{
    delete m_action;
}

void GlobalShortcut::componentComplete()
{
    if (m_name.isEmpty())
        return;
    m_action = new QAction();
    m_action->setObjectName(m_name);
    m_action->setText(m_text.isEmpty() ? m_name : m_text);
    m_action->setProperty("componentName", QStringLiteral("feathershell"));
    m_action->setProperty("componentDisplayName", QStringLiteral("FeatherShell"));
    connect(m_action, &QAction::triggered, this, &GlobalShortcut::activated);

    const QList<QKeySequence> def = m_defaultKey.isEmpty() ? QList<QKeySequence>{} : QList<QKeySequence>{QKeySequence(m_defaultKey)};
    KGlobalAccel::self()->setDefaultShortcut(m_action, def);
    // Autoloading: a key the user picked in settings wins over the default.
    KGlobalAccel::self()->setShortcut(m_action, def, KGlobalAccel::Autoloading);
    connect(KGlobalAccel::self(), &KGlobalAccel::globalShortcutChanged, this, [this](QAction *a, const QKeySequence &) {
        if (a == m_action)
            Q_EMIT keyChanged();
    });
    Q_EMIT keyChanged();
}

QString GlobalShortcut::key() const
{
    if (!m_action)
        return {};
    const auto keys = KGlobalAccel::self()->shortcut(m_action);
    return keys.isEmpty() ? QString() : keys.first().toString(QKeySequence::PortableText);
}
