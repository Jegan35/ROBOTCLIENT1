import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import sampleUI 1.0

Rectangle {
    id: rightPanel
    color: "#1e1e2e" // Dark theme background
    radius: 8

    // --- ACCESS ICONS ---
    IconPaths {
        id: icons
    }

    // --- STATE MANAGEMENT ---
    property string currentTab: "Jog"
    property string jogTab: "Cartesian"

    // Trigger Backend Mode Switch when currentTab changes
    onCurrentTabChanged: {
        console.log("QML: Tab changed to " + currentTab)
        if (currentTab === "Jog") {
            RobotController.setJogMode()
        } else if (currentTab === "Move") {
            RobotController.setMoveMode()
        }
    }

    // --- THEME PROPERTIES ---
    property color primaryColor: "#40C4FF"
    property color textMain: "#FFFFFF"
    property color textSec: "#ffffff"
    property color textSpeed: "#ffffff"
    property color panelBg: "#27273A"
    property color borderColor: "#3B3B50"
    property color inputBg: "#ffffff"
    property string fontFamily: "Segoe UI"

    // --- BUTTON PALETTE ---
    property color btnBlue: "#0288D1"
    property color btnGreen: "#00b341"
    property color btnPurple: "#7B1FA2"
    property color btnSlate: "#455A64"
    property color btnTeal: "#00897B"
    property color btnDark: "#37474F"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 15

        // ============================================================
        // 1. TOP HEADER (Fixed Alignment)
        // ============================================================
        ToolBar {
            id: topBar
            Layout.fillWidth: true
            Layout.preferredHeight: 65
            clip: true

            background: Rectangle {
                color: "#1e1e2e"
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 2
                    color: "#ffffff"
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 20

                // --------------------------------------------------------
                // LEFT GROUP: MENU + STATUS
                // --------------------------------------------------------

                // 1. HAMBURGER MENU (Text on Right)
                ToolButton {
                    id: menuButton
                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 60
                    Layout.alignment: Qt.AlignVCenter
                    onClicked: navDrawer.open()

                    contentItem: RowLayout {
                        anchors.centerIn: parent
                        spacing: 10

                        // Icon Lines Container
                        Column {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 4
                            rotation: navDrawer.position * 90
                            transformOrigin: Item.Center

                            // -----------------------------------------------------
                            Rectangle {
                                width: 18
                                height: 2
                                color: "white"
                                radius: 1
                            }
                            Rectangle {
                                width: 18
                                height: 2
                                color: "white"
                                radius: 1
                            }
                            Rectangle {
                                width: 18
                                height: 2
                                color: "white"
                                radius: 1
                            }
                        }

                        // Text
                        Text {
                            text: "MENU"
                            color: "white"
                            font.pixelSize: 16
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    background: Rectangle {
                        color: menuButton.pressed ? "#3f3f5f" : "transparent"
                    }
                }

                // 2. STATUS INDICATOR
                Rectangle {
                    Layout.preferredHeight: 50
                    Layout.preferredWidth: statusLabel.implicitWidth + 50
                    Layout.alignment: Qt.AlignVCenter
                    color: "#1e1e2e"
                    radius: 4
                    border.color: "#3f3f5f"

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Rectangle {
                            width: 8
                            height: 8
                            radius: 2
                            color: "#00E676"
                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation {
                                    from: 1
                                    to: 0.2
                                    duration: 800
                                }
                                NumberAnimation {
                                    from: 0.2
                                    to: 1
                                    duration: 800
                                }
                            }
                        }

                        Text {
                            id: statusLabel
                            text: currentTab.toUpperCase()
                            color: "white"
                            font.pixelSize: 14
                            font.bold: true
                            font.family: "Monospace"
                        }
                    }
                }

                // --------------------------------------------------------
                // THE SPACER (The "Spring")
                // This invisible item pushes everything after it to the right
                // --------------------------------------------------------
                Item {
                    Layout.fillWidth: true
                }

                // --------------------------------------------------------
                // RIGHT GROUP: CLOCK
                // --------------------------------------------------------

                // Vertical Divider
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 30
                    color: "#3f3f5f"
                    Layout.alignment: Qt.AlignVCenter
                }

                ColumnLayout {
                    spacing: 0
                    Layout.alignment: Qt.AlignVCenter

                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        onTriggered: {
                            var date = new Date()
                            timeText.text = date.toLocaleTimeString(
                                        Qt.locale(), "HH:mm:ss")
                            dateText.text = date.toLocaleDateString(
                                        Qt.locale(), "MMM dd, yyyy")
                        }
                    }

                    Text {
                        id: timeText
                        text: "00:00:00"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                        font.family: "Monospace"
                        Layout.alignment: Qt.AlignRight // Ensures text sticks to right
                    }
                    Text {
                        id: dateText
                        text: "JAN 01, 2026"
                        color: "#90A4AE"
                        font.pixelSize: 11
                        font.bold: true
                        Layout.alignment: Qt.AlignRight // Ensures text sticks to right
                    }
                }
            }
            // ============================================================
            // THE HAMBURGER DRAWER (The Side Menu)
            // ============================================================
            Drawer {
                id: navDrawer
                width: 230
                height: parent.height
                edge: Qt.RightEdge

                background: Rectangle {
                    color: "#1e1e2e"
                    border.color: "#3f3f5f"
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 12

                    Text {
                        text: "MENUS"
                        color: "#ffffff"
                        font.pixelSize: 14
                        font.bold: true
                        Layout.topMargin: 20
                        Layout.bottomMargin: 10
                    }

                    // Define the component locally
                    component StatusButton: Button {
                        id: statusBtnRoot
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1 // Forces all instances to be equal width regardless of text length
                        Layout.preferredHeight: 50
                        property color baseColor: "#546E7A"
                        property color txtColor: "white"
                        property bool isActive: false
                        property string pathData: ""

                        background: Rectangle {
                            id: bgRect
                            radius: 2
                            gradient: Gradient {
                                GradientStop {
                                    position: 0.0
                                    color: statusBtnRoot.pressed ? Qt.darker(
                                                                       statusBtnRoot.baseColor,
                                                                       1.2) : Qt.lighter(
                                                                       statusBtnRoot.baseColor,
                                                                       1.3)
                                }
                                GradientStop {
                                    position: 1.0
                                    color: statusBtnRoot.pressed ? Qt.darker(
                                                                       statusBtnRoot.baseColor,
                                                                       1.4) : statusBtnRoot.baseColor
                                }
                            }
                            border.color: statusBtnRoot.isActive ? "white" : Qt.lighter(
                                                                       statusBtnRoot.baseColor,
                                                                       1.5)
                            border.width: statusBtnRoot.hovered
                                          || statusBtnRoot.isActive ? 2 : 1
                        }

                        contentItem: RowLayout {
                            id: contentLayout
                            spacing: 8
                            anchors.centerIn: parent
                            Shape {
                                visible: statusBtnRoot.pathData !== ""
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                Layout.alignment: Qt.AlignVCenter
                                ShapePath {
                                    strokeWidth: 0
                                    fillColor: statusBtnRoot.txtColor
                                    PathSvg {
                                        path: statusBtnRoot.pathData
                                    }
                                }
                                scale: 18 / 24
                                transformOrigin: Item.Center
                            }
                            Text {
                                text: statusBtnRoot.text
                                color: statusBtnRoot.txtColor
                                font.bold: true
                                font.capitalization: Font.AllUppercase
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                fontSizeMode: Text.Fit
                                minimumPixelSize: 10
                                font.pixelSize: 18
                                style: Text.Outline
                                styleColor: "#80000000"
                            }
                        }
                        onClicked: rightPanel.currentTab = text
                    }

                    // --- BUTTON INSTANCES ---
                    StatusButton {
                        text: "Speed"
                        baseColor: "#546E7A"
                        isActive: currentTab === "Speed"
                        pathData: icons.gauge
                    }

                    // ============================================================
                    // JOG BUTTON WITH POPUP
                    // ============================================================
                    StatusButton {
                        text: "Jog"
                        baseColor: btnBlue
                        isActive: currentTab === "Jog"
                        pathData: icons.robot
                        onClicked: jogPopup.open()

                        Popup {
                            id: jogPopup
                            y: parent.height + 5
                            x: (parent.width - width) / 2
                            width: 220
                            padding: 10
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                            background: Rectangle {
                                color: "#1e1e2e"
                                border.color: "#3f3f5f"
                                radius: 0
                            }

                            contentItem: RowLayout {
                                spacing: 10
                                Button {
                                    text: "CARTESIAN"
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1 // Ensure equal size with neighbor
                                    Layout.preferredHeight: 50
                                    background: Rectangle {
                                        color: "#0091EA"
                                        radius: 0
                                    }
                                    contentItem: Text {
                                        text: parent.text
                                        color: "white"
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        style: Text.Outline
                                        styleColor: "#80000000"
                                        font.pixelSize: 16
                                    }
                                    onClicked: {
                                        currentTab = "Jog"
                                        jogTab = "Cartesian"
                                        RobotController.setJogMode()
                                        jogPopup.close()
                                    }
                                }
                                Button {
                                    text: "JOINTS"
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1 // Ensure equal size with neighbor
                                    Layout.preferredHeight: 50
                                    background: Rectangle {
                                        color: "#607D8B"
                                        radius: 0
                                    }
                                    contentItem: Text {
                                        text: parent.text
                                        color: "white"
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        style: Text.Outline
                                        styleColor: "#80000000"
                                        font.pixelSize: 16
                                    }
                                    onClicked: {
                                        currentTab = "Jog"
                                        jogTab = "Joints"
                                        RobotController.setJogMode()
                                        jogPopup.close()
                                    }
                                }
                            }
                        }
                    }

                    // ============================================================
                    // MOVE BUTTON WITH POPUP
                    // ============================================================
                    StatusButton {
                        text: "Move"
                        baseColor: btnGreen
                        isActive: currentTab === "Move"
                        pathData: icons.target
                        onClicked: movePopup.open()

                        Popup {
                            id: movePopup
                            y: parent.height + 5
                            x: (parent.width - width) / 2
                            width: 220
                            padding: 10
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                            background: Rectangle {
                                color: "#1e1e2e"
                                border.color: "#3f3f5f"
                                radius: 0
                            }

                            contentItem: RowLayout {
                                spacing: 10
                                Button {
                                    text: "CARTESIAN"
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1 // Ensure equal size with neighbor
                                    Layout.preferredHeight: 50
                                    background: Rectangle {
                                        color: "#2E7D32"
                                        radius: 0
                                    }
                                    contentItem: Text {
                                        text: parent.text
                                        color: "white"
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        style: Text.Outline
                                        styleColor: "#80000000"
                                        font.pixelSize: 16
                                    }
                                    onClicked: {
                                        currentTab = "Move"
                                        jogTab = "Cartesian"
                                        RobotController.setMoveMode()
                                        movePopup.close()
                                    }
                                }
                                Button {
                                    text: "JOINTS"
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1 // Ensure equal size with neighbor
                                    Layout.preferredHeight: 50
                                    background: Rectangle {
                                        color: "#607D8B"
                                        radius: 0
                                    }
                                    contentItem: Text {
                                        text: parent.text
                                        color: "white"
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        style: Text.Outline
                                        styleColor: "#80000000"
                                        font.pixelSize: 16
                                    }
                                    onClicked: {
                                        currentTab = "Move"
                                        jogTab = "Joints"
                                        RobotController.setMoveMode()
                                        movePopup.close()
                                    }
                                }
                            }
                        }
                    }

                    StatusButton {
                        text: "Auto"
                        baseColor: "#6A1B9A"
                        isActive: RobotController.isAuto
                        pathData: icons.refresh
                        onClicked: {
                            rightPanel.currentTab = "Auto"
                            RobotController.setAutoMode()
                        }
                    }

                    // MANUAL
                    StatusButton {
                        text: "Manual"
                        baseColor: "#4527A0"
                        isActive: RobotController.isManual
                        pathData: icons.settings
                        onClicked: {
                            rightPanel.currentTab = "Manual"
                            RobotController.setManualMode()
                        }
                    }

                    // REMOTE
                    StatusButton {
                        text: "Remote"
                        baseColor: "#EF6C00"
                        isActive: RobotController.isRemote
                        pathData: icons.network
                        onClicked: {
                            rightPanel.currentTab = "Remote"
                            RobotController.setRemoteMode()
                        }
                    }

                    Item {
                        Layout.fillHeight: true
                    } // Spacer

                    // EMERGENCY STOP
                    StatusButton {
                        text: "Emergency"
                        baseColor: "#C62828"
                        isActive: RobotController.isEmergency
                        pathData: icons.power
                        onClicked: {
                            rightPanel.currentTab = "Emergency"
                            RobotController.toggleEmergencyStop()
                        }
                    }
                }
            }
        }

        // ============================================================
        // 2. CONTENT AREA
        // ============================================================
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 15

            // A. TOP ROW (Height: 40%)
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: rightPanel.height * 0.4
                spacing: 15

                // SECTION 1: SETTINGS (Speed/Frame) (Width: 40%) ---
                PanelCard {
                    Layout.preferredWidth: rightPanel.width * 0.6
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    clip: true
                    color: "transparent"
                    border.width: 0

                    ColumnLayout {
                        visible: currentTab === "Speed"
                        anchors.fill: parent
                        spacing: 0

                        Text {
                            text: "SETTINGS"
                            color: "white"
                            font.bold: true
                            font.pixelSize: 14
                            Layout.bottomMargin: 8
                        }

                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            contentWidth: availableWidth
                            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                            ScrollBar.vertical.policy: ScrollBar.AsNeeded

                            ColumnLayout {
                                width: parent.width
                                spacing: 10

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Text {
                                        text: "MM"
                                        color: textSpeed
                                        font.bold: true
                                        font.pixelSize: 18
                                        Layout.preferredWidth: 60
                                        Layout.alignment: Qt.AlignVCenter
                                    }
                                    CustomComboBox {
                                        model: ["mm", "50", "25", "15", "10", "5", "2", "1", "0.1", "0.01", "0.001"]
                                        Layout.fillWidth: true
                                        onActivated: index => {
                                                         console.log(
                                                             "QML: MM Inc changed to "
                                                             + currentText)
                                                         RobotController.setMmIncrement(
                                                             currentText)
                                                     }
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Text {
                                        text: "MM/S"
                                        color: textSpeed
                                        font.bold: true
                                        font.pixelSize: 18
                                        Layout.preferredWidth: 60
                                    }
                                    CustomTextField {
                                        id: mmSpeedInput
                                        text: "50.0" // Default from shmp[0].speed_ip_da_mm
                                        Layout.fillWidth: true
                                        onTextChanged: RobotController.setMmSpeed(
                                                           text)
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Text {
                                        text: "DEG"
                                        color: textSpeed
                                        font.bold: true
                                        font.pixelSize: 18
                                        Layout.preferredWidth: 60
                                        Layout.alignment: Qt.AlignVCenter
                                    }
                                    CustomComboBox {
                                        model: ["deg", "20", "15", "10", "5", "2", "1", "0.1", "0.01", "0.001", "0.0001"]
                                        Layout.fillWidth: true
                                        onActivated: index => {
                                                         console.log(
                                                             "QML: Deg Inc changed to "
                                                             + currentText)
                                                         RobotController.setDegIncrement(
                                                             currentText)
                                                     }
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Text {
                                        text: "DEG/S"
                                        color: textSpeed
                                        font.bold: true
                                        font.pixelSize: 18
                                        Layout.preferredWidth: 60
                                    }
                                    CustomTextField {
                                        id: degSpeedInput
                                        text: "50.0" // Default from shmp[0].speed_ip_da_deg
                                        Layout.fillWidth: true
                                        onTextChanged: RobotController.setDegSpeed(
                                                           text)
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    Text {
                                        text: "FRAME"
                                        color: textSpeed
                                        font.bold: true
                                        font.pixelSize: 18
                                        Layout.preferredWidth: 60
                                        Layout.alignment: Qt.AlignVCenter
                                    }
                                    CustomComboBox {
                                        model: ["frames", "Base", "Tool", "User"]
                                        Layout.fillWidth: true
                                        onActivated: index => {
                                                         console.log(
                                                             "QML: Frame changed to " + currentText)
                                                         RobotController.setFrame(
                                                             currentText)
                                                     }
                                    }
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    Text {
                                        text: "SPEED"
                                        color: textSpeed
                                        font.bold: true
                                        font.pixelSize: 18
                                        Layout.preferredWidth: 60
                                        Layout.alignment: Qt.AlignVCenter
                                    }

                                    Slider {
                                        id: speedSlider
                                        from: 1
                                        to: 100
                                        value: 50 // Default value
                                        stepSize: 1
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignVCenter

                                        // Custom styling to match your image
                                        background: Rectangle {
                                            x: speedSlider.leftPadding
                                            y: speedSlider.topPadding
                                               + speedSlider.availableHeight / 2 - height / 2
                                            implicitWidth: 200
                                            implicitHeight: 6
                                            width: speedSlider.availableWidth
                                            height: implicitHeight
                                            radius: 3
                                            color: "#bdbebf"

                                            Rectangle {
                                                width: speedSlider.visualPosition * parent.width
                                                height: parent.height
                                                color: "#21beff" // Blue highlight
                                                radius: 3
                                            }
                                        }

                                        handle: Rectangle {
                                            x: speedSlider.leftPadding + speedSlider.visualPosition
                                               * (speedSlider.availableWidth - width)
                                            y: speedSlider.topPadding
                                               + speedSlider.availableHeight / 2 - height / 2
                                            implicitWidth: 20
                                            implicitHeight: 20
                                            radius: 4
                                            color: speedSlider.pressed ? "#f0f0f0" : "#ffffff"
                                            border.color: "#bdbebf"
                                        }

                                        onMoved: {
                                            let val = Math.round(value)
                                            console.log("QML: Global Speed changed to " + val)
                                            RobotController.setGlobalSpeed(val)
                                        }
                                    }

                                    // Value Display Box (Matching your image)
                                    Rectangle {
                                        Layout.preferredWidth: 60
                                        Layout.preferredHeight: 35
                                        color: "white"
                                        border.color: "#3B3B50"
                                        radius: 2

                                        Text {
                                            anchors.centerIn: parent
                                            text: Math.round(speedSlider.value)
                                            color: "black"
                                            font.bold: true
                                            font.pixelSize: 22
                                        }
                                    }
                                }
                                Item {
                                    Layout.fillHeight: true
                                }
                            }
                        }
                    }

                    // *** VIEW B: JOG/MOVE BUTTONS ***
                    Item {
                        id: jogControlPanel
                        anchors.fill: parent

                        // --- INDUSTRIAL THEME PALETTE ---
                        QtObject {
                            id: theme
                            property color bg: "#1e1e2e"           // Dark background
                            property color panelBg: "#2b2b2b"      // Slightly lighter panel
                            property color btnNormal: "#3A3A3A"    // Button unpressed
                            property color btnPressed: "#151515"   // Button pressed (inset look)
                            property color border: "#555555"       // Subtle borders
                            property color textMain: "#E0E0E0"     // Main text
                            property color textGreen: "#00E676"    // Positive motion
                            property color textRed: "#FF5252"      // Negative motion
                            property color accent: "#007ACC"       // Blue highlights
                        }

                        // Background
                        Rectangle {
                            anchors.fill: parent
                            color: theme.bg
                        }

                        // *** MAIN LAYOUT ***
                        ColumnLayout {
                            visible: currentTab === "Jog" || currentTab === "Move"
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 5

                            // ---------------------------------------------------------
                            // MODE 1: CARTESIAN (D-PAD STYLE)
                            // ---------------------------------------------------------
                            RowLayout {
                                visible: jogTab === "Cartesian"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.alignment: Qt.AlignHCenter
                                spacing: 40

                                // Left Pad: Translation (XYZ)
                                CartesianPad {
                                    title: "TRANSLATION"
                                    centerLabel: "XYZ"
                                    upTxt: "Y+"
                                    downTxt: "Y-"
                                    leftTxt: "X-"
                                    rightTxt: "X+"
                                    zUpTxt: "Z+"
                                    zDownTxt: "Z-"
                                }

                                // Separator
                                Rectangle {
                                    Layout.fillHeight: true
                                    Layout.preferredWidth: 2
                                    color: theme.border
                                    Layout.topMargin: 20
                                    Layout.bottomMargin: 20
                                }

                                // Right Pad: Rotation (RPY)
                                CartesianPad {
                                    title: "ROTATION"
                                    centerLabel: "ROT"
                                    upTxt: "Ry+"
                                    downTxt: "Ry-"
                                    leftTxt: "Rx-"
                                    rightTxt: "Rx+"
                                    zUpTxt: "Rz+"
                                    zDownTxt: "Rz-"
                                }
                            }

                            // ---------------------------------------------------------
                            // MODE 2: JOINTS (VERTICAL STACK STYLE)
                            // ---------------------------------------------------------
                            RowLayout {
                                visible: jogTab === "Joints"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.alignment: Qt.AlignHCenter
                                spacing: 30

                                // Group 1: Base & Arm (J1 - J3)
                                ColumnLayout {
                                    spacing: 15
                                    Layout.alignment: Qt.AlignTop

                                    Text {
                                        text: "BASE / ARM"
                                        color: "#888"
                                        font.pixelSize: 12
                                        font.bold: true
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    JointRow { label: "J1"; negTxt: "J1-"; posTxt: "J1+" }
                                    JointRow { label: "J2"; negTxt: "J2-"; posTxt: "J2+" }
                                    JointRow { label: "J3"; negTxt: "J3-"; posTxt: "J3+" }
                                }

                                // Separator
                                Rectangle {
                                    Layout.fillHeight: true
                                    Layout.preferredWidth: 2
                                    color: theme.border
                                    Layout.topMargin: 20
                                    Layout.bottomMargin: 20
                                }

                                // Group 2: Wrist (J4 - J6)
                                ColumnLayout {
                                    spacing: 15
                                    Layout.alignment: Qt.AlignTop

                                    Text {
                                        text: "WRIST"
                                        color: "#888"
                                        font.pixelSize: 12
                                        font.bold: true
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    JointRow { label: "J4"; negTxt: "J4-"; posTxt: "J4+" }
                                    JointRow { label: "J5"; negTxt: "J5-"; posTxt: "J5+" }
                                    JointRow { label: "J6"; negTxt: "J6-"; posTxt: "J6+" }
                                }
                            }
                        }}


                }

                // --- SECTION 2: TOP-RIGHT (Width: 60%) ---
                PanelCard {
                    Layout.preferredWidth: rightPanel.width * 0.4
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 0

                        // 1. Footer Tab Bar
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 30
                            color: "#1e1e2d"

                            RowLayout {
                                anchors.fill: parent
                                spacing: 1
                                Repeater {
                                    model: ["Error Pos", "Ether Cat", "IO Modules"]
                                    Rectangle {
                                        Layout.preferredWidth: 90
                                        Layout.fillHeight: true
                                        color: footerStack.currentIndex
                                               === index ? panelBg : "transparent"
                                        border.color: borderColor
                                        border.width: 1
                                        Rectangle {
                                            visible: footerStack.currentIndex === index
                                            height: 2
                                            width: parent.width
                                            anchors.top: parent.top
                                            color: primaryColor
                                        }
                                        Text {
                                            text: modelData
                                            anchors.centerIn: parent
                                            color: footerStack.currentIndex
                                                   === index ? primaryColor : textSec
                                            font.bold: footerStack.currentIndex === index
                                            font.pixelSize: 13
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: footerStack.currentIndex = index
                                        }
                                    }
                                }
                                Item {
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // 2. Footer Content Area (SCROLLABLE)
                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true

                            // Enable Scrollbars
                            ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                            ScrollBar.vertical.policy: ScrollBar.AsNeeded

                            StackLayout {
                                id: footerStack
                                currentIndex: 0

                                // Ensure the stack grows with content for scrolling
                                width: Math.max(parent.width, implicitWidth)
                                height: Math.max(parent.height, implicitHeight)

                                // --- TAB 1: Error pos ---
                                Rectangle {
                                    color: "#f4f4f4"
                                    // Use implicit size from children to enable scrolling
                                    implicitHeight: errorGrid.implicitHeight + 20
                                    implicitWidth: errorGrid.implicitWidth + 20

                                    GridLayout {
                                        id: errorGrid
                                        anchors.top: parent.top
                                        anchors.left: parent.left
                                        anchors.margins: 10
                                        columns: 7
                                        columnSpacing: 15
                                        rowSpacing: 2

                                        // Column 1: Cartesian Start
                                        ColumnLayout {
                                            ErrorField {
                                                label: "X-S"
                                            }
                                            ErrorField {
                                                label: "Y-S"
                                            }
                                            ErrorField {
                                                label: "Z-S"
                                            }
                                            ErrorField {
                                                label: "a-S"
                                            }
                                            ErrorField {
                                                label: "b-S"
                                            }
                                            ErrorField {
                                                label: "c-S"
                                            }
                                        }

                                        // Column 2: Joint Start
                                        ColumnLayout {
                                            ErrorField {
                                                label: "J1-S"
                                            }
                                            ErrorField {
                                                label: "J2-S"
                                            }
                                            ErrorField {
                                                label: "J3-S"
                                            }
                                            ErrorField {
                                                label: "J4-S"
                                            }
                                            ErrorField {
                                                label: "J5-S"
                                            }
                                            ErrorField {
                                                label: "J6-S"
                                            }
                                        }

                                        // Column 3: Cartesian End
                                        ColumnLayout {
                                            ErrorField {
                                                label: "X-E"
                                            }
                                            ErrorField {
                                                label: "Y-E"
                                            }
                                            ErrorField {
                                                label: "Z-E"
                                            }
                                            ErrorField {
                                                label: "a-E"
                                            }
                                            ErrorField {
                                                label: "b-E"
                                            }
                                            ErrorField {
                                                label: "c-E"
                                            }
                                        }

                                        // Column 4: Joint End
                                        ColumnLayout {
                                            ErrorField {
                                                label: "J1-E"
                                            }
                                            ErrorField {
                                                label: "J2-E"
                                            }
                                            ErrorField {
                                                label: "J3-E"
                                            }
                                            ErrorField {
                                                label: "J4-E"
                                            }
                                            ErrorField {
                                                label: "J5-E"
                                            }
                                            ErrorField {
                                                label: "J6-E"
                                            }
                                        }

                                        // Column 5: Cartesian Error
                                        ColumnLayout {
                                            ErrorField {
                                                label: "X-Er"
                                            }
                                            ErrorField {
                                                label: "Y-Er"
                                            }
                                            ErrorField {
                                                label: "Z-Er"
                                            }
                                            ErrorField {
                                                label: "a-Er"
                                            }
                                            ErrorField {
                                                label: "b-Er"
                                            }
                                            ErrorField {
                                                label: "c-Er"
                                            }
                                        }

                                        // Column 6: Joint Error
                                        ColumnLayout {
                                            ErrorField {
                                                label: "J1-Er"
                                            }
                                            ErrorField {
                                                label: "J2-Er"
                                            }
                                            ErrorField {
                                                label: "J3-Er"
                                            }
                                            ErrorField {
                                                label: "J4-Er"
                                            }
                                            ErrorField {
                                                label: "J5-Er"
                                            }
                                            ErrorField {
                                                label: "J6-Er"
                                            }
                                        }

                                        // Column 7: Special
                                        ColumnLayout {
                                            ErrorField {
                                                label: "Sp In"
                                            }
                                            ErrorField {
                                                label: "fun"
                                            }
                                            ErrorField {
                                                label: "Num"
                                            }
                                            ErrorField {
                                                label: "Dist"
                                            }
                                            ErrorField {
                                                label: "ms"
                                            }
                                            ErrorField {
                                                label: "Trj"
                                            }
                                        }
                                    }
                                }

                                // --- TAB 2: Ether Cat ---
                                Rectangle {
                                    color: "#f4f4f4"
                                    implicitHeight: 250 // Give it some base height
                                    implicitWidth: 400

                                    // Reusable component
                                    component DebugField: RowLayout {
                                        property string lblText: ""
                                        property string valText: "0"
                                        spacing: 8
                                        Text {
                                            text: lblText
                                            font.bold: true
                                            font.pixelSize: 13
                                            color: "#333333"
                                            Layout.preferredWidth: 80
                                        }
                                        TextField {
                                            text: valText
                                            Layout.preferredWidth: 60
                                            Layout.preferredHeight: 24
                                            font.pixelSize: 12
                                            verticalAlignment: TextInput.AlignVCenter
                                            background: Rectangle {
                                                border.color: "#bcbcbc"
                                                border.width: 1
                                                radius: 2
                                            }
                                        }
                                    }

                                    GridLayout {
                                        anchors.fill: parent
                                        anchors.margins: 15
                                        columns: 4
                                        columnSpacing: 25
                                        rowSpacing: 2

                                        ColumnLayout {
                                            spacing: 2
                                            Repeater {
                                                model: 7
                                                DebugField {
                                                    lblText: "state " + (index + 1)
                                                }
                                            }
                                        }
                                        ColumnLayout {
                                            spacing: 2
                                            Repeater {
                                                model: 7
                                                DebugField {
                                                    lblText: "AI_state " + (index + 1)
                                                }
                                            }
                                        }
                                        ColumnLayout {
                                            spacing: 2
                                            Repeater {
                                                model: 7
                                                DebugField {
                                                    lblText: "status " + (index + 1)
                                                }
                                            }
                                        }
                                        ColumnLayout {
                                            spacing: 2
                                            Repeater {
                                                model: 7
                                                DebugField {
                                                    lblText: "et_error " + (index + 1)
                                                }
                                            }
                                        }
                                    }
                                }

                                // --- TAB 3: IO Modules (Styled & Dynamic) ---
                                Rectangle {
                                    id: ioTabRoot
                                    color: "#E0E0E0"

                                    // Calculate height based on content
                                    implicitHeight: ioColumn.implicitHeight + 30
                                    implicitWidth: ioColumn.implicitWidth + 30

                                    // --- 1. COMPONENT: IO CARD (Container) ---
                                    component IOCard: Rectangle {
                                        id: cardRoot
                                        property string title: "MODULE"
                                        property color accentColor: "#2E7D32"
                                        default property alias content: contentArea.data

                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.minimumHeight: 120

                                        color: "white"
                                        radius: 4
                                        border.color: "#D6D6D6"
                                        border.width: 1

                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 0
                                            // Header
                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 38
                                                color: "transparent"
                                                Rectangle {
                                                    width: 4
                                                    height: 20
                                                    color: cardRoot.accentColor
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.left: parent.left
                                                    anchors.leftMargin: 12
                                                    radius: 2
                                                }
                                                Text {
                                                    text: cardRoot.title
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.left: parent.left
                                                    anchors.leftMargin: 24
                                                    font.bold: true
                                                    font.pixelSize: 13
                                                    color: "#444"
                                                    font.capitalization: Font.AllUppercase
                                                }
                                            }
                                            // Separator
                                            Rectangle {
                                                Layout.fillWidth: true
                                                height: 1
                                                color: "#EEEEEE"
                                            }
                                            // Content
                                            Item {
                                                id: contentArea
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                            }
                                        }
                                    }

                                    // --- 2. COMPONENT: LED LAMP ---
                                    component IOLamp: Column {
                                        property string label: "1"
                                        property bool active: false
                                        property color onColor: "#00E676"
                                        spacing: 4

                                        Rectangle {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: 20
                                            height: 12
                                            radius: 2
                                            color: active ? onColor : "#CFD8DC"
                                            border.color: active ? Qt.darker(
                                                                       onColor,
                                                                       1.2) : "#B0BEC5"
                                            border.width: 1
                                            // Gloss
                                            Rectangle {
                                                anchors.top: parent.top
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                width: parent.width - 2
                                                height: parent.height / 2
                                                radius: 1
                                                color: "white"
                                                opacity: 0.35
                                            }
                                        }
                                        Text {
                                            text: label
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: active ? "#000" : "#999"
                                        }
                                    }

                                    // --- 3. COMPONENT: SCALABLE RACK ---
                                    component RackRow: Item {
                                        id: rackContainer
                                        property alias model: rep.model
                                        property color lampColor: "#00E676"
                                        property var valueSource: 0

                                        // Logic: Scale down if the row is wider than the container
                                        property real scaleFactor: (width < rowLayout.implicitWidth) ? (width / rowLayout.implicitWidth) : 1.0

                                        RowLayout {
                                            id: rowLayout
                                            anchors.centerIn: parent
                                            scale: rackContainer.scaleFactor
                                            spacing: 8

                                            Repeater {
                                                id: rep
                                                model: 16
                                                IOLamp {
                                                    label: (index + 1).toString(
                                                               )
                                                    onColor: rackContainer.lampColor
                                                    active: (rackContainer.valueSource
                                                             & (1 << index)) !== 0
                                                }
                                            }
                                        }
                                    }

                                    // --- MAIN IO LAYOUT ---
                                    ColumnLayout {
                                        id: ioColumn
                                        anchors.fill: parent
                                        anchors.margins: 15
                                        spacing: 15

                                        IOCard {
                                            title: "Digital Inputs (DI 1-16)"
                                            accentColor: "#2E7D32"
                                            RackRow {
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                lampColor: "#00C853" // Green
                                                valueSource: RobotController.digitalInputVal
                                            }
                                        }

                                        IOCard {
                                            title: "Digital Outputs (DO 1-16)"
                                            accentColor: "#0288D1"
                                            RackRow {
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                lampColor: "#2962FF" // Blue
                                                valueSource: RobotController.digitalOutputVal
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // B. BOTTOM ROW (Height: 60%) - Placeholder
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: rightPanel.height * 0.6 // Fixed 60% ratio
                spacing: 10

                // --- 1. PANELCARD (Top Table) ---
                PanelCard {
                    Layout.fillWidth: true
                    // FIXED: Use relative calculation from ROOT ID to prevent recursion
                    Layout.preferredHeight: rightPanel.height * 0.6 * 0.40
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 0

                        // 1. Footer Tab Bar (Middle)
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            color: "#1e1e2d"

                            RowLayout {
                                anchors.fill: parent
                                spacing: 1
                                Repeater {
                                    // In your Tab Bar Repeater:
                                    model: ["Programs File", "Encoder Offset", "Settings View", "Data Variable", "Axis Limit", "Mech Settings", "Display Settings"]
                                    Rectangle {
                                        Layout.preferredWidth: 90
                                        Layout.fillHeight: true
                                        color: middleStack.currentIndex
                                               === index ? panelBg : "transparent"
                                        border.color: borderColor
                                        border.width: 1
                                        Rectangle {
                                            visible: middleStack.currentIndex === index
                                            height: 2
                                            width: parent.width
                                            anchors.top: parent.top
                                            color: primaryColor
                                        }
                                        Text {
                                            text: modelData
                                            anchors.centerIn: parent
                                            color: middleStack.currentIndex
                                                   === index ? primaryColor : textSec
                                            font.bold: middleStack.currentIndex === index
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: middleStack.currentIndex = index
                                        }
                                    }
                                }
                                Item {
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // 2. Content Area (Middle)
                        StackLayout {
                            id: middleStack
                            currentIndex: 0
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            // --- TAB 0: Programs File (Fixed Scope Issue) ---
                            Rectangle {
                                id: programsFileTab
                                color: "#eeeeee"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 15

                                    // =========================================================
                                    // TABLE 1: TP POINT DATA (Left - 50% Width)
                                    // =========================================================
                                    Rectangle {
                                        id: leftTableContainer
                                        // 50% Split Logic: Both tables have preferredWidth: 1 and fillWidth: true
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.preferredWidth: 1

                                        color: "white"
                                        border.color: "#bfbfbf"
                                        border.width: 1
                                        clip: true

                                        // Define fixed column widths here so we can calculate total scrolling width
                                        property int colWidthSNo: 50
                                        property int colWidthName: 120
                                        property int colWidthValue: 180
                                        property int colWidthDeg: 180
                                        property int colWidthTool: 70
                                        property int colWidthFrame: 70

                                        // Total width needed for content
                                        property int totalContentWidth: colWidthSNo + colWidthName + colWidthValue + colWidthDeg + colWidthTool + colWidthFrame

                                        // --- HEADER (Synced to ListView Horizontal Scroll) ---
                                        Rectangle {
                                            id: tpHeader
                                            height: 35
                                            width: parent.width
                                            color: "#e0e0e0"
                                            z: 2
                                            border.color: "#a0a0a0"
                                            border.width: 1
                                            clip: true // Important: Clip the header so it doesn't spill out

                                            Row {
                                                height: parent.height
                                                // KEY: Bind x to negative contentX of the ListView to sync scrolling
                                                x: -tpListView.contentX
                                                spacing: 0

                                                Repeater {
                                                    model: ["S.No", "Name", "Value", "Deg", "Tool", "Frame"]
                                                    Rectangle {
                                                        height: parent.height
                                                        // Assign widths based on index
                                                        width: {
                                                            if (index === 0)
                                                                return leftTableContainer.colWidthSNo
                                                            if (index === 1)
                                                                return leftTableContainer.colWidthName
                                                            if (index === 2)
                                                                return leftTableContainer.colWidthValue
                                                            if (index === 3)
                                                                return leftTableContainer.colWidthDeg
                                                            return leftTableContainer.colWidthTool // Tool & Frame
                                                        }
                                                        color: "transparent"
                                                        border.width: 1
                                                        border.color: "#a0a0a0"
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData
                                                            font.bold: true
                                                            font.pixelSize: 15
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        // --- DATA LIST (Horizontal & Vertical Scroll) ---
                                        ListView {
                                            id: tpListView
                                            anchors.top: tpHeader.bottom
                                            anchors.bottom: parent.bottom
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            clip: true

                                            // 1. ENABLE SELECTION TRACKING
                                            focus: true
                                            currentIndex: -1 // Start with no row selected

                                            model: RobotController.tpPointData

                                            // ENABLE 2D SCROLLING
                                            contentWidth: leftTableContainer.totalContentWidth
                                            flickableDirection: Flickable.HorizontalAndVerticalFlick
                                            boundsBehavior: Flickable.StopAtBounds

                                            // Add ScrollBars
                                            ScrollBar.vertical: ScrollBar {
                                                policy: ScrollBar.AlwaysOn
                                            }
                                            ScrollBar.horizontal: ScrollBar {
                                                policy: ScrollBar.AlwaysOn
                                                height: 10
                                            }

                                            delegate: Rectangle {
                                                width: leftTableContainer.totalContentWidth
                                                height: 45

                                                // 2. DYNAMIC COLOR: Blue if selected, otherwise alternating white/grey
                                                color: ListView.isCurrentItem ? "#64b5f6" : (index % 2 === 0 ? "#ffffff" : "#f9f9f9")

                                                border.color: "#e0e0e0"
                                                border.width: 1

                                                // 3. MOUSE AREA TO HANDLE CLICKS
                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        tpListView.currentIndex = index // Updates the ListView's current index
                                                        RobotController.selectTpPoint(
                                                                    index)
                                                        console.log("QML: Selected Row Index:",
                                                                    index)
                                                    }
                                                }

                                                Row {
                                                    anchors.fill: parent
                                                    spacing: 0

                                                    // 1. S.No
                                                    Item {
                                                        width: leftTableContainer.colWidthSNo
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: index + 1
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }
                                                    // 2. Name
                                                    Item {
                                                        width: leftTableContainer.colWidthName
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.name
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }
                                                    // 3. Value
                                                    Item {
                                                        width: leftTableContainer.colWidthValue
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.value
                                                            font.pixelSize: 13
                                                            wrapMode: Text.Wrap
                                                            width: parent.width - 4
                                                            horizontalAlignment: Text.AlignHCenter
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }
                                                    // 4. Deg
                                                    Item {
                                                        width: leftTableContainer.colWidthDeg
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.deg
                                                            font.pixelSize: 13
                                                            width: parent.width - 4
                                                            horizontalAlignment: Text.AlignHCenter
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }
                                                    // 5. Tool
                                                    Item {
                                                        width: leftTableContainer.colWidthTool
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.tool
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }
                                                    // 6. Frame
                                                    Item {
                                                        width: leftTableContainer.colWidthFrame
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.frame
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // =========================================================
                                    // TABLE 2: PROGRAM FILES (Right - 50% Width)
                                    // =========================================================
                                    Rectangle {
                                        id: rightTableContainer
                                        // 50% Split Logic
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.preferredWidth: 1

                                        color: "white"
                                        border.color: "#bfbfbf"
                                        border.width: 1
                                        clip: true

                                        // Fixed widths for Right Table
                                        property int colWidthSmall: 50
                                        property int colWidthMed: 80
                                        // 1 Small Col (S.No) + 11 Medium Cols
                                        property int totalContentWidth: colWidthSmall
                                                                        + (11 * colWidthMed)

                                        // --- HEADER (Synced) ---
                                        Rectangle {
                                            id: progHeader
                                            height: 35
                                            width: parent.width
                                            color: "#e0e0e0"
                                            z: 2
                                            border.color: "#a0a0a0"
                                            border.width: 1
                                            clip: true

                                            Row {
                                                height: parent.height
                                                x: -progListView.contentX // Sync scrolling
                                                spacing: 0

                                                Repeater {
                                                    model: ["S.No", "Inst", "Name", "Value", "Speed", "Deg", "Rad", "Tool", "Frame", "Com", "Dist", "Time"]
                                                    Rectangle {
                                                        height: parent.height
                                                        width: (index === 0) ? rightTableContainer.colWidthSmall : rightTableContainer.colWidthMed
                                                        color: "transparent"
                                                        border.width: 1
                                                        border.color: "#a0a0a0"
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData
                                                            font.bold: true
                                                            font.pixelSize: 15
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        // --- DATA LIST (Horizontal & Vertical Scroll) ---
                                        ListView {
                                            id: progListView
                                            anchors.top: progHeader.bottom
                                            anchors.bottom: parent.bottom
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            clip: true

                                            // 1. ENABLE SELECTION
                                            focus: true
                                            currentIndex: -1 // Start with no selection

                                            // Connect to the new C++ Model
                                            model: RobotController.prProgramData

                                            contentWidth: rightTableContainer.totalContentWidth
                                            flickableDirection: Flickable.HorizontalAndVerticalFlick
                                            boundsBehavior: Flickable.StopAtBounds

                                            // Scrollbars... (Keep existing code)
                                            ScrollBar.vertical: ScrollBar {
                                                policy: ScrollBar.AlwaysOn
                                            }
                                            ScrollBar.horizontal: ScrollBar {
                                                policy: ScrollBar.AlwaysOn
                                                height: 10
                                            }

                                            delegate: Rectangle {
                                                id: progDelegate
                                                width: rightTableContainer.totalContentWidth
                                                height: 45
                                                color: ListView.isCurrentItem ? "#64b5f6" : (index % 2 === 0 ? "#ffffff" : "#f9f9f9")
                                                border.color: "#e0e0e0"
                                                border.width: 1
                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        progListView.currentIndex = index
                                                        RobotController.selectProgramRow(
                                                                    index)
                                                        console.log("QML: Program Table Selected Row:",
                                                                    index)
                                                    }
                                                }

                                                Row {
                                                    anchors.fill: parent
                                                    spacing: 0

                                                    // 1. S.No
                                                    Item {
                                                        width: rightTableContainer.colWidthSmall
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: index + 1
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 2. Inst
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.inst
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 3. Name (TP Name)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.name
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 4. Value (Coordinates or IO state)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.value
                                                            font.pixelSize: 13
                                                            width: parent.width - 4
                                                            elide: Text.ElideRight
                                                            horizontalAlignment: Text.AlignHCenter
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 5. Speed
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.speed
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 6. Deg (Not calculated in parser yet, blank)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: "--"
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 7. Rad (Radius/Zone)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.rad
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 8. Tool
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.tool
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 9. Frame
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.frame
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 10. Com (Comment)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: modelData.comt
                                                            font.pixelSize: 10
                                                            elide: Text.ElideRight
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 11. Dist (Placeholder)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: "--"
                                                        }
                                                        Rectangle {
                                                            width: 1
                                                            height: parent.height
                                                            color: "#e0e0e0"
                                                            anchors.right: parent.right
                                                        }
                                                    }

                                                    // 12. Time (Placeholder)
                                                    Item {
                                                        width: rightTableContainer.colWidthMed
                                                        height: parent.height
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: "--"
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // --- TAB 1: Encoder Offset ---
                            Rectangle {
                                color: "#b0b0b0" // Darker grey background to match the screenshot
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                // Internal helper for this specific tab's style
                                component EncoderField: RowLayout {
                                    property string lbl: ""
                                    property bool isButton: false
                                    spacing: 5

                                    Text {
                                        text: lbl
                                        font.bold: true
                                        font.pixelSize: 13
                                        color: "#000000"
                                        Layout.preferredWidth: 120 // Wider for "Encoder Offset" text
                                    }

                                    TextField {
                                        visible: !isButton
                                        Layout.preferredWidth: 100
                                        Layout.preferredHeight: 28
                                        background: Rectangle {
                                            border.color: "#999"
                                            radius: 2
                                        }
                                    }

                                    // Handles the "J-Zero" column which looks like buttons/labels in a box
                                    Rectangle {
                                        visible: isButton
                                        Layout.preferredWidth: 80
                                        Layout.preferredHeight: 28
                                        color: "#ffffff"
                                        border.color: "#999"
                                        radius: 2
                                        Text {
                                            text: lbl.split("-")[0].trim(
                                                      ) + " - Zero"
                                            anchors.centerIn: parent
                                            font.bold: true
                                            font.pixelSize: 12
                                        }
                                    }
                                }

                                ScrollView {
                                    anchors.fill: parent
                                    anchors.margins: 20
                                    clip: true

                                    GridLayout {
                                        columns: 4 // Pos, Offset, Zero Button, and the final Input column
                                        columnSpacing: 30
                                        rowSpacing: 5

                                        // Column 1: Encoder Pos
                                        ColumnLayout {
                                            spacing: 4
                                            Repeater {
                                                model: 6
                                                EncoderField {
                                                    lbl: "J" + (index + 1) + "-Encoder Pos"
                                                }
                                            }
                                        }

                                        // Column 2: Encoder Offset
                                        ColumnLayout {
                                            spacing: 4
                                            Repeater {
                                                model: 6
                                                EncoderField {
                                                    lbl: "J" + (index + 1) + "-Encoder Offset"
                                                }
                                            }
                                        }

                                        // Column 3: Zero Buttons
                                        ColumnLayout {
                                            spacing: 4
                                            Repeater {
                                                model: 6
                                                EncoderField {
                                                    lbl: "J" + (index + 1)
                                                    isButton: true
                                                }
                                            }
                                        }

                                        // Column 4: Final Value Inputs
                                        ColumnLayout {
                                            spacing: 4
                                            Repeater {
                                                model: 6
                                                TextField {
                                                    Layout.preferredWidth: 100
                                                    Layout.preferredHeight: 28
                                                    background: Rectangle {
                                                        border.color: "#999"
                                                        radius: 2
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // --- TAB 2: Settings View ---
                            Rectangle {
                                color: "#f5f5f5"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                // Internal helper for the labeled percentage fields
                                component SettingField: RowLayout {
                                    property string lbl: ""
                                    property string val: "0"
                                    property bool highlighted: false
                                    spacing: 10

                                    Text {
                                        text: lbl
                                        font.bold: true
                                        font.pixelSize: 13
                                        color: "#333333"
                                        horizontalAlignment: Text.AlignRight
                                        Layout.preferredWidth: 80 // Slightly reduced to fit two columns
                                    }

                                    TextField {
                                        text: val
                                        Layout.preferredWidth: 70
                                        Layout.preferredHeight: 28
                                        font.pixelSize: 14
                                        font.bold: true
                                        selectByMouse: true
                                        background: Rectangle {
                                            color: highlighted ? "#00ff00" : "white"
                                            border.color: "#999999"
                                            border.width: 1
                                        }
                                    }
                                }

                                // Main Container
                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 30

                                    // Row containing the two columns
                                    RowLayout {
                                        spacing: 50 // Space between the left and right groups

                                        // Left Column (First 3)
                                        ColumnLayout {
                                            spacing: 8
                                            SettingField {
                                                lbl: "Ace_tm %"
                                                val: "50"
                                                highlighted: true
                                            }
                                            SettingField {
                                                lbl: "Dec_tm %"
                                                val: "50"
                                            }
                                            SettingField {
                                                lbl: "Ace sp %"
                                                val: "100"
                                            }
                                        }

                                        // Right Column (Last 3)
                                        ColumnLayout {
                                            spacing: 8
                                            SettingField {
                                                lbl: "Dec sp %"
                                                val: "100"
                                            }
                                            SettingField {
                                                lbl: "Init_vel %"
                                                val: "0"
                                            }
                                            SettingField {
                                                lbl: "end_vel %"
                                                val: "0"
                                            }
                                        }
                                    }

                                    // Action Button centered under the columns
                                    Button {
                                        text: "Ok"
                                        Layout.alignment: Qt.AlignHCenter
                                        Layout.preferredWidth: 120
                                        Layout.preferredHeight: 40

                                        contentItem: Text {
                                            text: parent.text
                                            font.bold: true
                                            font.pixelSize: 16
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }

                                        background: Rectangle {
                                            color: parent.pressed ? "#d0d0d0" : "#efefef"
                                            border.color: "#999999"
                                            border.width: 1
                                            radius: 4
                                        }
                                    }
                                }
                            }

                            // --- TAB 3: Data Variables---
                            Rectangle {
                                color: "#f8f8f8"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                RowLayout {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.margins: 20
                                    spacing: 40

                                    // Output Section
                                    ColumnLayout {
                                        spacing: 10
                                        Text {
                                            text: "Output"
                                            font.pixelSize: 14
                                        }
                                        RowLayout {
                                            ComboBox {
                                                model: ["Vr_1", "Vr_2", "Vr_3"]
                                                Layout.preferredWidth: 80
                                            }
                                            TextField {
                                                text: "0"
                                                Layout.preferredWidth: 60
                                                background: Rectangle {
                                                    border.color: "#ccc"
                                                    border.width: 1
                                                }
                                            }
                                        }
                                    }

                                    // Input Section
                                    ColumnLayout {
                                        spacing: 10
                                        Text {
                                            text: "Input"
                                            font.pixelSize: 14
                                        }
                                        RowLayout {
                                            ComboBox {
                                                model: ["Vr_1", "Vr_2", "Vr_3"]
                                                Layout.preferredWidth: 80
                                            }
                                            TextField {
                                                text: ""
                                                Layout.preferredWidth: 60
                                                background: Rectangle {
                                                    border.color: "#ccc"
                                                    border.width: 1
                                                }
                                            }
                                        }
                                    }

                                    // Inst Number Section
                                    RowLayout {
                                        Layout.alignment: Qt.AlignBottom
                                        spacing: 10
                                        Text {
                                            text: "Inst Number"
                                            font.pixelSize: 14
                                        }
                                        TextField {
                                            text: ""
                                            Layout.preferredWidth: 80
                                            background: Rectangle {
                                                border.color: "#ccc"
                                                border.width: 1
                                            }
                                        }
                                    }
                                }
                            }

                            // --- TAB 4 :Axis Limit ---
                            Rectangle {
                                color: "#bcbcbc"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 15

                                    // --- ROW 1: Outputs, Analogs, and Status Combos ---
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 10

                                        // 1. Digital Out
                                        Text {
                                            text: "Digital Out"
                                            font.bold: true
                                            font.pixelSize: 12
                                            Layout.alignment: Qt.AlignVCenter
                                        }
                                        TextField {
                                            Layout.preferredWidth: 60
                                            Layout.preferredHeight: 25
                                            font.pixelSize: 12
                                            verticalAlignment: Text.AlignVCenter
                                            background: Rectangle {
                                                color: "white"
                                                radius: 2
                                                border.color: "#999"
                                            }
                                        }

                                        // 2. Analog 1
                                        Text {
                                            text: "Analog 1"
                                            font.bold: true
                                            font.pixelSize: 12
                                            Layout.alignment: Qt.AlignVCenter
                                        }
                                        TextField {
                                            Layout.preferredWidth: 60
                                            Layout.preferredHeight: 25
                                            font.pixelSize: 12
                                            verticalAlignment: Text.AlignVCenter
                                            background: Rectangle {
                                                color: "white"
                                                radius: 2
                                                border.color: "#999"
                                            }
                                        }

                                        // 3. Analog 2
                                        Text {
                                            text: "Analog 2"
                                            font.bold: true
                                            font.pixelSize: 12
                                            Layout.alignment: Qt.AlignVCenter
                                        }
                                        TextField {
                                            Layout.preferredWidth: 60
                                            Layout.preferredHeight: 25
                                            font.pixelSize: 12
                                            verticalAlignment: Text.AlignVCenter
                                            background: Rectangle {
                                                color: "white"
                                                radius: 2
                                                border.color: "#999"
                                            }
                                        }

                                        // Spacer
                                        Item {
                                            Layout.fillWidth: true
                                        }

                                        // --- RIGHT SIDE: Status Combos ---
                                        RowLayout {
                                            spacing: 4
                                            Layout.alignment: Qt.AlignVCenter

                                            // 1. DI Number Selection
                                            CompactComboBox {
                                                Layout.preferredWidth: 60
                                                model: ["DI", "DI-1", "DI-2", "DI-3", "DI-4", "DI-5", "DI-6", "DI-7", "DI-8", "DI-9", "DI-10", "DI-11", "DI-12", "DI-13", "DI-14", "DI-15", "DI-16"]

                                                // CALL BACKEND HERE
                                                onActivated: RobotController.setSimDiNumber(
                                                                 currentText)
                                            }

                                            // 2. DI State Selection
                                            CompactComboBox {
                                                Layout.preferredWidth: 70
                                                model: ["State", "High", "Low"]

                                                // CALL BACKEND HERE
                                                onActivated: RobotController.setSimDiState(
                                                                 currentText)
                                            }

                                            // 3. DO Number Selection
                                            CompactComboBox {
                                                Layout.preferredWidth: 60
                                                model: ["DO", "DO-1", "DO-2", "DO-3", "DO-4", "DO-5", "DO-6", "DO-7", "DO-8", "DO-9", "DO-10", "DO-11", "DO-12", "DO-13", "DO-14", "DO-15", "DO-16"]

                                                // CALL BACKEND HERE
                                                onActivated: RobotController.setSimDoNumber(
                                                                 currentText)
                                            }

                                            // 4. DO State Selection
                                            CompactComboBox {
                                                Layout.preferredWidth: 70
                                                model: ["State", "High", "Low"]

                                                // CALL BACKEND HERE
                                                onActivated: RobotController.setSimDoState(
                                                                 currentText)
                                            }

                                            // Remote Buttons
                                            Repeater {
                                                model: ["rem_h", "rem_l"]
                                                Button {
                                                    text: modelData
                                                    Layout.preferredWidth: 50
                                                    Layout.preferredHeight: 25
                                                    Layout.alignment: Qt.AlignVCenter
                                                    font.pixelSize: 10
                                                    background: Rectangle {
                                                        color: parent.pressed ? "#ddd" : "#eee"
                                                        border.color: "#999"
                                                        radius: 2
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // --- ROW 2: Digital Input Buttons ---
                                    RowLayout {
                                        spacing: 10
                                        Layout.alignment: Qt.AlignVCenter

                                        Text {
                                            text: "Digital Input"
                                            font.bold: true
                                            font.pixelSize: 12
                                            Layout.preferredWidth: 80
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        Repeater {
                                            model: ["High_1", "low_1", "High_2", "low_2", "test_1"]
                                            Button {
                                                text: modelData
                                                Layout.preferredWidth: 80
                                                Layout.preferredHeight: 30
                                                Layout.alignment: Qt.AlignVCenter
                                                font.pixelSize: 12
                                                background: Rectangle {
                                                    color: parent.down ? "#e0e0e0" : "white"
                                                    border.color: "#999"
                                                    radius: 2
                                                }
                                            }
                                        }

                                        Item {
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }

                            // --- TAB 5: Mech Setting (Fixed Version) ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 15

                                    // 1. Labels
                                    ColumnLayout {
                                        Layout.alignment: Qt.AlignTop
                                        spacing: 5
                                        Text {
                                            text: "Dh-nal"
                                            font.bold: true
                                            font.pixelSize: 16
                                        }
                                        Repeater {
                                            model: ["l1 l+-7", "l3 l+:8", "l4 l+:8", "l6 l+:5", "l7 l5", "l5 <"]
                                            Text {
                                                text: modelData
                                                font.pixelSize: 14
                                                Layout.preferredHeight: 25
                                            }
                                        }
                                    }

                                    // 2. Data Columns
                                    Repeater {
                                        id: columnRepeater
                                        model: [{
                                                "title": "Encod",
                                                "w": 70
                                            }, {
                                                "title": "Gear R",
                                                "w": 70
                                            }, {
                                                "title": "couple",
                                                "w": 70
                                            }, {
                                                "title": "joint min",
                                                "w": 85
                                            }, {
                                                "title": "joint max",
                                                "w": 85
                                            }]

                                        delegate: ColumnLayout {
                                            Layout.alignment: Qt.AlignTop
                                            spacing: 2

                                            // Use 'modelData' from the 'delegate' scope safely
                                            readonly property real colWidth: modelData.w

                                            Rectangle {
                                                Layout.preferredWidth: colWidth
                                                Layout.preferredHeight: 25
                                                color: "transparent"
                                                border.color: "black"
                                                Text {
                                                    text: modelData.title
                                                    anchors.centerIn: parent
                                                    font.bold: true
                                                }
                                            }

                                            Repeater {
                                                model: 6
                                                TextField {
                                                    // We use the property 'colWidth' from the parent ColumnLayout
                                                    // to avoid 'undefined' errors from nested modelData
                                                    Layout.preferredWidth: colWidth
                                                    Layout.preferredHeight: 25
                                                    background: Rectangle {
                                                        border.color: "#999"
                                                        border.width: 1
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // ... (Rest of your buttons)
                                }
                            }

                            // --- TAB: View Selection ---
                            Rectangle {
                                color: "#efebe7" // Light industrial beige-grey
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                ColumnLayout {
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.margins: 20
                                    spacing: 0 // Buttons are stacked without gaps like the image

                                    Repeater {
                                        model: ["Front", "Back", "Left", "Right", "Top", "Bottom", "Default"]

                                        Button {
                                            id: viewButton
                                            text: modelData
                                            Layout.preferredWidth: 100
                                            Layout.preferredHeight: 30

                                            // Custom styling to match the sharp, stacked look
                                            background: Rectangle {
                                                color: viewButton.pressed ? "#d0d0d0" : "#ffffff"
                                                border.color: "#999999"
                                                border.width: 1
                                                // Only apply rounded corners to the very top and bottom buttons
                                                radius: (index === 0) ? 4 : (index === 6) ? 4 : 0
                                            }

                                            contentItem: Text {
                                                text: viewButton.text
                                                font.bold: true
                                                font.pixelSize: 14
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                                color: "#000000"
                                            }

                                            onClicked: {
                                                console.log("View switched to: " + modelData)
                                                // Add your camera logic here
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // --- 2. MIDDLE ACTION BUTTONS (2 Rows x 7 Columns) ---
                GridLayout {
                    Layout.fillWidth: true
                    // FIXED: Use relative calculation from ROOT ID to prevent recursion
                    Layout.preferredHeight: rightPanel.height * 0.6 * 0.15
                    columns: 7
                    rowSpacing: 8
                    columnSpacing: 8
                    uniformCellWidths: true

                    // --- ROW 1 ---
                    // 1. Inst (Blue)
                    ActionBtn {
                        text: "Inst"
                        baseColor: btnPurple
                        pathData: icons.document
                        onClicked: instPopup.open()
                        Popup {
                            id: instPopup
                            y: parent.height + 5
                            x: 0
                            width: 150
                            padding: 5
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                            background: Rectangle {
                                color: panelBg
                                border.color: borderColor
                                radius: 6
                            }
                            contentItem: ColumnLayout {
                                spacing: 5
                                ActionBtn {
                                    text: "Insert Inst"
                                    baseColor: btnPurple
                                    pathData: icons.document
                                    Layout.preferredHeight: 35

                                    onClicked: {
                                        console.log("QML: Clicking Insert Inst")

                                        // 1. Call Backend
                                        RobotController.insertProgramInstruction()

                                        // 2. Close Popup
                                        instPopup.close()
                                    }
                                }
                                ActionBtn {
                                    text: "Modify Inst"
                                    baseColor: btnPurple
                                    pathData: icons.document
                                    Layout.preferredHeight: 35
                                    onClicked: {
                                        console.log("Modify Inst")
                                        instPopup.close()
                                    }
                                }
                                ActionBtn {
                                    text: "Delete Inst"
                                    baseColor: "#FF5252"
                                    pathData: icons.exit
                                    Layout.preferredHeight: 35

                                    onClicked: {
                                        console.log("QML: Delete Inst Clicked")

                                        // 1. Call Backend
                                        RobotController.deleteProgramInstruction()

                                        // 2. Close Popup
                                        instPopup.close()
                                    }
                                }
                            }
                        }
                    }
                    // 2. Run Inst (Green) -> Now calls runProgram()
                    ActionBtn {
                        text: "Run Inst"
                        baseColor: btnGreen
                        pathData: icons.play
                        onClicked: {
                            console.log("QML: Run Inst Clicked")
                            RobotController.runProgram()
                        }
                    }
                    // 3. TP (Purple)
                    ActionBtn {
                        text: "TP"
                        baseColor: "#9C27B0" // btnPurple
                        pathData: icons.target // Assuming icons object exists
                        onClicked: tpPopup.open()

                        Popup {
                            id: tpPopup
                            y: parent.height + 5
                            x: 0
                            width: 150
                            padding: 5
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                            background: Rectangle {
                                color: "#1E1E1E" // panelBg
                                border.color: "#444" // borderColor
                                radius: 6
                            }

                            contentItem: ColumnLayout {
                                spacing: 5

                                // INSERT POINT
                                ActionBtn {
                                    text: "Insert TP"
                                    baseColor: "#9C27B0" // btnPurple
                                    pathData: icons.target
                                    Layout.preferredHeight: 35
                                    Layout.fillWidth: true

                                    onClicked: {
                                        console.log("QML: Insert TP Clicked")
                                        RobotController.insertTpPoint(
                                                    ) // Call C++
                                        tpPopup.close()
                                    }
                                }

                                // DELETE POINT
                                ActionBtn {
                                    text: "Delete TP"
                                    baseColor: "#FF5252"
                                    pathData: icons.exit
                                    Layout.preferredHeight: 35
                                    Layout.fillWidth: true

                                    onClicked: {
                                        // Check if a row is actually selected
                                        if (tpListView.currentIndex >= 0) {
                                            console.log("Deleting Index:",
                                                        tpListView.currentIndex)

                                            // Pass the index to C++
                                            RobotController.deleteTpPoint(
                                                        tpListView.currentIndex)

                                            tpPopup.close()
                                        } else {
                                            console.log("No row selected!")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    // 4. Run TP (Green) -> Now calls runTpPoint()
                    ActionBtn {
                        text: "Run TP"
                        baseColor: btnGreen
                        pathData: icons.play
                        onClicked: {
                            console.log("QML: Run TP Clicked")
                            RobotController.runTpPoint()
                        }
                    }
                    // 5. TP Mode (Purple)
                    ActionBtn {
                        text: "TP Mode"
                        baseColor: btnPurple
                        pathData: icons.settings
                        onClicked: tpMode.open()
                        Popup {
                            id: tpMode
                            y: parent.height + 5
                            x: 0
                            width: 150
                            padding: 5
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                            background: Rectangle {
                                color: panelBg
                                border.color: borderColor
                                radius: 6
                            }
                            contentItem: ColumnLayout {
                                spacing: 5
                                // MOV J Option
                                ActionBtn {
                                    text: "MOVJ" // Changed space to match legacy string check "MOVJ"
                                    baseColor: btnPurple
                                    Layout.preferredHeight: 35
                                    onClicked: {
                                        RobotController.setTpRunMode("MOVJ")
                                        tpMode.close()
                                    }
                                }

                                // MOV L Option
                                ActionBtn {
                                    text: "MOVL"
                                    baseColor: btnPurple
                                    Layout.preferredHeight: 35
                                    onClicked: {
                                        RobotController.setTpRunMode("MOVL")
                                        tpMode.close()
                                    }
                                }

                                // Optional: "Tp" or Default Mode if needed
                                // ActionBtn {
                                //     text: "Tp Default"
                                //     baseColor: btnPurple
                                //     Layout.preferredHeight: 35
                                //     onClicked: {
                                //         RobotController.setTpRunMode("Tp")
                                //         tpMode.close()
                                //     }
                                // }
                            }
                        }
                    }
                    // 6. Op Pg Label (Slate)
                    ActionBtn {
                        text: "Op Pg"
                        baseColor: btnSlate
                        pathData: icons.page
                    }
                    // 7. Input
                    GridInput {
                        placeholderText: "0"
                    }

                    // --- ROW 2 ---
                    // 1. Ip Pg (Slate)
                    ActionBtn {
                        text: "Ip Pg"
                        baseColor: btnSlate
                        pathData: icons.page
                    }
                    // 2. Input
                    GridInput {
                        placeholderText: "0"
                    }
                    // 3. Tnp (Slate) - Trigger button for the input
                    ActionBtn {
                        text: "Tnp"
                        baseColor: btnSlate // btnSlate
                        pathData: icons.tag

                        onClicked: {
                            // Send the text currently in the input field to C++
                            RobotController.setTpPointName(tnpInput.text)
                            // Optional: Clear input after sending
                            // tnpInput.text = ""
                        }
                    }

                    //*/ 4. Input Field
                    GridInput {
                        id: tnpInput
                        placeholderText: "0"
                        readOnly: true
                        onAccepted: {
                            RobotController.setTpPointName(text)
                            focus = false
                        }

                        // --- KEYPAD TRIGGER ---
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.IBeamCursor
                            onClicked: {
                                tnpInput.forceActiveFocus()
                                // Calling the global function defined in your ApplicationWindow
                                appWindow.showKeypad(tnpInput)
                            }
                        }
                    }
                    // Inside your Middle Action Buttons GridLayout

                    // --- ROW 2 (Continued) ---

                    // 5. Com (Slate) - Trigger Button
                    ActionBtn {
                        text: "Com"
                        baseColor: btnSlate
                        pathData: icons.network

                        onClicked: {
                            console.log("QML: Sending Comment: " + comInput.text)
                            RobotController.setProgramComment(comInput.text)

                            // Legacy behavior: Clear input after sending
                            //comInput.text = ""
                        }
                    }

                    // 6. The Input Field
                    GridInput {
                        id: comInput
                        placeholderText: "0"
                        readOnly: true // Follows Tnp/Speed pattern

                        // When Keypad "Enter" is pressed
                        onAccepted: {
                            RobotController.setProgramComment(text)
                            text = "" // Clear after sending
                            focus = false
                        }

                        // Trigger Keypad
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.IBeamCursor
                            onClicked: {
                                comInput.forceActiveFocus()
                                appWindow.showKeypad(comInput)
                            }
                        }
                    }
                    // 7. Calc Traj (Teal)
                    ActionBtn {
                        text: "Calc Traj"
                        baseColor: btnTeal
                        pathData: icons.calculator
                        onClicked: console.log("Calc Trajectory")
                    }
                }

                // --- 3. PANELCARD (Bottom Table) ---
                PanelCard {
                    Layout.fillWidth: true
                    // FIXED: Use relative calculation from ROOT ID to prevent recursion
                    Layout.preferredHeight: rightPanel.height * 0.6 * 0.27
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 0

                        // 1. Footer Tab Bar
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            color: "#1e1e2d"

                            RowLayout {
                                anchors.fill: parent
                                spacing: 1
                                Repeater {
                                    model: ["Inst", "Debug", "Jog Deg"]
                                    Rectangle {
                                        Layout.preferredWidth: 90
                                        Layout.fillHeight: true
                                        color: bottomStack.currentIndex
                                               === index ? panelBg : "transparent"
                                        border.color: borderColor
                                        border.width: 1
                                        Rectangle {
                                            visible: bottomStack.currentIndex === index
                                            height: 2
                                            width: parent.width
                                            anchors.top: parent.top
                                            color: primaryColor
                                        }
                                        Text {
                                            text: modelData
                                            anchors.centerIn: parent
                                            color: bottomStack.currentIndex
                                                   === index ? primaryColor : textSec
                                            font.bold: bottomStack.currentIndex === index
                                            font.pixelSize: 13
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: bottomStack.currentIndex = index
                                        }
                                    }
                                }
                                Item {
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        // 2. Content
                        StackLayout {
                            id: bottomStack
                            currentIndex: 0
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            // Tab 1
                            // Tab 1
                            Rectangle {
                                color: "#F5F5F5"

                                ScrollView {
                                    id: tableScrollView
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    clip: true

                                    // 1. Tell ScrollView how wide the content actually is
                                    contentWidth: layoutContent.implicitWidth
                                    contentHeight: parent.height // Lock vertical height

                                    // 2. ScrollBar Settings
                                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOn
                                    ScrollBar.vertical.policy: ScrollBar.AlwaysOff

                                    ColumnLayout {
                                        id: layoutContent

                                        // 3. Size Logic:
                                        // - Height fills the parent
                                        // - Width is at LEAST the scrollview width (to fill background),
                                        //   but grows larger if columns need it.
                                        height: parent.height
                                        width: Math.max(tableScrollView.width,
                                                        implicitWidth)

                                        spacing: 0

                                        // --- HEADER ROW ---
                                        RowLayout {
                                            spacing: 0
                                            // These 'w' values act as Minimum Widths now
                                            FooterCell {
                                                txt: "S.No"
                                                w: 80
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Inst"
                                                w: 120
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Name"
                                                w: 220
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Value 1"
                                                w: 220
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Deg 1"
                                                w: 220
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Name"
                                                w: 100
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Value 2"
                                                w: 100
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Deg 2"
                                                w: 80
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Speed"
                                                w: 80
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Radius"
                                                w: 100
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Frame"
                                                w: 100
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Tool"
                                                w: 80
                                                header: true
                                            }
                                            FooterCell {
                                                txt: "Comment"
                                                w: 150
                                                header: true
                                            }
                                        }

                                        // --- DATA ROW ---
                                        Repeater {
                                            model: 1
                                            RowLayout {
                                                spacing: 0
                                                FooterCell {
                                                    txt: (index + 1).toString()
                                                    w: 80
                                                }
                                                FooterCell {
                                                    txt: RobotController.currentInstructionString
                                                    w: 120
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingName1
                                                    w: 220
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingValue1
                                                    w: 220
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingDeg1
                                                    w: 220
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingName2
                                                    w: 100
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingValue2
                                                    w: 100
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingDeg2
                                                    w: 80
                                                }
                                                FooterCell {
                                                    txt: RobotController.stagingSpeed
                                                    w: 80
                                                }

                                                // Empty Placeholders
                                                FooterCell {
                                                    txt: ""
                                                    w: 100
                                                }
                                                FooterCell {
                                                    txt: ""
                                                    w: 100
                                                }
                                                FooterCell {
                                                    txt: ""
                                                    w: 80
                                                }

                                                FooterCell {
                                                    txt: RobotController.stagingComment
                                                    w: 150
                                                }
                                            }
                                        }

                                        // Pusher to keep rows at top
                                        Item {
                                            Layout.fillHeight: true
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }

                            // --- UPDATED CELL COMPONENT ---
                            Rectangle {
                                color: "transparent"
                                Text {
                                    text: "Debug View"
                                    color: textSec
                                    anchors.centerIn: parent
                                }
                            }
                            Rectangle {
                                color: "transparent"
                                Text {
                                    text: "Jog Degrees View"
                                    color: textSec
                                    anchors.centerIn: parent
                                }
                            }
                        }
                    }
                }

                // --- 4. BOTTOM GRID (11 Columns - Matching Image) ---
                GridLayout {
                    Layout.fillWidth: true
                    // FIXED: Use relative calculation from ROOT ID to prevent recursion
                    Layout.preferredHeight: rightPanel.height * 0.6 * 0.15
                    columns: 11
                    rowSpacing: 6
                    columnSpacing: 4
                    uniformCellWidths: true

                    CustomComboBox {
                        model: ["MOVJ", "MOVL", "MOVC"]
                        Layout.fillWidth: true

                        // Connect the selection to the C++ Backend
                        onActivated: index => {
                                         // 'currentText' holds "MOVJ", "MOVL", or "MOVC"
                                         RobotController.setInstructionType(
                                             currentText)
                                     }

                        // Optional: If you want it to trigger immediately on load or change
                        // onCurrentTextChanged: {
                        //     if(currentText !== "") backend.setInstructionType(currentText)
                        // }
                    }
                    CustomComboBox {
                        model: ["Di-1", "Di-1", "Di-1", "Di-1", "Di-1", "Di-1"]
                        Layout.fillWidth: true
                    }
                    CustomComboBox {
                        model: ["Di-2", "Di-2", "Di-2", "Di-2", "Di-2", "Di-2"]
                        Layout.fillWidth: true
                    }
                    ActionBtn {
                        text: "H/L"
                        baseColor: btnSlate
                        pathData: icons.switchIcon
                    }
                    CustomComboBox {
                        model: ["Dig", "Dig", "Dig", "Dig", "Dig", "Dig", "Dig"]
                        Layout.fillWidth: true
                    }
                    ActionBtn {
                        text: "delay"
                        baseColor: btnSlate
                        pathData: icons.clock
                    }
                    GridInput {
                        placeholderText: "0"
                    }
                    ActionBtn {
                        text: "go to"
                        baseColor: btnSlate
                        pathData: icons.arrow
                    }
                    GridInput {
                        placeholderText: "0"
                    }
                    ActionBtn {
                        text: "loop"
                        baseColor: btnSlate
                        pathData: icons.loop
                    }
                    GridInput {
                        placeholderText: "0"
                    }

                    // Inside your Middle Action Buttons GridLayout

                    // Inside your GridLayout (Middle Action Buttons)

                    // --- ROW 2 ---

                    // 1. The Trigger Button
                    ActionBtn {
                        text: "mm/s"
                        baseColor: btnSlate
                        pathData: icons.gauge

                        // LOGIC: Send the input text to C++ when button is clicked
                        onClicked: {
                            console.log("QML: Sending Speed: " + speedInput.text)
                            RobotController.setProgramSpeed(speedInput.text)
                        }
                    }

                    // 2. The Input Field
                    GridInput {
                        id: speedInput
                        placeholderText: "0"

                        // Bind to backend so it shows current value
                        text: RobotController.stagingSpeed

                        // MATCHING TNP REFERENCE: Read only + MouseArea
                        readOnly: true

                        onAccepted: {
                            RobotController.setProgramSpeed(text)
                            focus = false
                        }

                        // Trigger Keypad on Click
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.IBeamCursor
                            onClicked: {
                                speedInput.forceActiveFocus()
                                appWindow.showKeypad(speedInput)
                            }
                        }
                    }
                    ActionBtn {
                        text: "Radius"
                        baseColor: btnSlate
                        pathData: icons.gauge
                    }
                    GridInput {
                        placeholderText: "0"
                    }
                    CustomComboBox {
                        model: ["Vr_1", "Vr_1", "Vr_1", "Vr_1", "Vr_1", "Vr_1", "Vr_1"]
                        Layout.fillWidth: true
                    }
                    GridInput {
                        placeholderText: "0"
                    }
                    CustomComboBox {
                        model: ["Vr_2", "Vr_2", "Vr_2", "Vr_2", "Vr_2", "Vr_2", "Vr_2"]
                        Layout.fillWidth: true
                    }
                    ActionBtn {
                        text: "AN ip"
                        baseColor: btnSlate
                        pathData: icons.network
                    }
                    GridInput {
                        placeholderText: "0"
                    }
                    ActionBtn {
                        text: "AN op"
                        baseColor: btnSlate
                        pathData: icons.network
                    }
                    GridInput {
                        placeholderText: "0"
                    }
                }
            }
        }
    }

    // --- HELPER COMPONENTS ---
    component PanelCard: Rectangle {
        color: panelBg
        radius: 8
        border.color: borderColor
        border.width: 1
    }

    component CustomComboBox: ComboBox {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 35
        model: ["Option"]
        delegate: ItemDelegate {
            width: parent.width
            contentItem: Text {
                text: modelData
                color: "black"
                font.pixelSize: 20
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: highlighted ? "#40C4FF" : "#ffffff"
            }
        }
        background: Rectangle {
            color: "#ffffff"
            border.color: "#3B3B50"
            radius: 2
        }
        contentItem: Text {
            text: parent.displayText
            color: "black"
            verticalAlignment: Text.AlignVCenter
            leftPadding: 8
            font.pixelSize: 20
            elide: Text.ElideRight
        }
    }

    component CustomTextField: TextField {
        id: customFieldRoot
        Layout.preferredHeight: 30
        background: Rectangle {
            color: "#ffffff"
            border.color: "#3B3B50"
            radius: 2
        }
        color: "black"
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 18
        leftPadding: 10
        readOnly: true
        MouseArea {
            anchors.fill: parent
            onClicked: appWindow.showKeypad(customFieldRoot)
        }
    }

    component FooterCell: Rectangle {
        property string txt: ""
        property int w: 100
        property bool header: false

        // SIZE LOGIC
        implicitWidth: w
        implicitHeight: 50

        Layout.fillWidth: true
        Layout.minimumWidth: w // CRITICAL: Prevents shrinking, forces scroll
        Layout.preferredWidth: w
        Layout.preferredHeight: 50

        // STYLING
        color: header ? "#E0E0E0" : "#FFFFFF"
        border.color: "#BDBDBD"
        border.width: 1

        Text {
            text: parent.txt
            anchors.centerIn: parent
            color: "#000000"
            font.bold: parent.header
            font.pixelSize: 15
            elide: Text.ElideRight
        }
    }

    // *** ACTION BUTTON ***
    // FIXED: Added ID 'btnRoot' to resolve ReferenceError/TypeError
    component ActionBtn: Button {
        id: btnRoot
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 35
        property color baseColor: primaryColor // Default to Primary Blue
        property string pathData: "" // Path data for icon

        background: Rectangle {
            color: btnRoot.pressed ? Qt.darker(
                                         btnRoot.baseColor,
                                         1.2) : (btnRoot.baseColor === primaryColor ? primaryColor : btnRoot.baseColor)
            radius: 2
            border.color: Qt.lighter(btnRoot.color, 1.2)
            border.width: 1
        }
        contentItem: RowLayout {
            spacing: 4
            // Icon
            Shape {
                visible: btnRoot.pathData !== ""
                Layout.preferredWidth: 14
                Layout.preferredHeight: 14
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                ShapePath {
                    strokeWidth: 0
                    fillColor: "white"
                    PathSvg {
                        path: btnRoot.pathData
                    }
                }
                // Scale normalization if needed (assumes 24x24 icons)
                scale: 14 / 24
                transformOrigin: Item.Center
            }
            // Text
            Text {
                text: btnRoot.text
                color: "white"
                font.bold: true
                font.pixelSize: 16 // Smaller font to fit grid
                fontSizeMode: Text.Fit
                minimumPixelSize: 8
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                Layout.fillWidth: true
            }
        }
    }

    // *** GRID INPUT ***
    component GridInput: TextField {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 35
        background: Rectangle {
            color: inputBg
            border.color: borderColor
            radius: 2
        }
        color: "black"
        font.pixelSize: 16
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        leftPadding: 4
        rightPadding: 4
    }

    component CompactComboBox: ComboBox {
        id: control
        Layout.fillWidth: false
        Layout.preferredHeight: 25
        Layout.alignment: Qt.AlignVCenter

        // 1. Popup with Height Limit (Fixes the giant list issue)
        popup: Popup {
            y: control.height - 1
            width: control.width
            height: Math.min(contentItem.implicitHeight,
                             200) // Max height 200px
            padding: 1

            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: control.popup.visible ? control.delegateModel : null
                currentIndex: control.highlightedIndex
                ScrollIndicator.vertical: ScrollIndicator {}
            }

            background: Rectangle {
                border.color: "#3B3B50"
                radius: 2
            }
        }

        // 2. Delegate (Fixes the "width of null" error)
        delegate: ItemDelegate {
            // FIX: Use 'ListView.view.width' instead of 'parent.width'
            width: ListView.view.width
            height: 25

            contentItem: Text {
                text: modelData
                color: "black"
                font.pixelSize: 12
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: highlighted ? "#40C4FF" : "#ffffff"
            }
        }

        // 3. Background (Closed state)
        background: Rectangle {
            color: "#ffffff"
            border.color: "#3B3B50"
            radius: 2
        }

        // 4. Text (Closed state)
        contentItem: Text {
            text: parent.displayText
            color: "black"
            verticalAlignment: Text.AlignVCenter
            leftPadding: 5
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }

    // Add this as a helper within your file or a separate file
    component ErrorField: RowLayout {
        property string label: ""
        property string value: "0"
        spacing: 5
        Layout.fillWidth: true

        Text {
            text: label
            color: "black" // Adjust based on your theme
            font.pixelSize: 12
            Layout.preferredWidth: 35
        }
        TextField {
            text: value
            Layout.fillWidth: true
            Layout.preferredHeight: 25
            selectByMouse: true
            color: "black"
            background: Rectangle {
                border.color: "#999"
                border.width: 1
            }
        }
    }

    // 1. INDUSTRIAL BUTTON COMPONENT
        component JogBtn: Rectangle {
            id: btn
            property string text: ""
            property bool isHeld: ma.pressed

            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 6

            // Visual State Logic
            color: isHeld ? theme.btnPressed : theme.btnNormal
            border.color: isHeld ? theme.accent : theme.border
            border.width: isHeld ? 2 : 1

            // Gradient for 3D effect
            gradient: Gradient {
                GradientStop { position: 0.0; color: btn.isHeld ? Qt.darker(theme.btnPressed, 1.2) : Qt.lighter(theme.btnNormal, 1.3) }
                GradientStop { position: 1.0; color: btn.isHeld ? Qt.lighter(theme.btnPressed, 1.1) : theme.btnNormal }
            }

            Text {
                anchors.centerIn: parent
                text: btn.text
                font.bold: true
                font.pixelSize: 16
                font.family: "Roboto Mono" // Monospace looks more "engineering"

                // Color Logic
                color: text.indexOf("+") !== -1 ? theme.textGreen :
                       (text.indexOf("-") !== -1 ? theme.textRed : theme.textMain)
            }

            MouseArea {
                id: ma
                anchors.fill: parent

                // Backend Logic Hooks
                onPressed: {
                    if (rightPanel.currentTab === "Jog") RobotController.handleButtonPress(btn.text)
                }
                onReleased: {
                    if (rightPanel.currentTab === "Jog") RobotController.handleButtonRelease(btn.text)
                }
                onClicked: {
                    if (rightPanel.currentTab === "Move") RobotController.handleButtonClick(btn.text)
                }
            }
        }

        // 2. CARTESIAN PAD (The Cross + Z Buttons)
        component CartesianPad: ColumnLayout {
            property string title: ""
            property string centerLabel: ""
            property string upTxt: ""
            property string downTxt: ""
            property string leftTxt: ""
            property string rightTxt: ""
            property string zUpTxt: ""
            property string zDownTxt: ""

            spacing: 15

            // The Cross
            GridLayout {
                Layout.alignment: Qt.AlignHCenter
                columns: 3
                columnSpacing: 5
                rowSpacing: 5
                width: 160
                height: 160

                // Row 1
                Item { Layout.preferredWidth: 50; Layout.preferredHeight: 50 }
                JogBtn { text: upTxt; Layout.preferredWidth: 50; Layout.preferredHeight: 50 }
                Item { Layout.preferredWidth: 50; Layout.preferredHeight: 50 }

                // Row 2
                JogBtn { text: leftTxt; Layout.preferredWidth: 50; Layout.preferredHeight: 50 }

                // Center Decorative Piece
                Rectangle {
                    Layout.preferredWidth: 50
                    Layout.preferredHeight: 50
                    color: "#222"
                    radius: 25 // Circle
                    border.color: "#444"
                    Text {
                        anchors.centerIn: parent
                        text: centerLabel
                        color: theme.accent
                        font.bold: true
                        font.pixelSize: 10
                    }
                }

                JogBtn { text: rightTxt; Layout.preferredWidth: 50; Layout.preferredHeight: 50 }

                // Row 3
                Item { Layout.preferredWidth: 50; Layout.preferredHeight: 50 }
                JogBtn { text: downTxt; Layout.preferredWidth: 50; Layout.preferredHeight: 50 }
                Item { Layout.preferredWidth: 50; Layout.preferredHeight: 50 }
            }

            // Z Axis (Vertical Stack for Industrial Feel)
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 160
                spacing: 10

                JogBtn {
                    text: zDownTxt
                    Layout.preferredHeight: 45
                    Layout.fillWidth: true
                }
                JogBtn {
                    text: zUpTxt
                    Layout.preferredHeight: 45
                    Layout.fillWidth: true
                }
            }

            Text {
                text: title
                color: "#666"
                font.pixelSize: 11
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 5
            }
        }

        // 3. JOINT ROW (Linear Horizontal Layout)
        // This creates the "Vertical List" feel by stacking these rows
        component JointRow: Rectangle {
            property string label: ""
            property string negTxt: ""
            property string posTxt: ""

            Layout.preferredWidth: 150
            Layout.preferredHeight: 55
            color: theme.panelBg
            radius: 4
            border.color: theme.border

            RowLayout {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 8

                // Negative Button (Left)
                JogBtn {
                    text: negTxt
                    Layout.preferredWidth: 70
                    Layout.fillHeight: true
                }

                // Center Label (Display)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: label
                        color: theme.textMain
                        font.bold: true
                        font.pixelSize: 18
                    }

                    // Optional: Add small indicators or value text here later
                }

                // Positive Button (Right)
                JogBtn {
                    text: posTxt
                    Layout.preferredWidth: 70
                    Layout.fillHeight: true
                }
            }
        }
    }


