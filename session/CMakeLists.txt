# Login session: startfeathershell (KWin) -> feathershell-session (shell, helpers)
foreach(script startfeathershell feathershell-session)
    configure_file(${script}.in "${PROJECT_BINARY_DIR}/bin/${script}" @ONLY
                   FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)
    install(PROGRAMS "${PROJECT_BINARY_DIR}/bin/${script}" DESTINATION "${KDE_INSTALL_BINDIR}")
endforeach()
install(FILES feathershell.desktop DESTINATION "${KDE_INSTALL_DATADIR}/wayland-sessions")
# KWin's first-run settings for FeatherShell sessions
feathershell_link_data("${CMAKE_CURRENT_SOURCE_DIR}/kwin" kwin)
install(FILES kwin/kwinrc kwin/kdeglobals DESTINATION "${FEATHERSHELL_INSTALL_DATA_DIR}/kwin")
