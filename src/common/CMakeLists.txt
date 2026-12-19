# Code shared by the shell's QML module, the platform theme, the decoration
# and the apps: settings (QSettings), color palette, data paths. Qt only.
add_library(feathershellcommon STATIC
    featherconfig.h featherconfig.cpp
    featherpalette.h featherpalette.cpp
    featherpaths.h featherpaths.cpp)
target_include_directories(feathershellcommon PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(feathershellcommon PUBLIC Qt6::Core Qt6::Gui)
set_target_properties(feathershellcommon PROPERTIES POSITION_INDEPENDENT_CODE ON)
