# QML module `org.feathershell`: services the shell and the apps share.
find_package(KF6GlobalAccel REQUIRED)
find_package(KF6NetworkManagerQt REQUIRED)
find_package(KF6PulseAudioQt REQUIRED)

qt_add_qml_module(feathershellplugin
    URI org.feathershell
    VERSION 1.0
    PLUGIN_TARGET feathershellplugin
    OUTPUT_DIRECTORY "${FEATHERSHELL_QML_DIR}/org/feathershell"
    SOURCES
        appmenu.h appmenu.cpp
        audio.h audio.cpp
        brightness.h brightness.cpp
        globalshortcut.h globalshortcut.cpp
        network.h network.cpp
        settings.h settings.cpp
        wallpaper.h wallpaper.cpp
)
target_link_libraries(feathershellplugin PRIVATE
    feathershellcommon
    Qt6::Core Qt6::DBus Qt6::Gui Qt6::Qml Qt6::Quick
    KF6::GlobalAccel KF6::NetworkManagerQt KF6::PulseAudioQt)
# KDECMakeSettings drops the "lib" prefix from modules; QML looks for libfeathershellplugin.so.
set_target_properties(feathershellplugin PROPERTIES PREFIX "lib")

install(TARGETS feathershellplugin DESTINATION "${KDE_INSTALL_QMLDIR}/org/feathershell")
install(FILES "${FEATHERSHELL_QML_DIR}/org/feathershell/qmldir"
              "${FEATHERSHELL_QML_DIR}/org/feathershell/feathershellplugin.qmltypes"
        DESTINATION "${KDE_INSTALL_QMLDIR}/org/feathershell")
