# FeatherUI: QML controls with FeatherShell's look, for the apps.
# Must come before qt_add_qml_module.
set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(feathershellui
    URI org.feathershell.ui
    VERSION 1.0
    PLUGIN_TARGET feathershellui
    OUTPUT_DIRECTORY "${FEATHERSHELL_QML_DIR}/org/feathershell/ui"
    QML_FILES
        Theme.qml
        Label.qml
        Button.qml
        Switch.qml
        Slider.qml
        TextField.qml
        SegmentedControl.qml
        Group.qml
        SettingRow.qml
        SidebarItem.qml
        Page.qml
)
set_target_properties(feathershellui PROPERTIES PREFIX "lib")

install(TARGETS feathershellui DESTINATION "${KDE_INSTALL_QMLDIR}/org/feathershell/ui")
install(FILES "${FEATHERSHELL_QML_DIR}/org/feathershell/ui/qmldir" DESTINATION "${KDE_INSTALL_QMLDIR}/org/feathershell/ui")
