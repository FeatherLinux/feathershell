find_package(KF6CoreAddons REQUIRED)
find_package(KDecoration3 REQUIRED)

add_library(org.feathershell.decoration MODULE feather.cpp)
target_link_libraries(org.feathershell.decoration PRIVATE feathershellcommon Qt6::Gui KF6::CoreAddons KDecoration3::KDecoration)

# KWin looks for decorations in <qt plugin path>/org.kde.kdecoration3
set_target_properties(org.feathershell.decoration PROPERTIES
    PREFIX ""
    LIBRARY_OUTPUT_DIRECTORY "${FEATHERSHELL_PLUGIN_DIR}/org.kde.kdecoration3")

install(TARGETS org.feathershell.decoration DESTINATION "${KDE_INSTALL_PLUGINDIR}/org.kde.kdecoration3")
