# FeatherShell Settings (org.feathershell.settings)
qt_add_executable(feathershell-settings main.cpp)
qt_add_qml_module(feathershell-settings
    URI org.feathershell.settings
    VERSION 1.0
    NO_IMPORT_SCAN   # Qt is shared; nothing to link statically
    QML_FILES
        Main.qml
        WifiPage.qml
        BluetoothPage.qml
        SoundPage.qml
        DisplaysPage.qml
        AppearancePage.qml
        WallpaperPage.qml
        DockPage.qml
        NotificationsPage.qml
        KeyboardPage.qml
        AboutPage.qml
    SOURCES systeminfo.h systeminfo.cpp
)
target_link_libraries(feathershell-settings PRIVATE feathershellcommon Qt6::Gui Qt6::Qml Qt6::Quick)
install(TARGETS feathershell-settings DESTINATION "${KDE_INSTALL_BINDIR}")

# Desktop entry: installed, and copied into the build tree for dev sessions.
configure_file(org.feathershell.settings.desktop "${PROJECT_BINARY_DIR}/share/applications/org.feathershell.settings.desktop" COPYONLY)
install(FILES org.feathershell.settings.desktop DESTINATION "${KDE_INSTALL_APPDIR}")

# App icon (our own, drawn for FeatherShell): installed into the hicolor theme,
# and copied into the build tree for dev sessions.
configure_file(icons/org.feathershell.settings.svg "${PROJECT_BINARY_DIR}/share/icons/hicolor/scalable/apps/org.feathershell.settings.svg" COPYONLY)
install(FILES icons/org.feathershell.settings.svg DESTINATION "${KDE_INSTALL_ICONDIR}/hicolor/scalable/apps")
