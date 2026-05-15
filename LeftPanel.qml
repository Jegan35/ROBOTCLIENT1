import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick3D
import QtQuick3D.Helpers
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Effects
import sampleUI 1.0

ColumnLayout {
    id: mainLayout
    spacing: 12

    // --- ADD THIS FUNCTION TO FORCE CLOSE ALL POPUPS ---
    function closeAllPopups() {
        if (typeof mainMenuPopup !== "undefined" && mainMenuPopup.opened)
            mainMenuPopup.close();
        if (typeof filesPopup !== "undefined" && filesPopup.opened)
            filesPopup.close();
        if (typeof toolsPopup !== "undefined" && toolsPopup.opened)
            toolsPopup.close();
        if (typeof statusPopup !== "undefined" && statusPopup.opened)
            statusPopup.close();
        if (typeof selectionPopup !== "undefined" && selectionPopup.opened)
            selectionPopup.close();
        if (typeof disconnectConfirmPopup !== "undefined" && disconnectConfirmPopup.opened)
            disconnectConfirmPopup.close();
        // ---> ADD THIS NEW LINE <---
        if (typeof closeConfirmPopup !== "undefined" && closeConfirmPopup.opened)
            closeConfirmPopup.close();
    }
    // ---------------------------------------------------

    // --- STATE MANAGEMENT ---
    property int viewMode: 0

    // DYNAMIC ROW CALCULATION:
    property int dynamicRowHeight: Math.max(30, (bottomControls.height - 60) / 3)

    // Keep original property names but bind them to the dynamic calculation
    property int row1Height: dynamicRowHeight
    property int row2Height: dynamicRowHeight
    property int row3Height: dynamicRowHeight

    // Property bound from Main.qml
    property string currentCoordinateSystem: "Cartesian"
    // --- ADD THESE TWO LINES TO EXPOSE THE 3D LINES TO C++ ---
    property var blueLineObj: blueLineGeo
    property var redLineObj: redLineGeo
    property string tableMeshSource: ""

    // --- 1. Header Card (5% Height) ---
    PanelCard {
        id: headerCard
        Layout.fillWidth: true
        Layout.preferredHeight: 5
        Layout.fillHeight: true
        visible: mainLayout.viewMode !== 2

        RowLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 10

            // LEFT: Logo Image - Fixed Size to match Center Badge
            Item {
                id: logoContainer
                Layout.fillHeight: true
                Layout.preferredWidth: parent.width * 0.25 // Container width

                Image {
                    id: mainLogo
                    source: "logo.png"

                    // 1. Fixed dimensions (matching the badge's 32px height)
                    // If 32 feels too small, you can bump this to 36 or 40 safely here.
                    height: 32
                    width: 140

                    // 2. Anchor it to the middle-left of the container instead of filling it
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter

                    fillMode: Image.PreserveAspectFit
                    horizontalAlignment: Image.AlignLeft
                    verticalAlignment: Image.AlignVCenter

                    // 3. Hardware acceleration bounded to the new fixed height
                    sourceSize.height: height
                    mipmap: true
                }
            }

            // Item {
            //     Layout.fillWidth: true
            // }

            // RIGHT: Sleek User/Role Badge
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Rectangle {
                    anchors.centerIn: parent
                    height: 32
                    // FIX: Safely binds width to the exact size of the text + 30px padding
                    width: badgeRow.implicitWidth + 30
                    color: "#151520"
                    border.color: "#3B3B50"
                    radius: 5 // Pill shape

                    Row {
                        id: badgeRow
                        anchors.centerIn: parent
                        spacing: 10

                        Text {
                            text: "👤"
                            font.pixelSize: 14
                            color: "#00E676"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: appWindow.currentUserRole ? appWindow.currentUserRole.toUpperCase() : "GUEST"
                            color: "#00E676"
                            font.bold: true
                            font.pixelSize: 13
                            font.letterSpacing: 1
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: "|"
                            color: "#555577"
                            font.bold: true
                            font.pixelSize: 14
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: appWindow.currentUserName ? appWindow.currentUserName : "---"
                            color: "#FFFFFF"
                            font.bold: true
                            font.pixelSize: 14
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }
    // --- 2. 3D Viewport Card (70% Height) ---
    PanelCard {
        Layout.fillWidth: true
        Layout.preferredHeight: 70
        Layout.fillHeight: true

        clip: true
        color: "#ffffff"

        View3D {
            id: view3d
            anchors.fill: parent
            environment: SceneEnvironment {
                clearColor: "#eef4fb"
                backgroundMode: SceneEnvironment.Color
                antialiasingMode: SceneEnvironment.MSAA
                antialiasingQuality: SceneEnvironment.High
            }

            Node {
                id: camOrigin
                position: Qt.vector3d(0, 0, 0)

                PerspectiveCamera {
                    id: mainCamera
                    position: Qt.vector3d(0, 1200, 1800)
                    eulerRotation.x: -20
                    clipNear: 10
                    clipFar: 10000

                    Behavior on z {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutQuad
                        }
                    }

                    onZChanged: {
                        if (z < 200)
                            z = 200;
                        if (z > 7000)
                            z = 7000;
                    }
                }
            }

            OrbitCameraController {
                id: orbitController
                anchors.fill: parent
                origin: camOrigin
                camera: mainCamera
                xSpeed: 0.5
                ySpeed: 0.5
                // --- ADD THIS LINE ---
                enabled: !filesPopup.opened && !toolsPopup.opened
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.MiddleButton
                // --- ADD THIS LINE ---
                enabled: !filesPopup.opened && !toolsPopup.opened
                property point lastPos: Qt.point(0, 0)
                onPressed: mouse => lastPos = Qt.point(mouse.x, mouse.y)
                onPositionChanged: mouse => {
                    if (pressedButtons & Qt.MiddleButton) {
                        var deltaX = mouse.x - lastPos.x;
                        var deltaY = mouse.y - lastPos.y;
                        var factor = mainCamera.z / 1000.0;
                        var moveVec = mainCamera.mapDirectionToScene(Qt.vector3d(-deltaX * factor, deltaY * factor, 0));
                        camOrigin.position = camOrigin.position.plus(moveVec);
                        lastPos = Qt.point(mouse.x, mouse.y);
                    }
                }
            }

            // --- THREE-POINT LIGHTING SETUP ---
            DirectionalLight {
                eulerRotation.x: -45
                eulerRotation.y: -30
                castsShadow: true
                brightness: 1.5
                shadowFactor: 50
            }

            DirectionalLight {
                eulerRotation.x: 45
                eulerRotation.y: 150
                castsShadow: false
                brightness: 1.0
            }

            DirectionalLight {
                eulerRotation.x: -90
                castsShadow: false
                brightness: 0.8
            }

            Node {
                id: sceneRoot

                GridEnvironment {
                    id: gridEnv
                }
                Model {
                                    id: tableModel

                                    // 1. POSITION: (X, Y, Z)
                                    // Set Y (middle number) to a positive value to lift it up.
                                    // Try 350 or 400 so the legs sit on the grid.
                                    position: Qt.vector3d(0, -225,1200)

                                    // 2. ROTATION:
                                    // Stand it up on its legs
                                    eulerRotation: Qt.vector3d(-90, 90, 0)

                                    scale: Qt.vector3d(100, 100, 100)
                                    source: mainLayout.tableMeshSource
                                    visible: mainLayout.tableMeshSource !== ""
                                    materials: [ PrincipledMaterial { baseColor: "#8d6e63"; metalness: 0.1; roughness: 0.5 } ]
                                }
                RobotArm {
                    id: robotArm
                    position: Qt.vector3d(0, 0, 0)
                    controller: robotController
                }

                // --- NEW: Instantiate the C++ backend geometries natively in QML ---
                LineGeometry {
                    id: blueLineGeo
                }

                LineGeometry {
                    id: redLineGeo
                }
                LineGeometry {
                    id: purpleLineGeo // <--- ADD THIS NATIVE OBJECT
                }
                WaypointGeometry {
                    id: waypointGeo
                }
                // ==========================================================
                // 1. INPUT WAYPOINTS (Yellow Dots)
                // ==========================================================
                Model {
                    id: inputWaypointsModel
                    geometry: robotController.waypoints

                    // ---> ADD THIS LINE: Only show for Splines <---
                    visible: robotController.tpRunModeName === "MOVB"

                    materials: DefaultMaterial {
                        lighting: DefaultMaterial.NoLighting
                        diffuseColor: "#FFC107" // Amber/Yellow
                        pointSize: 18.0
                    }
                    eulerRotation.x: -90
                    eulerRotation.y: -90
                }

                // ==========================================================
                // 2. SPLINE GENERATED WAYPOINTS (Purple Line)
                // ==========================================================
                Model {
                    id: splineGeneratedDotsModel
                    geometry: robotController.purpleLine // <--- FIX: Bind to purple line!
                    visible: robotController.tpRunModeName === "MOVB" || robotController.tpRunModeName === "MOVC"

                    materials: DefaultMaterial {
                        lighting: DefaultMaterial.NoLighting
                        diffuseColor: "#E040FB" // Purple
                        lineWidth: 2.0 // Slightly thicker so it looks like a preview
                    }
                    pickable: false
                    eulerRotation.x: -90
                    eulerRotation.y: -90
                }
                // ==========================================================
                // 3. Blue Line (input)
                // ==========================================================
                Model {
                    id: blueLineModel
                    geometry: blueLineGeo         // Bind to the instance above
                    materials: DefaultMaterial {
                        lighting: DefaultMaterial.NoLighting
                        diffuseColor: "blue"
                        lineWidth: 1.0
                    }
                    pickable: false
                    eulerRotation.x: -90
                    eulerRotation.y: -90

                    PointLight {
                        color: "blue"
                        brightness: 5
                        visible: blueLineModel.visible
                    }
                }

                // ==========================================================
                // 4. Red Line (output)
                // ==========================================================
                Model {
                    id: redLineModel
                    geometry: redLineGeo          // Bind to the instance above
                    materials: DefaultMaterial {
                        lighting: DefaultMaterial.NoLighting
                        diffuseColor: "red"
                        lineWidth: 3.0
                    }
                    pickable: false
                    eulerRotation.x: -90
                    eulerRotation.y: -90

                    PointLight {
                        color: "red"
                        brightness: 5
                        visible: redLineModel.visible
                    }
                }
            }
        }

        // --- FIXED RIGHT SIDE HUD (JOINTS) ---
        Rectangle {
            id: rightSideHud
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom // Spans all the way to the bottom
            width: 105
            clip: true

            color: "black" // Grid background line color

            Column {
                anchors.fill: parent
                anchors.margins: 2 // Outer black border
                spacing: 2         // Inner black grid lines

                // 7 cells (1 Header + 6 Joints)
                property real cellHeight: (height - (spacing * 6)) / 7
                property string cellColor: "#29B6F6" // Solid Cyan/Blue from image

                // 1. Header
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    Text {
                        anchors.centerIn: parent
                        text: "JOINTS"
                        color: "black"
                        font.bold: true
                        font.pixelSize: 14
                        font.letterSpacing: 1
                    }
                }

                // 2. J1
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            text: "J1"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: robotController.j1.toFixed(3) + "°"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            font.family: "Monospace"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                // 3. J2
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            text: "J2"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: robotController.j2.toFixed(3) + "°"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            font.family: "Monospace"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                // 4. J3
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            text: "J3"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: robotController.j3.toFixed(3) + "°"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            font.family: "Monospace"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                // 5. J4
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            text: "J4"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: robotController.j4.toFixed(3) + "°"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            font.family: "Monospace"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                // 6. J5
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            text: "J5"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: robotController.j5.toFixed(3) + "°"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            font.family: "Monospace"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }

                // 7. J6
                Rectangle {
                    width: parent.width
                    height: parent.cellHeight
                    color: parent.cellColor
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            text: "J6"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Text {
                            text: robotController.j6.toFixed(3) + "°"
                            color: "black"
                            font.bold: true
                            font.pixelSize: 17
                            font.family: "Monospace"
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }
        }

        // --- FIXED BOTTOM HUD (CARTESIAN) ---
        Rectangle {
            id: bottomHud
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: rightSideHud.left
            height: 90
            clip: true

            color: "black" // Grid background line color

            RowLayout {
                anchors.fill: parent
                anchors.margins: 2 // Outer black border
                spacing: 2         // Inner black grid lines

                property string cellColor: "#29B6F6"

                // 1. Triad Image
                Rectangle {
                    Layout.preferredWidth: 140
                    Layout.fillHeight: true
                    color: parent.cellColor

                    Image {
                        anchors.centerIn: parent
                        // ---> FIX: Use relative path and correct singular name based on CMake
                        source: "arrow.png"
                        width: 80
                        height: 80
                        fillMode: Image.PreserveAspectFit
                    }
                }

                // 2. XYZ Values
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: parent.cellColor

                    GridLayout {
                        anchors.centerIn: parent
                        columns: 3
                        columnSpacing: 10
                        rowSpacing: 2

                        Text {
                            text: "X"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            text: robotController.x.toFixed(3)
                            font.family: "Monospace"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                        }
                        Text {
                            text: "mm"
                            font.bold: true
                            font.pixelSize: 12
                            color: "black"
                            Layout.alignment: Qt.AlignBottom
                        }

                        Text {
                            text: "Y"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            text: robotController.y.toFixed(3)
                            font.family: "Monospace"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                        }
                        Text {
                            text: "mm"
                            font.bold: true
                            font.pixelSize: 12
                            color: "black"
                            Layout.alignment: Qt.AlignBottom
                        }

                        Text {
                            text: "Z"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            text: robotController.z.toFixed(3)
                            font.family: "Monospace"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                        }
                        Text {
                            text: "mm"
                            font.bold: true
                            font.pixelSize: 12
                            color: "black"
                            Layout.alignment: Qt.AlignBottom
                        }
                    }
                }

                // 3. ABC Values
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: parent.cellColor

                    GridLayout {
                        anchors.centerIn: parent
                        columns: 3
                        columnSpacing: 10
                        rowSpacing: 2

                        Text {
                            text: "A"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            text: robotController.a.toFixed(3)
                            font.family: "Monospace"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                        }
                        Text {
                            text: "°"
                            font.bold: true
                            font.pixelSize: 16
                            color: "black"
                            Layout.alignment: Qt.AlignBottom
                        }

                        Text {
                            text: "B"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            text: robotController.b.toFixed(3)
                            font.family: "Monospace"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                        }
                        Text {
                            text: "°"
                            font.bold: true
                            font.pixelSize: 16
                            color: "black"
                            Layout.alignment: Qt.AlignBottom
                        }

                        Text {
                            text: "C"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                            Layout.alignment: Qt.AlignRight
                        }
                        Text {
                            text: robotController.c.toFixed(3)
                            font.family: "Monospace"
                            font.bold: true
                            font.pixelSize: 18
                            color: "black"
                        }
                        Text {
                            text: "°"
                            font.bold: true
                            font.pixelSize: 16
                            color: "black"
                            Layout.alignment: Qt.AlignBottom
                        }
                    }
                }
            }
        }

        // --- CAMERA RE-CENTER BUTTON ---
        Rectangle {
            id: resetCamBtn
            // Position it above the bottom HUD on the left side
            anchors.bottom: bottomHud.top
            anchors.bottomMargin: 15
            anchors.left: parent.left
            anchors.leftMargin: 15

            width: 125
            height: 36
            radius: 18 // Pill shape for a modern, industrial aesthetic

            // Added 'pressed' for much better touch response on your Redmi Pad
            property bool isPressed: camMouseArea.pressed || camMouseArea.containsMouse

            // Dynamic colors
            color: isPressed ? "#32324A" : "#CC1E1E2E"
            border.color: isPressed ? "#40C4FF" : "#3f3f5f"
            border.width: 1

            // Smooth transition
            Behavior on color {
                ColorAnimation {
                    duration: 100
                }
            }
            Behavior on border.color {
                ColorAnimation {
                    duration: 100
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 15
                spacing: 8

                // Professional SVG Icon instead of a text character
                Shape {
                    Layout.alignment: Qt.AlignVCenter
                    width: 16
                    height: 16
                    scale: width / 24 // Maps to standard 24x24 SVG coordinate grid
                    transformOrigin: Item.Center
                    vendorExtensionsEnabled: true
                    asynchronous: true

                    ShapePath {
                        strokeWidth: 0
                        fillColor: resetCamBtn.isPressed ? "#40C4FF" : "#ffffff"
                        // Material Design 'Target/Focus' icon (perfect for Re-center)
                        PathSvg {
                            path: "M12 8c-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4-1.79-4-4-4zm8.94 3c-.46-4.17-3.77-7.48-7.94-7.94V1h-2v2.06C6.83 3.52 3.52 6.83 3.06 11H1v2h2.06c.46 4.17 3.77 7.48 7.94 7.94V23h2v-2.06c4.17-.46 7.48-3.77 7.94-7.94H23v-2h-2.06zM12 19c-3.87 0-7-3.13-7-7s3.13-7 7-7 7 3.13 7 7-3.13 7-7 7z"
                        }
                    }
                }

                Text {
                    text: "RE-CENTER" // Uppercase looks more industrial
                    color: resetCamBtn.isPressed ? "#40C4FF" : "#ffffff"
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 0.5
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            MouseArea {
                id: camMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                preventStealing: true

                onClicked: {
                    camOrigin.eulerRotation = Qt.vector3d(0, 0, 0);
                }
            }
        }

        // --- HAMBURGER MENU ---
        Rectangle {
            id: menuButton
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 10
            color: "#AA1E1E2E"
            radius: 4
            width: 140
            height: 32
            border.color: "#3f3f5f"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 10

                Item {
                    Layout.preferredWidth: 20
                    Layout.preferredHeight: 20

                    // --- Rotate 90 degrees when opened, with a smooth animation ---
                    rotation: mainMenuPopup.opened ? 90 : 0
                    Behavior on rotation {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.InOutQuad
                        }
                    }

                    Shape {
                        anchors.centerIn: parent
                        width: 16
                        height: 12
                        ShapePath {
                            strokeWidth: 2
                            // --- Red when open, Green when closed ---
                            strokeColor: mainMenuPopup.opened ? "#FF5252" : "#00E676"
                            capStyle: ShapePath.RoundCap
                            startX: 0
                            startY: 1
                            PathLine {
                                x: 16
                                y: 1
                            }
                            PathMove {
                                x: 0
                                y: 6
                            }
                            PathLine {
                                x: 16
                                y: 6
                            }
                            PathMove {
                                x: 0
                                y: 11
                            }
                            PathLine {
                                x: 16
                                y: 11
                            }
                        }
                    }
                }

                Rectangle {
                    width: 1
                    Layout.fillHeight: true
                    Layout.margins: 4
                    color: "#3f3f5f"
                }

                Text {
                    text: "● 3D View"
                    font.pixelSize: 13
                    font.bold: true
                    color: "#00E676"
                }
            } // <--- ROWLAYOUT CLOSES HERE

            // --- PLACED OUTSIDE THE ROWLAYOUT ---
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (mainMenuPopup.opened) {
                        mainMenuPopup.close();
                    } else {
                        mainMenuPopup.open();
                    }
                }
            }

            // --- MAIN MENU POPUP ---
            Popup {
                id: mainMenuPopup
                y: parent.height + 5
                x: 0
                width: 240
                padding: 0
                height: Math.min(menuContent.implicitHeight + 2, 400)
                closePolicy: Popup.CloseOnEscape

                // 1. REPLACE THE BACKGROUND WITH THIS KEYBOARD-STYLE BLOCKER
                background: Item {
                    MouseArea {
                        anchors.fill: parent
                        preventStealing: true // Stops the 3D Grid from stealing drags
                        hoverEnabled: true
                        onPressed: mouse => mouse.accepted = true
                        onWheel: wheel => wheel.accepted = true
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: "#27273A"
                        border.color: "#40C4FF"
                        border.width: 1
                        radius: 4
                        clip: true
                    }
                }

                ScrollView {
                    id: menuScrollView
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                    ScrollBar.vertical.policy: ScrollBar.AsNeeded

                    // 2. ADD THIS TO ENABLE ANDROID TOUCH SCROLLING
                    contentHeight: menuContent.implicitHeight

                    ColumnLayout {
                        id: menuContent
                        width: menuScrollView.availableWidth
                        spacing: 0

                        // --- MENU CONTENT ---

                        // 1. Screen Ratio
                        MenuSection {
                            id: secRatio
                            title: "SCREEN RATIO"
                            expanded: true
                            ColumnLayout {
                                visible: secRatio.expanded
                                Layout.fillWidth: true
                                spacing: 0
                                MenuAction {
                                    textLabel: "Standard View"
                                    isActive: mainLayout.viewMode === 0
                                    action: () => mainLayout.viewMode = 0
                                }
                                MenuAction {
                                    textLabel: "Expand Vertical"
                                    isActive: mainLayout.viewMode === 1
                                    action: () => mainLayout.viewMode = 1
                                }
                                MenuAction {
                                    textLabel: "Full Screen"
                                    isActive: mainLayout.viewMode === 2
                                    action: () => mainLayout.viewMode = 2
                                }
                            }
                        }

                        // 2. Visibility Settings
                        MenuSection {
                            id: secVisibility
                            title: "GRID VISIBILITY"
                            expanded: true
                            ColumnLayout {
                                visible: secVisibility.expanded
                                Layout.fillWidth: true
                                spacing: 0
                                MenuAction {
                                    textLabel: "Floor"
                                    isActive: gridEnv.showFloor
                                    action: () => {
                                        gridEnv.showFloor = !gridEnv.showFloor;
                                        console.log("Vis: Floor -> " + gridEnv.showFloor);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Back Wall"
                                    isActive: gridEnv.showBackWall
                                    action: () => {
                                        gridEnv.showBackWall = !gridEnv.showBackWall;
                                        console.log("Vis: Back Wall -> " + gridEnv.showBackWall);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Left Wall"
                                    isActive: gridEnv.showLeftWall
                                    action: () => {
                                        gridEnv.showLeftWall = !gridEnv.showLeftWall;
                                        console.log("Vis: Left Wall -> " + gridEnv.showLeftWall);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Robot"
                                    isActive: robotArm.visible
                                    action: () => {
                                        robotArm.visible = !robotArm.visible;
                                        console.log("Vis: Robot -> " + robotArm.visible);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Grid Lines"
                                    isActive: gridEnv.showGridLines
                                    action: () => {
                                        gridEnv.showGridLines = !gridEnv.showGridLines;
                                        console.log("Vis: Grid Lines -> " + gridEnv.showGridLines);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Axis Labels"
                                    isActive: gridEnv.showLabels
                                    action: () => {
                                        gridEnv.showLabels = !gridEnv.showLabels;
                                        console.log("Vis: Labels -> " + gridEnv.showLabels);
                                    }
                                }
                            }
                        }

                        // 3. Position (Camera Presets)
                        MenuSection {
                            id: secAngle
                            title: "DISPLAY POSITION"
                            ColumnLayout {
                                visible: secAngle.expanded
                                Layout.fillWidth: true
                                spacing: 0
                                MenuAction {
                                    textLabel: "Front"
                                    action: () => {
                                        console.log("View: Front");
                                        camOrigin.eulerRotation = Qt.vector3d(0, 0, 0);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Back"
                                    action: () => {
                                        console.log("View: Back");
                                        camOrigin.eulerRotation = Qt.vector3d(0, 180, 0);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Left"
                                    action: () => {
                                        console.log("View: Left");
                                        camOrigin.eulerRotation = Qt.vector3d(0, 90, 0);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Right"
                                    action: () => {
                                        console.log("View: Right");
                                        camOrigin.eulerRotation = Qt.vector3d(0, -90, 0);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Top"
                                    action: () => {
                                        console.log("View: Top");
                                        camOrigin.eulerRotation = Qt.vector3d(-90, 0, 0);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Bottom"
                                    action: () => {
                                        console.log("View: Bottom");
                                        camOrigin.eulerRotation = Qt.vector3d(90, 0, 0);
                                    }
                                }
                                MenuAction {
                                    textLabel: "Default"
                                    action: () => {
                                        console.log("View: Default");
                                        camOrigin.eulerRotation = Qt.vector3d(0, 0, 0);
                                    }
                                }
                            }
                        }

                        // 4. Grid Position (Moves ONLY the Grid)
                        MenuSection {
                            id: secGridMoveOnly
                            title: "MOVE GRID ONLY"
                            ColumnLayout {
                                visible: secGridMoveOnly.expanded
                                Layout.fillWidth: true
                                spacing: 0
                                MenuAction {
                                    textLabel: "Left (X-)"
                                    action: () => {
                                        console.log("Grid: Left");
                                        gridEnv.x -= 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Right (X+)"
                                    action: () => {
                                        console.log("Grid: Right");
                                        gridEnv.x += 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Up (Y+)"
                                    action: () => {
                                        console.log("Grid: Up");
                                        gridEnv.y += 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Down (Y-)"
                                    action: () => {
                                        console.log("Grid: Down");
                                        gridEnv.y -= 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Forward (Z+)"
                                    action: () => {
                                        console.log("Grid: Forward");
                                        gridEnv.z += 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Backward (Z-)"
                                    action: () => {
                                        console.log("Grid: Backward");
                                        gridEnv.z -= 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Reset Grid"
                                    action: () => {
                                        console.log("Grid: Reset");
                                        gridEnv.position = Qt.vector3d(0, 0, 0);
                                    }
                                }
                            }
                        }

                        // 5. Scene Position (Moves Robot + Grid)
                        MenuSection {
                            id: secSceneMove
                            title: "MOVE SCENE (ALL)"
                            ColumnLayout {
                                visible: secSceneMove.expanded
                                Layout.fillWidth: true
                                spacing: 0
                                MenuAction {
                                    textLabel: "Left (X-)"
                                    action: () => {
                                        console.log("Scene: Left");
                                        sceneRoot.x -= 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Right (X+)"
                                    action: () => {
                                        console.log("Scene: Right");
                                        sceneRoot.x += 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Up (Y+)"
                                    action: () => {
                                        console.log("Scene: Up");
                                        sceneRoot.y += 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Down (Y-)"
                                    action: () => {
                                        console.log("Scene: Down");
                                        sceneRoot.y -= 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Forward (Z+)"
                                    action: () => {
                                        console.log("Scene: Forward");
                                        sceneRoot.z += 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Backward (Z-)"
                                    action: () => {
                                        console.log("Scene: Backward");
                                        sceneRoot.z -= 100;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Reset Scene"
                                    action: () => {
                                        console.log("Scene: Reset");
                                        sceneRoot.position = Qt.vector3d(0, 0, 0);
                                    }
                                }
                            }
                        }

                        // 6. Triad Visibility Settings
                        MenuSection {
                            id: secTriadVisibility
                            title: "TRIAD SETTINGS"
                            expanded: true
                            ColumnLayout {
                                visible: secTriadVisibility.expanded
                                Layout.fillWidth: true
                                spacing: 0

                                // 1. MASTER TOGGLE
                                MenuAction {
                                    textLabel: "Show Triads (Master)"
                                    isActive: robotArm.showTriads
                                    action: () => {
                                        robotArm.showTriads = !robotArm.showTriads;
                                    }
                                }
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 1
                                    color: "#444"
                                    opacity: 0.5
                                }

                                // 2. LOCATION SETTINGS
                                MenuAction {
                                    textLabel: "Show Base Triad"
                                    isActive: robotArm.showBaseTriad
                                    opacity: robotArm.showTriads ? 1.0 : 0.5
                                    action: () => {
                                        if (robotArm.showTriads)
                                            robotArm.showBaseTriad = !robotArm.showBaseTriad;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Show Tip Triad"
                                    isActive: robotArm.showTipTriad
                                    opacity: robotArm.showTriads ? 1.0 : 0.5
                                    action: () => {
                                        if (robotArm.showTriads)
                                            robotArm.showTipTriad = !robotArm.showTipTriad;
                                    }
                                }
                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 1
                                    color: "#444"
                                    opacity: 0.5
                                }

                                // 3. AXIS SETTINGS
                                MenuAction {
                                    textLabel: "Show X Axis (Red)"
                                    isActive: robotArm.showAxisX
                                    opacity: robotArm.showTriads ? 1.0 : 0.5
                                    action: () => {
                                        if (robotArm.showTriads)
                                            robotArm.showAxisX = !robotArm.showAxisX;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Show Y Axis (Green)"
                                    isActive: robotArm.showAxisY
                                    opacity: robotArm.showTriads ? 1.0 : 0.5
                                    action: () => {
                                        if (robotArm.showTriads)
                                            robotArm.showAxisY = !robotArm.showAxisY;
                                    }
                                }
                                MenuAction {
                                    textLabel: "Show Z Axis (Blue)"
                                    isActive: robotArm.showAxisZ
                                    opacity: robotArm.showTriads ? 1.0 : 0.5
                                    action: () => {
                                        if (robotArm.showTriads)
                                            robotArm.showAxisZ = !robotArm.showAxisZ;
                                    }
                                }
                            }
                        }
                        // 7. Device Information
                        MenuSection {
                            id: secDeviceId
                            title: "DEVICE INFORMATION"
                            expanded: true
                            ColumnLayout {
                                visible: secDeviceId.expanded
                                Layout.fillWidth: true
                                spacing: 12

                                // Persistent ID Display (Read Only)
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 40
                                    color: "#27273A"
                                    radius: 4
                                    border.color: "#3B3B50"

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 10

                                        Text {
                                            text: "DEVICE ID:"
                                            color: "#aaaaaa"
                                            font.pixelSize: 10
                                            font.bold: true
                                            Layout.preferredWidth: 70
                                        }
                                        Text {
                                            text: robotController.authId // This is the saved ID
                                            color: "#00E676"
                                            font.pixelSize: 13
                                            font.family: "Monospace"
                                            font.bold: true
                                        }
                                    }
                                }
                            }
                        }

                        // 8. Remote Connection Info
                        MenuSection {
                            id: secRemoteConn
                            title: "REMOTE CONNECTION"
                            expanded: true
                            ColumnLayout {
                                visible: secRemoteConn.expanded
                                Layout.fillWidth: true
                                spacing: 12

                                // IP Input Panel
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 50
                                    color: "#27273A"
                                    radius: 4
                                    border.color: "#3B3B50"

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 10

                                        Text {
                                            text: "SERVER IP:"
                                            color: "#aaaaaa"
                                            font.pixelSize: 10
                                            font.bold: true
                                            Layout.preferredWidth: 70
                                        }
                                        TextField {
                                            id: manualIpEntry
                                            text: robotController.targetIp
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 30
                                            color: "white"
                                            font.family: "Monospace"
                                            font.pixelSize: 14
                                            readOnly: true
                                            background: Rectangle {
                                                color: "#151520"
                                                radius: 3
                                                border.color: manualIpEntry.activeFocus ? "#40C4FF" : "#3B3B50"
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                onClicked: {
                                                    manualIpEntry.forceActiveFocus();
                                                    // --- 2. EXPLICITLY HIDE NATIVE KEYBOARD ---
                                                    Qt.inputMethod.hide();
                                                    appWindow.showKeypad(manualIpEntry);
                                                }
                                            }
                                        }
                                    }
                                }

                                // Action Buttons
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    TactileButton {
                                        text: "CONNECT"
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40

                                        // ---> FIX 5: ONLY enable when NOT connected
                                        enabled: !robotController.isWebClientConnected
                                        opacity: enabled ? 1.0 : 0.4
                                        baseColor: "#2E7D32"

                                        // Optional: if they click this, just re-open the popup
                                        onClicked: loginPopup.open()
                                    }

                                    TactileButton {
                                        text: "DISCONNECT"
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40

                                        // ---> FIX 6: ONLY enable when IS connected
                                        enabled: robotController.isWebClientConnected
                                        opacity: enabled ? 1.0 : 0.4
                                        baseColor: "#D32F2F"
                                        onClicked: disconnectConfirmPopup.open()
                                    }
                                }

                                // --- DISCONNECT CONFIRMATION POPUP ---
                                Popup {
                                    id: disconnectConfirmPopup
                                    anchors.centerIn: Overlay.overlay // Centers on the entire screen
                                    width: 380
                                    height: 220
                                    modal: true
                                    closePolicy: Popup.NoAutoClose

                                    Overlay.modal: Rectangle {
                                        color: "#AA000000"
                                    } // Darkens the whole app

                                    background: Rectangle {
                                        color: "#27273A"
                                        border.color: "#E53935" // Professional Red Border
                                        border.width: 2
                                        radius: 8
                                    }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 20
                                        spacing: 15

                                        Text {
                                            text: "⚠️ TERMINATE CONNECTION"
                                            color: "#FF5252"
                                            font.bold: true
                                            font.pixelSize: 18
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Text {
                                            text: "Are you sure you want to disconnect from " + manualIpEntry.text + "?"
                                            color: "white"
                                            font.pixelSize: 13
                                            horizontalAlignment: Text.AlignHCenter
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignHCenter
                                        }

                                        Item {
                                            Layout.fillHeight: true
                                        } // Spacer

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 15

                                            TactileButton {
                                                text: "✖️ Cancel"
                                                baseColor: "#555"
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 45
                                                // ---> ADDED: Close popup on cancel
                                                onClicked: disconnectConfirmPopup.close()
                                            }

                                            TactileButton {
                                                text: "🔌 Disconnect"
                                                baseColor: "#E53935"
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 45
                                                // ---> ADDED: Call disconnect logic and then close popup
                                                onClicked: {
                                                    robotController.disconnectWebClient();
                                                    disconnectConfirmPopup.close();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // --- CAMERA CONTROLS (Zoom) ---
        Column {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 120 // <--- INCREASED from 95 to 120 to clear the right panel
            anchors.topMargin: 15
            spacing: 5

            Rectangle {
                width: 30
                height: 30
                radius: 4
                color: "#AA1E1E2E"
                border.color: "#3f3f5f"
                border.width: 1
                Text {
                    text: "+"
                    anchors.centerIn: parent
                    color: "#ffffff"
                    font.pixelSize: 20
                    font.bold: true
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: mainCamera.z = Math.max(200, mainCamera.z - 500)
                }
            }
            Rectangle {
                width: 30
                height: 30
                radius: 4
                color: "#AA1E1E2E"
                border.color: "#3f3f5f"
                border.width: 1
                Text {
                    text: "−"
                    anchors.centerIn: parent
                    color: "#ffffff"
                    font.pixelSize: 20
                    font.bold: true
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: mainCamera.z = Math.min(5000, mainCamera.z + 500)
                }
            }
        }
    }

    // --- 3. Bottom Operation Controls (25% Height) ---
    PanelCard {
        id: bottomControls
        Layout.fillWidth: true
        Layout.preferredHeight: 25
        Layout.fillHeight: true

        color: "#1e1e2e"
        visible: mainLayout.viewMode === 0
        IconPaths {
            id: icons
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            SwipeView {
                id: bottomSwipeView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                interactive: !appWindow.globalSwipeLocked

                // --- NEW: Close popups when the user swipes away ---
                onCurrentIndexChanged: {
                    if (typeof filesPopup !== "undefined")
                        filesPopup.close();
                    if (typeof toolsPopup !== "undefined")
                        toolsPopup.close();
                    if (typeof statusPopup !== "undefined")
                        statusPopup.close();
                    if (typeof selectionPopup !== "undefined")
                        selectionPopup.close();
                }

                // ============================================================
                // PAGE 1: Default (Row 1 and Row 3)
                // ============================================================
                Item {
                    GridLayout {
                        anchors.fill: parent
                        // UPDATE THESE FOUR VALUES:
                        anchors.margins: 8      // Reduced from 15
                        columns: 6
                        rowSpacing: 8           // Reduced from 12
                        columnSpacing: 8        // Reduced from 12
                        uniformCellWidths: true

                        // --- TOP ROW (Original Row 1) ---
                        // 1. ON/OFF BUTTON
                        VectorButton {
                            id: onOffBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property bool isOn: robotController.isServoOn
                            label: isOn ? "On" : "Off"
                            pathData: isOn ? icons.toggleOn : icons.toggleOff
                            baseColor: isOn ? "#76ff03" : "#546E7A"
                            onClicked: {
                                console.log("[UI] Toggling Servo");
                                robotController.toggleServo();
                            }
                        }

                        // 2. HOME BUTTON
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            pathData: icons.home
                            baseColor: "#0091EA"
                            label: "Home"
                            onClicked: {
                                console.log("[UI] Home requested");
                                robotController.triggerHome();
                            }
                        }

                        // 3. RUN/PAUSE BUTTON
                        VectorButton {
                            id: runBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property bool isRunning: robotController.isRunning
                            label: isRunning ? "Pause" : "Run"
                            pathData: isRunning ? icons.pause : icons.play
                            baseColor: isRunning ? "#FF9800" : "#00b341"
                            onClicked: {
                                robotController.toggleRunPause();
                            }
                        }

                        // 4. START/STOP BUTTON
                        VectorButton {
                            id: startStopBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property bool isStarted: robotController.isStarted
                            label: isStarted ? "Stop" : "Start"
                            pathData: icons.power
                            baseColor: isStarted ? "#D50000" : "#455A64"
                            onClicked: {
                                robotController.toggleStartStop();
                            }
                        }

                        // 5. EXIT BUTTON
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            pathData: icons.exit
                            baseColor: "#FF3D00"
                            label: "Exit"
                            onClicked: {
                                console.log("[UI] Exit clicked");
                                robotController.triggerExit();
                            }
                        }

                        // 6. SIM/REAL MODE BUTTON
                        VectorButton {
                            id: modeBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property string currentMode: robotController.currentMode
                            label: "M: " + currentMode
                            pathData: currentMode === "Sim" ? icons.simEye : icons.robot
                            baseColor: currentMode === "Sim" ? "#2E7D32" : "#607D8B"
                            onClicked: {
                                selectionPopup.open();
                            }

                            Popup {
                                id: selectionPopup
                                y: -height - 5 // Pops upwards
                                x: (parent.width - width) / 2
                                width: parent.width * 2
                                padding: 10
                                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                background: Rectangle {
                                    color: "#1e1e2e"
                                    border.color: "#3f3f5f"
                                    radius: 0
                                }

                                contentItem: RowLayout {
                                    spacing: 10
                                    VectorButton {
                                        label: "Sim"
                                        pathData: icons.simEye
                                        baseColor: "#2E7D32"
                                        Layout.preferredHeight: 50
                                        Layout.fillWidth: true
                                        onClicked: {
                                            robotController.setSimMode();
                                            selectionPopup.close();
                                        }
                                    }
                                    VectorButton {
                                        label: "Real"
                                        pathData: icons.robot
                                        baseColor: "#607D8B"
                                        Layout.preferredHeight: 50
                                        Layout.fillWidth: true
                                        onClicked: {
                                            robotController.setRealMode();
                                            selectionPopup.close();
                                        }
                                    }
                                }
                            }
                        }

                        // --- BOTTOM ROW (Original Row 3) ---
                        // 1. SYSTEM STATUS BUTTON WITH POPUP
                        VectorButton {
                            id: statusIndicatorBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.columnSpan: 2

                            property alias popup: statusPopup
                            property string fullMsg: robotController.errorMessage
                            property bool isError: !fullMsg.includes("No Error") && !fullMsg.includes("Cleared")

                            label: isError ? "View Error" : "System OK"
                            baseColor: isError ? "#D32F2F" : "#2E7D32"
                            pathData: isError ? "M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z" : "M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"

                            onClicked: statusPopup.open()

                            Popup {
                                id: statusPopup
                                width: 280
                                height: 160
                                x: 0
                                y: -height - 5 // Pops upwards

                                modal: true
                                focus: true
                                closePolicy: Popup.NoAutoClose

                                background: Rectangle {
                                    color: "#1e1e2e"
                                    border.color: statusIndicatorBtn.isError ? "#FF5252" : "#00E676"
                                    border.width: 2
                                    radius: 0
                                }

                                contentItem: ColumnLayout {
                                    spacing: 5
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 10
                                        Text {
                                            text: statusIndicatorBtn.isError ? "SYSTEM ALERT" : "SYSTEM STATUS"
                                            color: statusIndicatorBtn.isError ? "#FF5252" : "#00E676"
                                            font.bold: true
                                            font.pixelSize: 13
                                            Layout.fillWidth: true
                                            horizontalAlignment: Text.AlignLeft
                                        }
                                        Rectangle {
                                            id: closeButtonBg
                                            width: 30
                                            height: 30
                                            color: "#CC0000"
                                            radius: 4
                                            Behavior on color {
                                                ColorAnimation {
                                                    duration: 100
                                                }
                                            }
                                            Text {
                                                anchors.centerIn: parent
                                                text: "✕"
                                                color: (closeMa.containsMouse || closeMa.pressed) ? "#FFFFFF" : "#B0BEC5"
                                                font.pixelSize: 14
                                                font.bold: true
                                            }
                                            MouseArea {
                                                id: closeMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: statusPopup.close()
                                            }
                                        }
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 1
                                        color: "#3f3f5f"
                                    }
                                    ScrollView {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        clip: true
                                        TextArea {
                                            text: statusIndicatorBtn.fullMsg
                                            color: "white"
                                            font.pixelSize: 13
                                            font.family: "Monospace"
                                            wrapMode: Text.WordWrap
                                            readOnly: true
                                            background: null
                                        }
                                    }
                                }
                            }
                        }

                        // 2. ERROR CLEAR BUTTON
                        VectorButton {
                            id: errClearBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "ErClr"
                            pathData: "M16,9v10H8V9h8m-1.5-6h-5l-1,1H5v2h14V4h-3.5l-1-1z M18,7H6v12c0,1.1,0.9,2,2,2h8c1.1,0,2-0.9,2-2V7z"
                            baseColor: "#EF5350"
                            onClicked: {
                                console.log("[UI] Requesting Error Clear");
                                robotController.clearErrors();
                                statusIndicatorBtn.popup.close();
                            }
                        }

                        // 3. MARK CLEAR BUTTON
                        VectorButton {
                            id: markClearBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "MkClr"
                            pathData: "M19,6.41L17.59,5,12,10.59,6.41,5,5,6.41,10.59,12,5,17.59,6.41,19,12,13.41,17.59,19,19,17.59,13.41,12z"
                            baseColor: "#FFA726"
                            onClicked: {
                                console.log("[UI] Requesting Mark Clear");
                                robotController.clearMarks();
                            }
                        }

                        // 4. CLOSE BUTTON
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "Close"
                            pathData: "M17.65 6.35C16.2 4.9 14.21 4 12 4c-4.42 0-7.99 3.58-7.99 8s3.57 8 7.99 8c3.73 0 6.84-2.55 7.73-6h-2.08c-.82 2.33-3.04 4-5.65 4-3.31 0-6-2.69-6-6s2.69-6 6-6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z"
                            baseColor: "#D32F2F"
                            onClicked: {
                                console.log("[UI] Close button clicked, opening confirmation.");
                                closeConfirmPopup.open();
                            }
                        }

                        // --- SHUTDOWN CONFIRMATION POPUP ---
                        Popup {
                            id: closeConfirmPopup
                            anchors.centerIn: Overlay.overlay // Centers on the entire screen
                            width: 380
                            height: 220
                            modal: true
                            closePolicy: Popup.NoAutoClose

                            Overlay.modal: Rectangle {
                                color: "#AA000000"
                            } // Darkens the whole app

                            background: Rectangle {
                                color: "#27273A"
                                border.color: "#E53935" // Professional Red Border
                                border.width: 2
                                radius: 8
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 20
                                spacing: 15

                                Text {
                                    text: "⚠️ SYSTEM SHUTDOWN"
                                    color: "#FF5252"
                                    font.bold: true
                                    font.pixelSize: 18
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                Text {
                                    text: "Are you sure you want to close the application and terminate all operations?"
                                    color: "white"
                                    font.pixelSize: 13
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                Item {
                                    Layout.fillHeight: true
                                } // Spacer

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 15

                                    TactileButton {
                                        text: "✖️ Cancel"
                                        baseColor: "#555"
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 45
                                        onClicked: closeConfirmPopup.close()
                                    }

                                    TactileButton {
                                        text: "🛑 Confirm Exit"
                                        baseColor: "#D32F2F"
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 45
                                        onClicked: {
                                            console.log("[SYSTEM] Operator confirmed application shutdown.");
                                            if (typeof robotController !== "undefined" && robotController) {
                                                robotController.closeShma();
                                                robotController.disconnectWebClient();
                                            }
                                            closeConfirmPopup.close();
                                            Qt.quit();
                                        }
                                    }
                                }
                            }
                        }
                        // 5. SPEED INPUT
                        TextField {
                            id: speedInputMain
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 35      // <-- ADD THIS
                            Layout.preferredHeight: 50    // <-- ADD THIS
                            text: "S: " + robotController.speedOp.toFixed(1) + " %"
                            readOnly: true
                            horizontalAlignment: Text.AlignCenter
                            font.pixelSize: 14
                            font.bold: true
                            color: "#00E676"
                            background: Rectangle {
                                color: "#11111b"
                                border.color: "#3f3f5f"
                                radius: 2
                                anchors.fill: parent
                                anchors.bottomMargin: 4   // Matches the VectorButton's lipHeight
                            }
                        }
                    }
                }

                // ============================================================
                // PAGE 2: Action Buttons (Row 2 and New Controls)
                // ============================================================
                Item {
                    GridLayout {
                        anchors.fill: parent
                        // UPDATE THESE FOUR VALUES:
                        anchors.margins: 8      // Reduced from 15
                        columns: 6
                        rowSpacing: 8           // Reduced from 12
                        columnSpacing: 8        // Reduced from 12
                        uniformCellWidths: true

                        // --- TOP ROW (Original Row 2) ---
                        // 1. FILES BUTTON
                        VectorButton {
                            id: filesBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property int activeIndex: 0
                            property string prStatus: "PR: None"
                            property string trStatus: "TR: None"
                            property string tpStatus: "TP: None"
                            property bool showingActions: false
                            property string selectedCategory: ""
                            property string tpSubMode: "MENU"
                            property string prSubMode: "MENU"

                            label: "Files"
                            pathData: icons.files
                            baseColor: "#673AB7"

                            onClicked: {
                                showingActions = false;
                                filesPopup.open();
                            }

                            Popup {
                                id: filesPopup
                                y: -height - 10 // Pops upwards
                                width: 350
                                height: 350
                                padding: 10
                                // --- ADD THESE THREE LINES ---
                                modal: true
                                focus: true
                                closePolicy: Popup.NoAutoClose

                                background: Rectangle {
                                    color: "#1e1e2e"
                                    border.color: "#3f3f5f"
                                    radius: 8
                                    clip: true
                                }

                                contentItem: Item {
                                    id: popupContent

                                    // VIEW 1: SELECT FILE TYPE
                                    ColumnLayout {
                                        anchors.fill: parent
                                        visible: !filesBtn.showingActions
                                        spacing: 5
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "SELECT TYPE"
                                            color: "#B0BEC5"
                                            font.bold: true
                                            font.pixelSize: 12
                                        }
                                        ScrollView {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            clip: true
                                            contentWidth: availableWidth
                                            ColumnLayout {
                                                width: parent.width
                                                spacing: 8
                                                VectorButton {
                                                    label: "Target Point Files"
                                                    visible: appWindow.canEditFiles
                                                    baseColor: "#00796B"
                                                    Layout.preferredHeight: 50
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        filesBtn.selectedCategory = "TP";
                                                        filesBtn.activeIndex = 2;
                                                        filesBtn.tpSubMode = "MENU";
                                                        robotController.refreshTpFiles();
                                                        filesBtn.showingActions = true;
                                                    }
                                                }
                                                VectorButton {
                                                    label: "Program Files"
                                                    baseColor: "#0091EA"
                                                    Layout.preferredHeight: 50
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        filesBtn.selectedCategory = "PR";
                                                        filesBtn.activeIndex = 0;
                                                        filesBtn.prSubMode = "MENU";
                                                        robotController.refreshPrFiles();
                                                        filesBtn.showingActions = true;
                                                    }
                                                }
                                                VectorButton {
                                                    label: "Trajectory Files"
                                                    visible: appWindow.canEditFiles
                                                    baseColor: "#673AB7"
                                                    Layout.preferredHeight: 50
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        filesBtn.selectedCategory = "TR";
                                                        filesBtn.activeIndex = 1;
                                                        filesBtn.showingActions = true;
                                                    }
                                                }
                                                VectorButton {
                                                                                                    label: "Load Table Mesh"
                                                                                                    baseColor: "#FF4081"
                                                                                                    pathData: "M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"
                                                                                                    Layout.fillWidth: true
                                                                                                    Layout.preferredHeight: 50
                                                                                                    onClicked: {
                                                                                                        filesBtn.selectedCategory = "MESH"
                                                                                                        filesBtn.showingActions = true
                                                                                                    }
                                                                                                }
                                            }
                                        }
                                        TactileButton {
                                            text: "CLOSE"
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 45
                                            baseColor: "#D32F2F" // Professional Red
                                            font.pixelSize: 20
                                            onClicked: filesPopup.close()
                                        }
                                    }

                                    // VIEW 2: ACTIONS CONTAINER
                                    Item {
                                        anchors.fill: parent
                                        visible: filesBtn.showingActions
                                        Item {
                                                                                    id: meshLogicContainer
                                                                                    anchors.fill: parent
                                                                                    visible: filesBtn.selectedCategory === "MESH"
                                                                                    ColumnLayout {
                                                                                        anchors.fill: parent
                                                                                        spacing: 10
                                                                                        Text {
                                                                                            text: "SELECT TABLE MESH"
                                                                                            color: "#40C4FF"
                                                                                            font.bold: true
                                                                                            Layout.alignment: Qt.AlignHCenter
                                                                                        }
                                                                                        Rectangle { Layout.fillWidth: true; height: 1; color: "#3f3f5f" }
                                                                                        VectorButton {
                                                                                                                                            label: "Standard Table.mesh"
                                                                                                                                            baseColor: "#2E7D32"
                                                                                                                                            Layout.fillWidth: true
                                                                                                                                            onClicked: {
                                                                                                                                                     mainLayout.tableMeshSource = "qrc:/meshes/table.mesh";
                                                                                                                                                     filesPopup.close();
                                                                                                                                             }
                                                                                                                                        }
                                                                                        Layout.fillWidth: true

                                                                                        Item { Layout.fillHeight: true }
                                                                                        TactileButton {
                                                                                            text: "BACK"
                                                                                            baseColor: "#555566"
                                                                                            Layout.fillWidth: true
                                                                                            Layout.preferredHeight: 45
                                                                                            onClicked: filesBtn.showingActions = false
                                                                                        }
                                                                                    }
                                                                                }

                                        // TP FILES LOGIC
                                        Item {
                                            id: tpLogicContainer
                                            anchors.fill: parent
                                            visible: filesBtn.selectedCategory === "TP"
                                            ColumnLayout {
                                                anchors.fill: parent
                                                visible: filesBtn.tpSubMode === "MENU"
                                                spacing: 10
                                                Text {
                                                    text: "TP OPERATIONS"
                                                    color: "#B0BEC5"
                                                    font.bold: true
                                                    font.pixelSize: 12
                                                    Layout.alignment: Qt.AlignHCenter
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                }
                                                VectorButton {
                                                    label: "New TP File"
                                                    visible: appWindow.canEditFiles  // <--- ADD THIS
                                                    baseColor: "#2E7D32"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: filesBtn.tpSubMode = "NEW"
                                                }
                                                VectorButton {
                                                    label: "Open TP File"
                                                    baseColor: "#0091EA"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        robotController.refreshTpFiles();
                                                        filesBtn.tpSubMode = "OPEN";
                                                    }
                                                }
                                                VectorButton {
                                                    label: "Delete TP File"
                                                    visible: appWindow.canEditFiles  // <--- ADD THIS
                                                    baseColor: "#D32F2F"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        robotController.refreshTpFiles();
                                                        filesBtn.tpSubMode = "DELETE";
                                                    }
                                                }
                                                Item {
                                                    Layout.fillHeight: true
                                                }
                                                TactileButton {
                                                    text: "BACK"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 45
                                                    font.pixelSize: 20
                                                    baseColor: "#555566" // Neutral Dark Gray-Blue
                                                    onClicked: filesBtn.showingActions = false
                                                }
                                            }
                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.margins: 12
                                                visible: filesBtn.tpSubMode === "NEW"
                                                spacing: 15
                                                Text {
                                                    text: "CREATE NEW TP"
                                                    color: "#00E676"
                                                    font.pixelSize: 14
                                                    font.bold: true
                                                    Layout.alignment: Qt.AlignHCenter
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                    opacity: 0.5
                                                }
                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 5
                                                    Text {
                                                        text: "FILENAME"
                                                        color: "#8888aa"
                                                        font.pixelSize: 10
                                                        font.bold: true
                                                    }
                                                    TextField {
                                                        id: newTpFileNameInput
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        placeholderText: "e.g., Weld_Path_01"
                                                        placeholderTextColor: "#555577"
                                                        color: "white"
                                                        font.family: "Monospace"
                                                        leftPadding: 10
                                                        readOnly: true
                                                        background: Rectangle {
                                                            color: "#0a0a12"
                                                            border.color: parent.activeFocus ? "#00E676" : "#3f3f5f"
                                                            border.width: parent.activeFocus ? 2 : 1
                                                            radius: 4
                                                        }
                                                        onTextChanged: tpFileExistsWarning.visible = false
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            onClicked: {
                                                                parent.forceActiveFocus();
                                                                Qt.inputMethod.hide();
                                                                appWindow.showKeypad(parent);
                                                            }
                                                        }
                                                    }
                                                    Text {
                                                        id: tpFileExistsWarning
                                                        text: "⚠️ File already exists. Please use another name."
                                                        color: "#FF5252"
                                                        font.pixelSize: 14
                                                        font.bold: true
                                                        visible: false
                                                        Layout.alignment: Qt.AlignLeft
                                                        Layout.leftMargin: 2
                                                    }
                                                }
                                                Item {
                                                    Layout.fillHeight: true
                                                }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 10
                                                    TactileButton {
                                                        text: "CANCEL"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        baseColor: "#D32F2F"
                                                        onClicked: {
                                                            newTpFileNameInput.text = "";
                                                            filesBtn.tpSubMode = "MENU";
                                                        }
                                                    }
                                                    TactileButton {
                                                        text: "CREATE"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        baseColor: "#2E7D32"
                                                        enabled: newTpFileNameInput.text.length > 0
                                                        opacity: enabled ? 1.0 : 0.5
                                                        onClicked: {
                                                            let newName = newTpFileNameInput.text.trim();
                                                            let allFiles = robotController.tpFileList || [];
                                                            let fileExists = false;
                                                            for (var i = 0; i < allFiles.length; i++) {
                                                                let existingName = allFiles[i].split("|")[0];
                                                                if (existingName.toLowerCase() === newName.toLowerCase()) {
                                                                    fileExists = true;
                                                                    break;
                                                                }
                                                            }
                                                            if (fileExists) {
                                                                tpFileExistsWarning.visible = true;
                                                            } else {
                                                                robotController.handleNewTp(newName);
                                                                filesBtn.tpStatus = "New TP: " + newName;
                                                                newTpFileNameInput.text = "";
                                                                tpFileExistsWarning.visible = false;
                                                                filesPopup.close();
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                            ColumnLayout {
                                                id: tpSelectionRoot
                                                anchors.fill: parent
                                                anchors.margins: 12
                                                visible: filesBtn.tpSubMode === "OPEN" || filesBtn.tpSubMode === "DELETE"
                                                spacing: 10
                                                property var selectedFiles: []
                                                property string searchText: ""
                                                function toggleSelection(fileName) {
                                                    if (filesBtn.tpSubMode === "OPEN") {
                                                        if (selectedFiles.indexOf(fileName) === -1)
                                                            selectedFiles = [fileName];
                                                    } else {
                                                        var temp = selectedFiles.slice(0);
                                                        var index = temp.indexOf(fileName);
                                                        if (index > -1)
                                                            temp.splice(index, 1);
                                                        else
                                                            temp.push(fileName);
                                                        selectedFiles = temp;
                                                    }
                                                }
                                                function toggleSelectAll() {
                                                    if (filesBtn.tpSubMode === "OPEN")
                                                        return;
                                                    var currentList = tpListViewModal.model;
                                                    if (selectedFiles.length === currentList.length) {
                                                        selectedFiles = [];
                                                    } else {
                                                        var newSelection = [];
                                                        for (var i = 0; i < currentList.length; i++)
                                                            newSelection.push(currentList[i].split("|")[0]);
                                                        selectedFiles = newSelection;
                                                    }
                                                }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Item {
                                                        Layout.fillWidth: true
                                                    }
                                                    Text {
                                                        text: filesBtn.tpSubMode === "OPEN" ? "SELECT TO OPEN" : "SELECT TO DELETE"
                                                        color: filesBtn.tpSubMode === "OPEN" ? "#0091EA" : "#FF5252"
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                    }
                                                    Item {
                                                        Layout.fillWidth: true
                                                    }
                                                    Rectangle {
                                                        visible: filesBtn.tpSubMode === "DELETE"
                                                        width: 70
                                                        height: 20
                                                        color: "transparent"
                                                        border.color: "#FF5252"
                                                        radius: 4
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: tpSelectionRoot.selectedFiles.length > 0 && tpSelectionRoot.selectedFiles.length === tpListViewModal.model.length ? "NONE" : "ALL"
                                                            color: "#FF5252"
                                                            font.pixelSize: 10
                                                            font.bold: true
                                                        }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            onClicked: tpSelectionRoot.toggleSelectAll()
                                                        }
                                                    }
                                                    Item {
                                                        visible: filesBtn.tpSubMode === "OPEN"
                                                        width: 70
                                                    }
                                                }
                                                TextField {
                                                    id: tpSearchInputModal
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 35
                                                    placeholderText: "Search TP files..."
                                                    placeholderTextColor: "#555577"
                                                    color: "white"
                                                    font.family: "Monospace"
                                                    leftPadding: 10
                                                    readOnly: true
                                                    background: Rectangle {
                                                        color: "#0a0a12"
                                                        border.color: parent.activeFocus ? "#00E676" : "#3f3f5f"
                                                        border.width: parent.activeFocus ? 2 : 1
                                                        radius: 4
                                                    }
                                                    onTextChanged: tpSelectionRoot.searchText = text
                                                    MouseArea {
                                                        anchors.fill: parent
                                                        onClicked: {
                                                            parent.forceActiveFocus();
                                                            Qt.inputMethod.hide();
                                                            appWindow.showKeypad(parent);
                                                        }
                                                    }
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    color: "#0a0a12"
                                                    radius: 4
                                                    border.color: "#1e1e2e"
                                                    clip: true
                                                    ListView {
                                                        id: tpListViewModal
                                                        anchors.fill: parent
                                                        anchors.margins: 2
                                                        model: {
                                                            var allFiles = robotController.tpFileList || [];
                                                            if (tpSelectionRoot.searchText.trim() === "")
                                                                return allFiles;
                                                            return allFiles.filter(function (file) {
                                                                var fileName = file.split("|")[0].toLowerCase();
                                                                return fileName.indexOf(tpSelectionRoot.searchText.toLowerCase()) !== -1;
                                                            });
                                                        }
                                                        ScrollBar.vertical: ScrollBar {
                                                            policy: ScrollBar.AsNeeded
                                                        }
                                                        delegate: ItemDelegate {
                                                            width: tpListViewModal.width
                                                            height: 55
                                                            readonly property var fileData: modelData.split("|")
                                                            readonly property string fileName: fileData[0]
                                                            readonly property string fileDate: fileData.length > 1 ? fileData[1] : ""
                                                            readonly property bool isSelected: tpSelectionRoot.selectedFiles.indexOf(fileName) > -1
                                                            readonly property color themeColor: filesBtn.tpSubMode === "OPEN" ? "#2979FF" : "#FF5252"
                                                            background: Rectangle {
                                                                color: isSelected ? "#222233" : (parent.hovered ? "#161625" : "transparent")
                                                                Rectangle {
                                                                    anchors.left: parent.left
                                                                    height: parent.height * 0.7
                                                                    width: 3
                                                                    anchors.verticalCenter: parent.verticalCenter
                                                                    color: themeColor
                                                                    visible: isSelected || parent.parent.hovered
                                                                }
                                                            }
                                                            contentItem: RowLayout {
                                                                spacing: 12
                                                                Rectangle {
                                                                    width: 18
                                                                    height: 18
                                                                    radius: filesBtn.tpSubMode === "OPEN" ? 9 : 3
                                                                    color: isSelected ? themeColor : "transparent"
                                                                    border.color: isSelected ? themeColor : "#555"
                                                                    Text {
                                                                        anchors.centerIn: parent
                                                                        text: "✓"
                                                                        color: "white"
                                                                        visible: isSelected
                                                                        font.bold: true
                                                                        font.pixelSize: 10
                                                                    }
                                                                }
                                                                Text {
                                                                    text: "📄"
                                                                    font.pixelSize: 16
                                                                    opacity: 0.6
                                                                }
                                                                ColumnLayout {
                                                                    Layout.fillWidth: true
                                                                    spacing: 2
                                                                    Text {
                                                                        text: fileName
                                                                        color: "white"
                                                                        font.family: "Monospace"
                                                                        font.pixelSize: 16
                                                                        font.bold: true
                                                                    }
                                                                    Text {
                                                                        text: "Created: " + fileDate
                                                                        color: "#ffffff"
                                                                        font.pixelSize: 12
                                                                        font.family: "Monospace"
                                                                    }
                                                                }
                                                            }
                                                            onClicked: tpSelectionRoot.toggleSelection(fileName)
                                                        }
                                                    }
                                                }
                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    TactileButton {
                                                        visible: filesBtn.tpSubMode === "OPEN" && tpSelectionRoot.selectedFiles.length > 0
                                                        text: "OPEN FILE (" + tpSelectionRoot.selectedFiles[0] + ")"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        font.pixelSize: 17
                                                        baseColor: "#2979FF"
                                                        onClicked: {
                                                            robotController.handleOpenTp(tpSelectionRoot.selectedFiles[0]);
                                                            filesBtn.tpStatus = "Opened: " + tpSelectionRoot.selectedFiles[0];

                                                            // UPDATE GLOBAL PROPERTY HERE
                                                            appWindow.activeTpFileName = tpSelectionRoot.selectedFiles[0];

                                                            tpSelectionRoot.selectedFiles = [];
                                                            tpSearchInputModal.text = "";
                                                            filesPopup.close();
                                                        }
                                                    }
                                                    TactileButton {
                                                        visible: filesBtn.tpSubMode === "DELETE" && tpSelectionRoot.selectedFiles.length > 0
                                                        text: "DELETE SELECTED (" + tpSelectionRoot.selectedFiles.length + ")"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        font.pixelSize: 17
                                                        baseColor: "#D32F2F"
                                                        onClicked: {
                                                            for (var i = 0; i < tpSelectionRoot.selectedFiles.length; i++)
                                                                robotController.handleDeleteTp(tpSelectionRoot.selectedFiles[i]);
                                                            filesBtn.tpStatus = "Deleted Files";
                                                            tpSelectionRoot.selectedFiles = [];
                                                            tpSearchInputModal.text = "";
                                                            filesPopup.close();
                                                        }
                                                    }
                                                    TactileButton {
                                                        text: "RETURN TO MENU"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        font.pixelSize: 17
                                                        baseColor: "#3F3F5F" // A dark purple-blue to match your theme
                                                        onClicked: {
                                                            tpSelectionRoot.selectedFiles = [];
                                                            tpSearchInputModal.text = "";
                                                            filesBtn.tpSubMode = "MENU";
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        // PR FILES LOGIC
                                        Item {
                                            id: prLogicContainer
                                            anchors.fill: parent
                                            visible: filesBtn.selectedCategory === "PR"
                                            ColumnLayout {
                                                anchors.fill: parent
                                                visible: filesBtn.prSubMode === "MENU"
                                                spacing: 10
                                                Text {
                                                    text: "PR OPERATIONS"
                                                    color: "#B0BEC5"
                                                    font.bold: true
                                                    font.pixelSize: 12
                                                    Layout.alignment: Qt.AlignHCenter
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                }
                                                VectorButton {
                                                    label: "New PR File"
                                                    visible: appWindow.canEditFiles  // <--- ADD THIS
                                                    baseColor: "#2E7D32"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: filesBtn.prSubMode = "NEW"
                                                }
                                                VectorButton {
                                                    label: "Open PR File"
                                                    baseColor: "#0091EA"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        robotController.refreshPrFiles();
                                                        filesBtn.prSubMode = "OPEN";
                                                    }
                                                }
                                                VectorButton {
                                                    label: "Delete PR File"
                                                    visible: appWindow.canEditFiles  // <--- ADD THIS
                                                    baseColor: "#D32F2F"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        robotController.refreshPrFiles();
                                                        filesBtn.prSubMode = "DELETE";
                                                    }
                                                }
                                                Item {
                                                    Layout.fillHeight: true
                                                }
                                                TactileButton {
                                                    text: "BACK"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 45
                                                    font.pixelSize: 20
                                                    baseColor: "#555566" // Neutral Dark Gray-Blue
                                                    onClicked: filesBtn.showingActions = false
                                                }
                                            }
                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.margins: 12
                                                visible: filesBtn.prSubMode === "NEW"
                                                spacing: 15
                                                Text {
                                                    text: "CREATE NEW PR"
                                                    color: "#00E676"
                                                    font.pixelSize: 14
                                                    font.bold: true
                                                    Layout.alignment: Qt.AlignHCenter
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                    opacity: 0.5
                                                }
                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 5
                                                    Text {
                                                        text: "FILENAME"
                                                        color: "#8888aa"
                                                        font.pixelSize: 10
                                                        font.bold: true
                                                    }
                                                    TextField {
                                                        id: newPrNameInput
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        placeholderText: "e.g., Program_01"
                                                        placeholderTextColor: "#555577"
                                                        color: "white"
                                                        font.family: "Monospace"
                                                        leftPadding: 10
                                                        readOnly: true
                                                        background: Rectangle {
                                                            color: "#0a0a12"
                                                            border.color: parent.activeFocus ? "#00E676" : "#3f3f5f"
                                                            border.width: parent.activeFocus ? 2 : 1
                                                            radius: 4
                                                        }
                                                        onTextChanged: prFileExistsWarning.visible = false
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            onClicked: {
                                                                parent.forceActiveFocus();
                                                                Qt.inputMethod.hide();
                                                                appWindow.showKeypad(parent);
                                                            }
                                                        }
                                                    }
                                                    Text {
                                                        id: prFileExistsWarning
                                                        text: "⚠️ File already exists. Please use another name."
                                                        color: "#FF5252"
                                                        font.pixelSize: 14
                                                        font.bold: true
                                                        visible: false
                                                        Layout.alignment: Qt.AlignLeft
                                                        Layout.leftMargin: 2
                                                    }
                                                }
                                                Item {
                                                    Layout.fillHeight: true
                                                }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 10
                                                    TactileButton {
                                                        text: "CANCEL"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        baseColor: "#D32F2F" // The red color you were using
                                                        onClicked: {
                                                            newPrNameInput.text = "";
                                                            filesBtn.prSubMode = "MENU";
                                                        }
                                                    }
                                                    TactileButton {
                                                        text: "CREATE"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        baseColor: "#2E7D32" // The green color you were using
                                                        enabled: newPrNameInput.text.length > 0
                                                        opacity: enabled ? 1.0 : 0.5 // Keep the disabled fading effec
                                                        onClicked: {
                                                            let newName = newPrNameInput.text.trim();
                                                            let allFiles = robotController.prFileList || [];
                                                            let fileExists = false;
                                                            for (var i = 0; i < allFiles.length; i++) {
                                                                let existingName = allFiles[i].split("|")[0];
                                                                if (existingName.toLowerCase() === newName.toLowerCase()) {
                                                                    fileExists = true;
                                                                    break;
                                                                }
                                                            }
                                                            if (fileExists) {
                                                                prFileExistsWarning.visible = true;
                                                            } else {
                                                                robotController.handleNewPr(newName);
                                                                filesBtn.prStatus = "New PR: " + newName;
                                                                newPrNameInput.text = "";
                                                                prFileExistsWarning.visible = false;
                                                                filesPopup.close();
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                            ColumnLayout {
                                                id: prSelectionRoot
                                                anchors.fill: parent
                                                anchors.margins: 12
                                                visible: filesBtn.prSubMode === "OPEN" || filesBtn.prSubMode === "DELETE"
                                                spacing: 10
                                                property var selectedFiles: []
                                                property string searchText: ""
                                                function toggleSelection(fileName) {
                                                    if (filesBtn.prSubMode === "OPEN") {
                                                        if (selectedFiles.indexOf(fileName) === -1)
                                                            selectedFiles = [fileName];
                                                    } else {
                                                        var temp = selectedFiles.slice(0);
                                                        var index = temp.indexOf(fileName);
                                                        if (index > -1)
                                                            temp.splice(index, 1);
                                                        else
                                                            temp.push(fileName);
                                                        selectedFiles = temp;
                                                    }
                                                }
                                                function toggleSelectAll() {
                                                    if (filesBtn.prSubMode === "OPEN")
                                                        return;
                                                    var currentList = prListView.model;
                                                    if (selectedFiles.length === currentList.length) {
                                                        selectedFiles = [];
                                                    } else {
                                                        var newSelection = [];
                                                        for (var i = 0; i < currentList.length; i++)
                                                            newSelection.push(currentList[i].split("|")[0]);
                                                        selectedFiles = newSelection;
                                                    }
                                                }
                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Item {
                                                        Layout.fillWidth: true
                                                    }
                                                    Text {
                                                        text: filesBtn.prSubMode === "OPEN" ? "SELECT TO OPEN" : "SELECT TO DELETE"
                                                        color: filesBtn.prSubMode === "OPEN" ? "#0091EA" : "#FF5252"
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                    }
                                                    Item {
                                                        Layout.fillWidth: true
                                                    }
                                                    Rectangle {
                                                        visible: filesBtn.prSubMode === "DELETE"
                                                        width: 70
                                                        height: 20
                                                        color: "transparent"
                                                        border.color: "#FF5252"
                                                        radius: 4
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: prSelectionRoot.selectedFiles.length > 0 && prSelectionRoot.selectedFiles.length === prListView.model.length ? "NONE" : "ALL"
                                                            color: "#FF5252"
                                                            font.pixelSize: 10
                                                            font.bold: true
                                                        }
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            onClicked: prSelectionRoot.toggleSelectAll()
                                                        }
                                                    }
                                                    Item {
                                                        visible: filesBtn.prSubMode === "OPEN"
                                                        width: 70
                                                    }
                                                }
                                                TextField {
                                                    id: prSearchInput
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 35
                                                    placeholderText: "Search PR files..."
                                                    placeholderTextColor: "#555577"
                                                    color: "white"
                                                    font.family: "Monospace"
                                                    leftPadding: 10
                                                    readOnly: true
                                                    background: Rectangle {
                                                        color: "#0a0a12"
                                                        border.color: parent.activeFocus ? "#00E676" : "#3f3f5f"
                                                        border.width: parent.activeFocus ? 2 : 1
                                                        radius: 4
                                                    }
                                                    onTextChanged: prSelectionRoot.searchText = text
                                                    MouseArea {
                                                        anchors.fill: parent
                                                        onClicked: {
                                                            parent.forceActiveFocus();
                                                            Qt.inputMethod.hide();
                                                            appWindow.showKeypad(parent);
                                                        }
                                                    }
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    color: "#0a0a12"
                                                    radius: 4
                                                    border.color: "#1e1e2e"
                                                    clip: true
                                                    ListView {
                                                        id: prListView
                                                        anchors.fill: parent
                                                        anchors.margins: 2
                                                        model: {
                                                            var allFiles = robotController.prFileList || [];
                                                            if (prSelectionRoot.searchText.trim() === "")
                                                                return allFiles;
                                                            return allFiles.filter(function (file) {
                                                                var fileName = file.split("|")[0].toLowerCase();
                                                                return fileName.indexOf(prSelectionRoot.searchText.toLowerCase()) !== -1;
                                                            });
                                                        }
                                                        ScrollBar.vertical: ScrollBar {
                                                            policy: ScrollBar.AsNeeded
                                                        }
                                                        delegate: ItemDelegate {
                                                            width: prListView.width
                                                            height: 55
                                                            readonly property var fileData: modelData.split("|")
                                                            readonly property string fileName: fileData[0]
                                                            readonly property string fileDate: fileData.length > 1 ? fileData[1] : ""
                                                            readonly property bool isSelected: prSelectionRoot.selectedFiles.indexOf(fileName) > -1
                                                            readonly property color themeColor: filesBtn.prSubMode === "OPEN" ? "#2979FF" : "#FF5252"
                                                            background: Rectangle {
                                                                color: isSelected ? "#222233" : (parent.hovered ? "#161625" : "transparent")
                                                                Rectangle {
                                                                    anchors.left: parent.left
                                                                    height: parent.height * 0.7
                                                                    width: 3
                                                                    anchors.verticalCenter: parent.verticalCenter
                                                                    color: themeColor
                                                                    visible: isSelected || parent.parent.hovered
                                                                }
                                                            }
                                                            contentItem: RowLayout {
                                                                spacing: 12
                                                                Rectangle {
                                                                    width: 18
                                                                    height: 18
                                                                    radius: filesBtn.prSubMode === "OPEN" ? 9 : 3
                                                                    color: isSelected ? themeColor : "transparent"
                                                                    border.color: isSelected ? themeColor : "#555"
                                                                    Text {
                                                                        anchors.centerIn: parent
                                                                        text: "✓"
                                                                        color: "white"
                                                                        visible: isSelected
                                                                        font.bold: true
                                                                        font.pixelSize: 10
                                                                    }
                                                                }
                                                                Text {
                                                                    text: "⚙️"
                                                                    font.pixelSize: 16
                                                                    opacity: 0.6
                                                                }
                                                                ColumnLayout {
                                                                    Layout.fillWidth: true
                                                                    spacing: 2
                                                                    Text {
                                                                        text: fileName
                                                                        color: "white"
                                                                        font.family: "Monospace"
                                                                        font.pixelSize: 16
                                                                        font.bold: true
                                                                    }
                                                                    Text {
                                                                        text: "Created: " + fileDate
                                                                        color: "#ffffff"
                                                                        font.pixelSize: 12
                                                                        font.family: "Monospace"
                                                                    }
                                                                }
                                                            }
                                                            onClicked: prSelectionRoot.toggleSelection(fileName)
                                                        }
                                                    }
                                                }
                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    TactileButton {
                                                        visible: filesBtn.prSubMode === "OPEN" && prSelectionRoot.selectedFiles.length > 0
                                                        text: "OPEN PROGRAM (" + prSelectionRoot.selectedFiles[0] + ")"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        font.pixelSize: 17
                                                        baseColor: "#2979FF" // The blue color you were using
                                                        onClicked: {
                                                            robotController.handleOpenPr(prSelectionRoot.selectedFiles[0]);
                                                            filesBtn.prStatus = "Opened PR: " + prSelectionRoot.selectedFiles[0];

                                                            // UPDATE GLOBAL PROPERTY HERE
                                                            appWindow.activePrFileName = prSelectionRoot.selectedFiles[0];

                                                            prSelectionRoot.selectedFiles = [];
                                                            prSearchInput.text = "";
                                                            filesPopup.close();
                                                        }
                                                    }
                                                    TactileButton {
                                                        visible: filesBtn.prSubMode === "DELETE" && prSelectionRoot.selectedFiles.length > 0
                                                        text: "DELETE SELECTED (" + prSelectionRoot.selectedFiles.length + ")"
                                                        Layout.fillWidth: true
                                                        font.pixelSize: 17
                                                        Layout.preferredHeight: 40
                                                        baseColor: "#D32F2F" // The red color you were using
                                                        onClicked: {
                                                            for (var i = 0; i < prSelectionRoot.selectedFiles.length; i++)
                                                                robotController.handleDeletePr(prSelectionRoot.selectedFiles[i]);
                                                            filesBtn.prStatus = "Deleted PRs";
                                                            prSelectionRoot.selectedFiles = [];
                                                            prSearchInput.text = "";
                                                            filesPopup.close();
                                                        }
                                                    }
                                                    TactileButton {
                                                        text: "RETURN TO MENU"
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 40
                                                        font.pixelSize: 17
                                                        baseColor: "#3F3F5F"
                                                        onClicked: {
                                                            prSelectionRoot.selectedFiles = [];
                                                            prSearchInput.text = "";
                                                            filesBtn.prSubMode = "MENU";
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        // TR FILES LOGIC
                                        Item {
                                            id: trLogicContainer
                                            anchors.fill: parent
                                            visible: filesBtn.selectedCategory === "TR"
                                            ColumnLayout {
                                                anchors.fill: parent
                                                spacing: 10
                                                Text {
                                                    text: "TR OPERATIONS"
                                                    color: "#B0BEC5"
                                                    font.bold: true
                                                    font.pixelSize: 12
                                                    Layout.alignment: Qt.AlignHCenter
                                                }
                                                Rectangle {
                                                    Layout.fillWidth: true
                                                    height: 1
                                                    color: "#3f3f5f"
                                                }
                                                VectorButton {
                                                    label: "New TR File"
                                                    visible: appWindow.canEditFiles  // <--- ADD THIS
                                                    baseColor: "#2E7D32"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        filesBtn.trStatus = "New TR Created";
                                                        filesPopup.close();
                                                    }
                                                }
                                                VectorButton {
                                                    label: "Open TR File"
                                                    baseColor: "#673AB7"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        filesBtn.trStatus = "TR Opened";
                                                        filesPopup.close();
                                                    }
                                                }
                                                VectorButton {
                                                    label: "Delete TR File"
                                                    visible: appWindow.canEditFiles  // <--- ADD THIS
                                                    baseColor: "#D32F2F"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 50
                                                    Layout.fillHeight: false
                                                    Layout.maximumHeight: 50
                                                    onClicked: {
                                                        filesBtn.trStatus = "TR Deleted";
                                                        filesPopup.close();
                                                    }
                                                }
                                                Item {
                                                    Layout.fillHeight: true
                                                }
                                                TactileButton {
                                                    text: "BACK"
                                                    Layout.fillWidth: true
                                                    Layout.preferredHeight: 45
                                                    font.pixelSize: 20
                                                    baseColor: "#555566" // Neutral Dark Gray-Blue
                                                    onClicked: filesBtn.showingActions = false
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // 2. TP Field
                        TextField {
                            id: tpField
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 35      // <-- ADD THIS
                            Layout.preferredHeight: 50    // <-- ADD THIS
                            placeholderText: "TP: None"
                            text: filesBtn.tpStatus
                            horizontalAlignment: Text.AlignLeft
                            leftPadding: 10
                            font.pixelSize: 14
                            color: "white"
                            readOnly: true
                            background: Rectangle {
                                color: "#11111b"
                                border.color: filesBtn.activeIndex === 2 ? "#00796B" : "#3f3f5f"
                                border.width: filesBtn.activeIndex === 2 ? 2 : 1
                                radius: 2
                                anchors.fill: parent
                                anchors.bottomMargin: 4   // Matches the VectorButton's lipHeight
                            }
                        }

                        // 3. PR Field
                        TextField {
                            id: prField
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 35      // <-- ADD THIS
                            Layout.preferredHeight: 50    // <-- ADD THIS
                            placeholderText: "PR: None"
                            text: filesBtn.prStatus
                            horizontalAlignment: Text.AlignLeft
                            leftPadding: 10
                            font.pixelSize: 14
                            color: "white"
                            readOnly: true
                            background: Rectangle {
                                color: "#11111b"
                                border.color: filesBtn.activeIndex === 0 ? "#0091EA" : "#3f3f5f"
                                border.width: filesBtn.activeIndex === 0 ? 2 : 1
                                radius: 2
                                anchors.fill: parent
                                anchors.bottomMargin: 4   // Matches the VectorButton's lipHeight
                            }
                        }

                        // 4. TR Field
                        TextField {
                            id: trField
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 35      // <-- ADD THIS
                            Layout.preferredHeight: 50    // <-- ADD THIS
                            placeholderText: "TR: None"
                            text: filesBtn.trStatus
                            horizontalAlignment: Text.AlignLeft
                            leftPadding: 10
                            font.pixelSize: 14
                            color: "white"
                            readOnly: true
                            background: Rectangle {
                                color: "#11111b"
                                border.color: filesBtn.activeIndex === 1 ? "#673AB7" : "#3f3f5f"
                                border.width: filesBtn.activeIndex === 1 ? 2 : 1
                                radius: 2
                                anchors.fill: parent
                                anchors.bottomMargin: 4   // Matches the VectorButton's lipHeight
                            }
                        }

                        // 5. TOOLS BUTTON
                        VectorButton {
                            id: toolsBtn
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            property bool showingActions: false
                            property string selectedTool: ""
                            label: selectedTool === "" ? "Tools" : selectedTool
                            baseColor: selectedTool === "" ? "#c71585" : "#2E7D32"
                            pathData: selectedTool === "" ? "M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z" : "M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"

                            onClicked: {
                                showingActions = false;
                                toolsPopup.open();
                            }

                            Popup {
                                id: toolsPopup
                                y: -height - 10 // Pops upwards
                                width: 220
                                height: 340
                                padding: 10
                                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                background: Rectangle {
                                    color: "#1e1e2e"
                                    border.color: "#3f3f5f"
                                    radius: 8
                                }

                                contentItem: Item {
                                    ColumnLayout {
                                        anchors.fill: parent
                                        visible: !toolsBtn.showingActions
                                        spacing: 5
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "AVAILABLE TOOLS"
                                            color: "#B0BEC5"
                                            font.bold: true
                                            font.pixelSize: 12
                                        }
                                        ScrollView {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            clip: true
                                            contentWidth: availableWidth
                                            ColumnLayout {
                                                width: parent.width
                                                spacing: 8
                                                Repeater {
                                                    model: 10
                                                    delegate: VectorButton {
                                                        label: "Tool " + (index + 1)
                                                        baseColor: toolsBtn.selectedTool === label ? "#2E7D32" : "#c71585"
                                                        Layout.preferredHeight: 45
                                                        Layout.fillWidth: true
                                                        onClicked: {
                                                            toolsBtn.selectedTool = label;
                                                            toolsPopup.close();
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // 6. Tool Name Input
                        TextField {
                            id: toolNameInput
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 35      // <-- ADD THIS
                            Layout.preferredHeight: 50    // <-- ADD THIS
                            placeholderText: "Tool Name..."
                            horizontalAlignment: Text.AlignLeft
                            leftPadding: 10
                            font.pixelSize: 14
                            color: "white"
                            readOnly: true
                            background: Rectangle {
                                color: "#11111b"
                                border.color: "#3f3f5f"
                                radius: 2
                                anchors.fill: parent
                                anchors.bottomMargin: 4   // Matches the VectorButton's lipHeight
                            }
                            // --- 2. ADD MOUSEAREA TO TRIGGER YOUR KEYPAD ---
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    toolNameInput.forceActiveFocus();
                                    Qt.inputMethod.hide();
                                    appWindow.showKeypad(toolNameInput);
                                }
                            }
                        }

                        // --- BOTTOM ROW (New Controls) ---

                        // New Button 1
                        VectorButton {
                                                    label: "Action 1"
                                                    baseColor: "#3F51B5"
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    pathData: icons.files
                                                    onClicked: {
                                                        filesBtn.selectedCategory = "MESH"
                                                        filesBtn.showingActions = true
                                                        filesPopup.open()
                                                    }
                                                }

                        // New Button 2
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "Action 2"
                            baseColor: "#546E7A"
                        }

                        // New Button 3
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "Action 3"
                            baseColor: "#546E7A"
                        }

                        // New Button 4
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "Action 4"
                            baseColor: "#546E7A"
                        }

                        // New Button 5
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "Action 5"
                            baseColor: "#546E7A"
                        }

                        // New Button 6
                        VectorButton {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: "Action 6"
                            baseColor: "#546E7A"
                        }
                    }
                }
            }

            PageIndicator {
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 5
                count: bottomSwipeView.count
                currentIndex: bottomSwipeView.currentIndex
                interactive: true
                delegate: Rectangle {
                    implicitWidth: 14
                    implicitHeight: 4
                    radius: 2
                    color: index === bottomSwipeView.currentIndex ? "#40C4FF" : "#555566"
                    opacity: index === bottomSwipeView.currentIndex ? 1.0 : 0.5
                }
            }
        }
    }

    // --- REUSABLE HUD VALUE COMPONENT ---
    component HudValue: ColumnLayout {
        spacing: 2
        property alias label: lbl.text
        property alias value: val.text
        property color valColor: "white"
        property int labelSize: 14
        property int valueSize: 16

        Text {
            id: lbl
            color: "#aaa"
            font.pixelSize: labelSize
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }
        Text {
            id: val
            color: parent.valColor
            font.pixelSize: valueSize
            font.family: "Monospace"
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }
    }

    // --- REUSABLE COMPONENTS ---
    component MenuSection: ColumnLayout {
        property string title: ""
        property bool expanded: false
        Layout.fillWidth: true
        spacing: 0
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 35
            color: sectionMa.containsMouse ? "#32324A" : "#1E1E2E"
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                Text {
                    text: title
                    color: expanded ? "#40C4FF" : "#FFFFFF"
                    font.pixelSize: 13
                    font.bold: true
                    Layout.fillWidth: true
                }

                Text {
                    text: expanded ? "▲" : "▼"
                    color: "#607D8B"
                    font.pixelSize: 10
                }
            }

            MouseArea {
                id: sectionMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: expanded = !expanded
                preventStealing: true
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: "#3f3f5f"
        }
    }

    component MenuAction: Rectangle {
        id: actionRoot
        property string textLabel: ""
        property bool isActive: false
        property var action: function () {}
        Layout.fillWidth: true
        Layout.preferredHeight: 30
        color: actionMa.containsMouse ? "#3B3B50" : "transparent"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 20

            Text {
                text: actionRoot.textLabel
                color: actionRoot.isActive ? "#00E676" : "#FFFFFF"
                font.pixelSize: 15
                font.bold: actionRoot.isActive
            }
        }

        MouseArea {
            id: actionMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                console.log("[Menu Action] " + actionRoot.textLabel + " clicked.");
                actionRoot.action();
            }
            preventStealing: true
        }
    }

    // =========================================================
    // REUSABLE TACTILE BUTTON COMPONENT
    // =========================================================
    component TactileButton: Button {
        id: tactileCtrl
        property color baseColor: "#555"
        property color txtColor: "white"
        property int lipHeight: 4

        background: Rectangle {
            color: tactileCtrl.pressed ? Qt.darker(tactileCtrl.baseColor, 1.2) : tactileCtrl.baseColor
            radius: 4
            border.color: Qt.darker(tactileCtrl.baseColor, 1.5)
            border.width: 1

            // Top Plastic/Metal Glare
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 2
                color: "#40FFFFFF"
                radius: 3
                visible: !tactileCtrl.pressed
            }

            // Bottom 3D Shadow Lip
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: tactileCtrl.lipHeight
                color: Qt.darker(tactileCtrl.baseColor, 1.8)
                radius: 4
                visible: !tactileCtrl.pressed
            }
        }

        contentItem: Text {
            text: tactileCtrl.text
            font.bold: true
            font.pixelSize: tactileCtrl.font.pixelSize ? tactileCtrl.font.pixelSize : 14
            color: tactileCtrl.txtColor
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            // Physical push-down effect
            topPadding: tactileCtrl.pressed ? Math.max(tactileCtrl.lipHeight - 1, 1) : 0
        }
    }
}