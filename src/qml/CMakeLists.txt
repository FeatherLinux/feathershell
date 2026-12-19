# QML module `org.feathershell`: services the shell and the apps share.
qt_add_qml_module(feathershellplugin
    URI org.feathershell
    VERSION 1.0
    PLUGIN_TARGET feathershellplugin
    OUTPUT_DIRECTORY "${FEATHERSHELL_QML_DIR}/org/feathershell"
    SOURCES appmenu.h appmenu.cpp
)
target_link_libraries(feathershellplugin PRIVATE Qt6::Core Qt6::DBus Qt6::Qml Qt6::Quick)

install(TARGETS feathershellplugin DESTINATION "${KDE_INSTALL_QMLDIR}/org/feathershell")
install(FILES "${FEATHERSHELL_QML_DIR}/org/feathershell/qmldir"
              "${FEATHERSHELL_QML_DIR}/org/feathershell/feathershellplugin.qmltypes"
        DESTINATION "${KDE_INSTALL_QMLDIR}/org/feathershell" OPTIONAL)
# KDECMakeSettings drops the "lib" prefix from modules; QML looks for libfeathershellplugin.so.
set_target_properties(feathershellplugin PROPERTIES PREFIX "lib")
