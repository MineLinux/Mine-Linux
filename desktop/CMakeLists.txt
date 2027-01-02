cmake_minimum_required(VERSION 3.21)
project(minelinux-shell VERSION 0.7.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)
qt_policy(SET QTP0001 NEW)

qt_add_executable(minelinux-shell
    src/main.cpp
    src/ApplicationCatalog.cpp
    src/ApplicationCatalog.h
    src/ApplicationFilterModel.cpp
    src/ApplicationFilterModel.h
    src/ShellBridge.cpp
    src/ShellBridge.h
)

set_source_files_properties(MineTheme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(minelinux-shell
    URI MineLinux.Shell
    VERSION 1.0
    QML_FILES
        Main.qml
        MineTheme.qml
        MineHotbar.qml
        MineInventory.qml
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

add_executable(minelinux-service-bridge-test
    tests/service-bridge-test.cpp
    src/ApplicationCatalog.cpp
    src/ApplicationCatalog.h
    src/ShellBridge.cpp
    src/ShellBridge.h
)
target_include_directories(minelinux-service-bridge-test PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_link_libraries(minelinux-service-bridge-test PRIVATE Qt6::Core)

add_executable(minelinux-application-catalog-test
    tests/application-catalog-test.cpp
    src/ApplicationCatalog.cpp
    src/ApplicationCatalog.h
)
target_include_directories(minelinux-application-catalog-test PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_link_libraries(minelinux-application-catalog-test PRIVATE Qt6::Core)

install(TARGETS minelinux-shell RUNTIME DESTINATION bin)
install(FILES assets/README.md DESTINATION share/minelinux/assets)

add_executable(minelinux-application-filter-model-test
    tests/application-filter-model-test.cpp
    src/ApplicationFilterModel.cpp
    src/ApplicationFilterModel.h
    src/ApplicationCatalog.cpp
    src/ApplicationCatalog.h
)
target_include_directories(minelinux-application-filter-model-test PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_link_libraries(minelinux-application-filter-model-test PRIVATE Qt6::Core Qt6::Gui)
