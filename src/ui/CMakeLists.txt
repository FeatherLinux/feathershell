# FeatherUI (import org.feathershell.ui): QML controls with FeatherShell's
# look, shared by the apps. Plain QML, so it's data:
#   <datadir>/feathershell/qml/org/feathershell/ui
# Apps find it with FeatherPaths::qmlImportPaths().
file(GLOB feathershellui_files CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/*.qml")
feathershell_link_data("${CMAKE_CURRENT_SOURCE_DIR}" qml/org/feathershell/ui)
install(FILES qmldir ${feathershellui_files} DESTINATION "${FEATHERSHELL_INSTALL_DATA_DIR}/qml/org/feathershell/ui")
