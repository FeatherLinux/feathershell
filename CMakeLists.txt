cmake_minimum_required(VERSION 3.20)
project(feathershell VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(ECM 6.0 REQUIRED NO_MODULE)
list(APPEND CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)
include(KDECMakeSettings)
include(FeatureSummary)

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui DBus Qml Quick)
qt_standard_project_setup(REQUIRES 6.8)
# Every build output lands in the layout Qt expects, so a build tree can be
# used in place (see bin/feathershell): build/qml, build/plugins, build/bin.
set(FEATHERSHELL_QML_DIR "${PROJECT_BINARY_DIR}/qml")
set(FEATHERSHELL_PLUGIN_DIR "${PROJECT_BINARY_DIR}/plugins")
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${PROJECT_BINARY_DIR}/bin")

# Install layout:
#   Qt/KDE plugins   where Qt and KWin look for them (qml/org/feathershell,
#                    plugins/platformthemes, plugins/org.kde.kdecoration3);
#                    plugins FeatherShell loads itself go in plugins/feathershell
#   everything else  <datadir>/feathershell/<component>: shell, qml, kwin
set(FEATHERSHELL_INSTALL_DATA_DIR "${KDE_INSTALL_DATADIR}/feathershell")
set(FEATHERSHELL_INSTALL_PLUGIN_DIR "${KDE_INSTALL_PLUGINDIR}/feathershell")
set(FEATHERSHELL_DATA_DIR "${KDE_INSTALL_FULL_DATADIR}/feathershell")  # baked into scripts
# The build tree mirrors it in build/share/feathershell, with symlinks to the
# sources so QML edits show up without rebuilding.
set(FEATHERSHELL_BUILD_DATA_DIR "${PROJECT_BINARY_DIR}/share/feathershell")
function(feathershell_link_data source component)
    get_filename_component(parent "${FEATHERSHELL_BUILD_DATA_DIR}/${component}" DIRECTORY)
    file(MAKE_DIRECTORY "${parent}")
    file(CREATE_LINK "${source}" "${FEATHERSHELL_BUILD_DATA_DIR}/${component}" SYMBOLIC)
endfunction()

add_subdirectory(src/common)        # settings file + palette, shared by everything below
add_subdirectory(src/decoration)    # org.feathershell.decoration (KWin window decoration)
add_subdirectory(src/qml)           # org.feathershell QML module (shell services, global menu)
add_subdirectory(src/platformtheme) # Qt platform theme: makes Qt apps follow FeatherShell settings
add_subdirectory(src/ui)            # FeatherUI: QML controls for the apps (org.feathershell.ui)
add_subdirectory(wallpapers)        # FeatherShell wallpapers (generated)
add_subdirectory(apps/settings)     # FeatherShell Settings
add_subdirectory(session)           # login session scripts

# The Quickshell shell itself is plain QML.
feathershell_link_data("${PROJECT_SOURCE_DIR}/shell" shell)
install(DIRECTORY shell/ DESTINATION "${FEATHERSHELL_INSTALL_DATA_DIR}/shell")

# Icons for parts of the shell (e.g. Launchpad), in the hicolor theme.
file(GLOB feathershell_icons "${PROJECT_SOURCE_DIR}/icons/*.svg")
foreach(icon IN LISTS feathershell_icons)
    configure_file("${icon}" "${PROJECT_BINARY_DIR}/share/icons/hicolor/scalable/apps/" COPYONLY)
endforeach()
install(FILES ${feathershell_icons} DESTINATION "${KDE_INSTALL_ICONDIR}/hicolor/scalable/apps")

feature_summary(WHAT ALL FATAL_ON_MISSING_REQUIRED_PACKAGES)
