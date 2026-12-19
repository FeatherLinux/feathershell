# Code shared by the shell's QML module, the platform theme, the decoration
# and the apps: the settings file and the color palette.
find_package(KF6Config REQUIRED)

add_library(feathershellcommon STATIC featherconfig.h featherconfig.cpp featherpalette.h featherpalette.cpp)
target_include_directories(feathershellcommon PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(feathershellcommon PUBLIC Qt6::Core Qt6::Gui KF6::ConfigCore)
set_target_properties(feathershellcommon PROPERTIES POSITION_INDEPENDENT_CODE ON)
