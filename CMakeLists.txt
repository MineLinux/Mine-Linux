cmake_minimum_required(VERSION 3.21)
project(MineDE VERSION 0.2.0 LANGUAGES C CXX)
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)
find_package(PkgConfig REQUIRED)
pkg_check_modules(WAYLAND_CLIENT REQUIRED IMPORTED_TARGET wayland-client)
find_program(WAYLAND_SCANNER wayland-scanner REQUIRED)
find_file(WLR_FOREIGN_TOPLEVEL_XML
    NAMES wlr-foreign-toplevel-management-unstable-v1.xml
    PATHS /usr/share/wlr-protocols/unstable
    REQUIRED
)

set(WLR_PROTOCOL_HEADER ${CMAKE_CURRENT_BINARY_DIR}/wlr-foreign-toplevel-management-unstable-v1-client-protocol.h)
set(WLR_PROTOCOL_CODE ${CMAKE_CURRENT_BINARY_DIR}/wlr-foreign-toplevel-management-unstable-v1-protocol.c)
add_custom_command(
    OUTPUT ${WLR_PROTOCOL_HEADER}
    COMMAND ${WAYLAND_SCANNER} client-header ${WLR_FOREIGN_TOPLEVEL_XML} ${WLR_PROTOCOL_HEADER}
    DEPENDS ${WLR_FOREIGN_TOPLEVEL_XML}
    VERBATIM
)
add_custom_command(
    OUTPUT ${WLR_PROTOCOL_CODE}
    COMMAND ${WAYLAND_SCANNER} private-code ${WLR_FOREIGN_TOPLEVEL_XML} ${WLR_PROTOCOL_CODE}
    DEPENDS ${WLR_FOREIGN_TOPLEVEL_XML}
    VERBATIM
)

qt_standard_project_setup(REQUIRES 6.5)
qt_add_executable(minede-shell
    src/main.cpp
    src/ApplicationCatalog.cpp src/ApplicationCatalog.h
    src/SystemBridge.cpp src/SystemBridge.h
    src/LabwcWindowTracker.cpp src/LabwcWindowTracker.h
    ${WLR_PROTOCOL_CODE} ${WLR_PROTOCOL_HEADER}
)
qt_add_qml_module(minede-shell URI MineDE.Shell VERSION 1.0
    QML_FILES qml/Main.qml qml/WindowFrame.qml qml/SettingsPanel.qml
              qml/MonitorPanel.qml qml/WelcomePanel.qml qml/ExternalAppPanel.qml
)
target_include_directories(minede-shell PRIVATE ${CMAKE_CURRENT_BINARY_DIR})
target_link_libraries(minede-shell PRIVATE
    Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2
    PkgConfig::WAYLAND_CLIENT
)
install(TARGETS minede-shell RUNTIME DESTINATION bin)
install(PROGRAMS packaging/arch/minede-session DESTINATION bin)
install(FILES packaging/arch/minede-wayland.desktop DESTINATION share/wayland-sessions RENAME minede.desktop)
install(FILES packaging/arch/labwc/rc.xml DESTINATION share/xdg/labwc/minede)
install(PROGRAMS packaging/arch/labwc/minede-autostart DESTINATION share/xdg/labwc/minede RENAME autostart)

include(CTest)
if(BUILD_TESTING)
    add_test(NAME source-contracts COMMAND bash ${CMAKE_CURRENT_SOURCE_DIR}/tests/source-contracts.sh)
endif()
