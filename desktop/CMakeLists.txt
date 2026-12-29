cmake_minimum_required(VERSION 3.21)
project(minelinux-shell VERSION 0.8.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)
find_package(PkgConfig REQUIRED)
pkg_check_modules(WAYLAND_CLIENT REQUIRED IMPORTED_TARGET wayland-client)
find_program(WAYLAND_SCANNER wayland-scanner REQUIRED)
find_file(WLR_FOREIGN_TOPLEVEL_XML NAMES wlr-foreign-toplevel-management-unstable-v1.xml PATHS /usr/share/wlr-protocols/unstable REQUIRED)
set(WLR_FOREIGN_TOPLEVEL_HEADER "${CMAKE_CURRENT_BINARY_DIR}/wlr-foreign-toplevel-management-unstable-v1-client-protocol.h")
set(WLR_FOREIGN_TOPLEVEL_CODE "${CMAKE_CURRENT_BINARY_DIR}/wlr-foreign-toplevel-management-unstable-v1-protocol.c")
add_custom_command(OUTPUT "${WLR_FOREIGN_TOPLEVEL_HEADER}" "${WLR_FOREIGN_TOPLEVEL_CODE}" COMMAND "${WAYLAND_SCANNER}" client-header "${WLR_FOREIGN_TOPLEVEL_XML}" "${WLR_FOREIGN_TOPLEVEL_HEADER}" COMMAND "${WAYLAND_SCANNER}" private-code "${WLR_FOREIGN_TOPLEVEL_XML}" "${WLR_FOREIGN_TOPLEVEL_CODE}" DEPENDS "${WLR_FOREIGN_TOPLEVEL_XML}" VERBATIM)
qt_policy(SET QTP0001 NEW)

qt_add_executable(minelinux-shell
    src/main.cpp
    src/ShellBridge.cpp
    src/ShellBridge.h
)

qt_add_qml_module(minelinux-shell
    URI MineLinux.Shell
    VERSION 1.0
    QML_FILES
        Main.qml
        MineTheme.qml
        MineSurface.qml
        MineActionButton.qml
        MineWelcome.qml
        MineSettings.qml
        MineMonitor.qml
        MineNotes.qml
)

target_link_libraries(minelinux-shell PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
)

add_executable(minelinux-window-tracker src/window-tracker.cpp "${WLR_FOREIGN_TOPLEVEL_CODE}" "${WLR_FOREIGN_TOPLEVEL_HEADER}")
target_include_directories(minelinux-window-tracker PRIVATE "${CMAKE_CURRENT_BINARY_DIR}")
target_link_libraries(minelinux-window-tracker PRIVATE Qt6::Core PkgConfig::WAYLAND_CLIENT)

add_executable(minelinux-service-bridge-test
    tests/service-bridge-test.cpp
    src/ShellBridge.cpp
    src/ShellBridge.h
)
target_include_directories(minelinux-service-bridge-test PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_link_libraries(minelinux-service-bridge-test PRIVATE Qt6::Core Qt6::Gui)

install(TARGETS minelinux-shell minelinux-window-tracker RUNTIME DESTINATION bin)
install(FILES assets/README.md DESTINATION share/minelinux/assets)
