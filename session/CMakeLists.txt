# Login session: startfeathershell (KWin) -> feathershell-session (shell, helpers)
set(FEATHERSHELL_DATA_DIR "${KDE_INSTALL_FULL_DATADIR}/feathershell")
foreach(script startfeathershell feathershell-session)
    configure_file(${script}.in "${PROJECT_BINARY_DIR}/bin/${script}" @ONLY
                   FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)
    install(PROGRAMS "${PROJECT_BINARY_DIR}/bin/${script}" DESTINATION "${KDE_INSTALL_BINDIR}")
endforeach()
install(FILES feathershell.desktop DESTINATION "${KDE_INSTALL_DATADIR}/wayland-sessions")
install(FILES kwinrc kdeglobals DESTINATION "${KDE_INSTALL_DATADIR}/feathershell")
