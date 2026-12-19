# Qt platform theme `feathershell` (QT_QPA_PLATFORMTHEME=feathershell).
# Uses Qt's private generic-Unix theme, like every platform theme does, so it
# must be rebuilt for each Qt minor release.
find_package(Qt6 REQUIRED COMPONENTS GuiPrivate)

add_library(feathershell-platformtheme MODULE plugin.cpp feathertheme.h feathertheme.cpp)
target_link_libraries(feathershell-platformtheme PRIVATE feathershellcommon Qt6::Gui Qt6::GuiPrivate)
set_target_properties(feathershell-platformtheme PROPERTIES
    PREFIX ""
    LIBRARY_OUTPUT_DIRECTORY "${FEATHERSHELL_PLUGIN_DIR}/platformthemes")

install(TARGETS feathershell-platformtheme DESTINATION "${KDE_INSTALL_QTPLUGINDIR}/platformthemes")
