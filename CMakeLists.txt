cmake_minimum_required(VERSION 3.16)
project(Client VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Quick, WebSockets, and Quick3D are essential theres
find_package(Qt6 REQUIRED COMPONENTS Quick Quick3D QuickEffects Network WebSockets Charts)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(Client main.cpp)

qt_add_qml_module(Client
    URI sampleUI
    VERSION 1.0

    # -> 1. C++ Source Files (Must be its own block) <-
    SOURCES
        LineGeometry.h
        LineGeometry.cpp

    # 2. Main UI Logic Files
    QML_FILES
        Main.qml
        LeftPanel.qml
        RightPanel.qml
        VectorButton.qml
        GridEnvironment.qml
        RobotArm.qml
        Dpad.qml
        IconPaths.qml
        VirtualKeypad.qml
        PanelCard.qml

    # 3. Static Assets (Bundled)
    RESOURCES
        texs.png
        README.md
        .gitignore
        arrow.png
        logo.png
        QML_FILES LoginPopup.qml
        QML_FILES AdminPage.qml
        SOURCES ClientBackend.h ClientBackend.cpp
        SOURCES WaypointGeometry.h WaypointGeometry.cpp
)

# Using "assets" as the second argument adds :/assets/ to the path
qt_add_resources(Client "assets"
    FILES
        meshes/link0.mesh
        meshes/link1.mesh
        meshes/link2.mesh
        meshes/link3.mesh
        meshes/link4.mesh
        meshes/link5.mesh
        meshes/m0.mesh
        meshes/m1.mesh
        meshes/m2.mesh
        meshes/table.mesh
        meshes/table1.mesh
)

target_link_libraries(Client PRIVATE Qt6::Quick Qt6::Quick3D Qt6::QuickEffects Qt6::Network Qt6::WebSockets Qt6::Charts)