#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>

#include "featherpaths.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("feathershell-settings"));
    app.setApplicationDisplayName(QStringLiteral("FeatherShell Settings"));
    app.setOrganizationDomain(QStringLiteral("feathershell.org"));
    app.setDesktopFileName(QStringLiteral("org.feathershell.settings"));
    app.setWindowIcon(QIcon::fromTheme(QStringLiteral("org.feathershell.settings")));

    // `feathershell-settings about` opens straight to that page.
    const QStringList args = app.arguments();
    QQmlApplicationEngine engine;
    for (const QString &dir : FeatherPaths::qmlImportPaths()) // FeatherUI
        engine.addImportPath(dir);
    engine.setInitialProperties({{QStringLiteral("page"), args.size() > 1 ? args.at(1) : QStringLiteral("wifi")}});
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("org.feathershell.settings", "Main");
    return app.exec();
}
