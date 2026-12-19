# FeatherShell's own wallpapers, drawn by a small generator at build time
# (no image files in the repo). Installed to <datadir>/feathershell/wallpapers.
qt_add_executable(feathershell-wallgen generate.cpp)
target_link_libraries(feathershell-wallgen PRIVATE Qt6::Gui)
set_target_properties(feathershell-wallgen PROPERTIES RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")

set(out "${FEATHERSHELL_BUILD_DATA_DIR}/wallpapers")
set(stamp "${CMAKE_CURRENT_BINARY_DIR}/wallpapers.stamp")
add_custom_command(
    OUTPUT "${stamp}"
    COMMAND "${CMAKE_COMMAND}" -E rm -rf "${out}"
    COMMAND feathershell-wallgen "${out}"
    COMMAND "${CMAKE_COMMAND}" -E touch "${stamp}"
    DEPENDS feathershell-wallgen
    COMMENT "Drawing wallpapers"
    VERBATIM)
add_custom_target(wallpapers ALL DEPENDS "${stamp}")

install(DIRECTORY "${out}/" DESTINATION "${FEATHERSHELL_INSTALL_DATA_DIR}/wallpapers")
