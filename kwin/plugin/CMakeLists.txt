cmake_minimum_required(VERSION 3.20)
project(feathershell-plugin LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core DBus Qml Quick)
qt_standard_project_setup(REQUIRES 6.5)

# QML module `org.feathershell`, imported by the shell (add build/qml to QML_IMPORT_PATH).
qt_add_qml_module(feathershellplugin
    URI org.feathershell
    VERSION 1.0
    PLUGIN_TARGET feathershellplugin
    OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml/org/feathershell"
    SOURCES appmenu.h appmenu.cpp
)
target_link_libraries(feathershellplugin PRIVATE Qt6::Core Qt6::DBus Qt6::Qml Qt6::Quick)
