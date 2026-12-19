cmake_minimum_required(VERSION 3.20)
project(feather-decoration LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui)
find_package(KF6CoreAddons REQUIRED)
find_package(KDecoration3 REQUIRED)

add_library(org.feathershell.decoration MODULE feather.cpp)
target_link_libraries(org.feathershell.decoration PRIVATE Qt6::Gui KF6::CoreAddons KDecoration3::KDecoration)

# KWin looks for decorations in <qt plugin path>/org.kde.kdecoration3
set_target_properties(org.feathershell.decoration PROPERTIES
    PREFIX ""
    LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/plugins/org.kde.kdecoration3")

install(TARGETS org.feathershell.decoration DESTINATION "${KDE_INSTALL_QTPLUGINDIR}/org.kde.kdecoration3")
