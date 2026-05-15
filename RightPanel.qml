import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import sampleUI 1.0
import QtCharts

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

    // ========================================================
    // NEW: MASTER KILL SWITCH FOR RIGHT PANEL POPUPS
    // ========================================================
    function closeAllPopups() {
        if (typeof filesPopup !== "undefined" && filesPopup.opened)
            filesPopup.close();
        if (typeof toolsPopup !== "undefined" && toolsPopup.opened)
            toolsPopup.close();
        if (typeof tpPopup !== "undefined" && tpPopup.opened)
            tpPopup.close();
        if (typeof instPopup !== "undefined" && instPopup.opened)
            instPopup.close();
        if (typeof modifyTpPopup !== "undefined" && modifyTpPopup.opened)
            modifyTpPopup.close();
        if (typeof settingsPopup !== "undefined" && settingsPopup.opened)
            settingsPopup.close();
        if (typeof mainMenuPopup !== "undefined" && mainMenuPopup.opened)
            mainMenuPopup.close();

        if (typeof fullScreenPopup !== "undefined" && fullScreenPopup.opened) {
            if (typeof programsFileTab !== "undefined" && typeof programsFileTab.minimize === "function")
                programsFileTab.minimize();
        }
        if (typeof dpadFullScreenPopup !== "undefined" && dpadFullScreenPopup.opened) {
            if (typeof dpadViewContainer !== "undefined" && typeof dpadViewContainer.minimizeDpad === "function")
                dpadViewContainer.minimizeDpad();
        }
        if (typeof ioGraphFullScreenPopup !== "undefined" && ioGraphFullScreenPopup.opened) {
            if (typeof ioGraphPanelCard !== "undefined" && typeof ioGraphPanelCard.minimize === "function")
                ioGraphPanelCard.minimize();
        }

        // ---> ADDED SETTINGS FULLSCREEN KILL SWITCH <---
        if (typeof settingsFullScreenPopup !== "undefined" && settingsFullScreenPopup.opened) {
            if (typeof settingsViewContainer !== "undefined" && typeof settingsViewContainer.minimizeSettings === "function")
                settingsViewContainer.minimizeSettings();
        }

        if (typeof jogPopup !== "undefined" && jogPopup.opened)
            jogPopup.close();
        if (typeof movePopup !== "undefined" && movePopup.opened)
            movePopup.close();
        if (typeof statusPopup !== "undefined" && statusPopup.opened)
            statusPopup.close();
        if (typeof selectionPopup !== "undefined" && selectionPopup.opened)
            selectionPopup.close();
        if (typeof navDrawer !== "undefined")
            navDrawer.close();
    }
    // ========================================================

    // ========================================================
    // ADD THE GRAPH UPDATE FUNCTION HERE!
    // ========================================================
    function updateGraph(dataArray) {
        if (dataArray && dataArray.length === 10) {
            lineX.append(dataArray[0], dataArray[1]);
            lineY.append(dataArray[0], dataArray[2]);
            lineZ.append(dataArray[0], dataArray[3]);
            lineJ1.append(dataArray[0], dataArray[4]);
            lineJ2.append(dataArray[0], dataArray[5]);
            lineJ3.append(dataArray[0], dataArray[6]);
            lineJ4.append(dataArray[0], dataArray[7]);
            lineJ5.append(dataArray[0], dataArray[8]);
            lineJ6.append(dataArray[0], dataArray[9]);

            // --- MEMORY LEAK FIX: Prevent infinite array growth ---
            // Keep a maximum of 200 points (~20 seconds of history at 10Hz).
            // This stops the Android RAM and GPU from choking over time.
            var maxPoints = 200;
            if (lineX.count > maxPoints) {
                lineX.remove(0);
                lineY.remove(0);
                lineZ.remove(0);
                lineJ1.remove(0);
                lineJ2.remove(0);
                lineJ3.remove(0);
                lineJ4.remove(0);
                lineJ5.remove(0);
                lineJ6.remove(0);
            }
        }
    }
    // ========================================================

    // Trigger Backend Mode Switch when currentTab changes
    onCurrentTabChanged: {
        console.log("QML: Tab changed to " + currentTab);
        if (currentTab === "Jog") {
            robotController.setJogMode();
        } else if (currentTab === "Move") {
            robotController.setMoveMode();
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

    // ============================================================
    // PROFESSIONAL TRAJECTORY LOADER POPUP
    // ============================================================
    Popup {
        id: calculationLoader
        anchors.centerIn: parent
        width: 300
        height: 270 // INCREASED HEIGHT for the button
        modal: true
        focus: true
        closePolicy: Popup.NoAutoClose // Prevents clicking outside to close

        // Binds directly to the C++ backend property
        visible: robotController.isCalculatingTrajectory

        // 1. Dims the background application while loading
        Overlay.modal: Rectangle {
            color: "#99000000" // 60% opacity black
            Behavior on opacity {
                NumberAnimation {
                    duration: 250
                }
            }
        }

        // 2. Smooth bouncy popup animation
        enter: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    from: 0.0
                    to: 1.0
                    duration: 250
                }
                NumberAnimation {
                    property: "scale"
                    from: 0.8
                    to: 1.0
                    duration: 300
                    easing.type: Easing.OutBack
                }
            }
        }
        exit: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    from: 1.0
                    to: 0.0
                    duration: 200
                }
                NumberAnimation {
                    property: "scale"
                    from: 1.0
                    to: 0.8
                    duration: 200
                    easing.type: Easing.InBack
                }
            }
        }

        // 3. Polished Background
        background: Rectangle {
            color: panelBg
            radius: 12
            border.color: "#3B3B50" // Subtle inner border
            border.width: 1

            // Subtle glowing accent matching the primary color
            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                z: -1
                color: "transparent"
                border.color: primaryColor
                border.width: 2
                opacity: 0.5
                radius: 13
            }
        }

        contentItem: ColumnLayout {
            anchors.centerIn: parent
            spacing: 20

            // 4. Custom High-Tech Dual Spinner
            BusyIndicator {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                running: robotController.isCalculatingTrajectory

                contentItem: Item {
                    id: spinnerContainer

                    // Faint background track ring
                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        radius: width / 2
                        border.width: 4
                        border.color: "#3B3B50"
                    }

                    // Outer Blue Ring (Spins Clockwise)
                    Item {
                        anchors.fill: parent
                        clip: true
                        Item {
                            width: parent.width
                            height: parent.height / 2
                            clip: true
                            Rectangle {
                                width: spinnerContainer.width
                                height: spinnerContainer.height
                                color: "transparent"
                                radius: width / 2
                                border.width: 4
                                border.color: primaryColor
                            }
                        }
                        RotationAnimation on rotation {
                            from: 0
                            to: 360
                            duration: 1200
                            loops: Animation.Infinite
                            running: robotController.isCalculatingTrajectory
                        }
                    }

                    // Inner Green Ring (Spins Counter-Clockwise)
                    Item {
                        anchors.centerIn: parent
                        width: parent.width - 16
                        height: parent.height - 16
                        Item {
                            width: parent.width
                            height: parent.height / 2
                            clip: true
                            Rectangle {
                                width: spinnerContainer.width - 16
                                height: spinnerContainer.height - 16
                                color: "transparent"
                                radius: width / 2
                                border.width: 4
                                border.color: btnGreen // Uses your green accent
                            }
                        }
                        RotationAnimation on rotation {
                            from: 360
                            to: 0
                            duration: 1800
                            loops: Animation.Infinite
                            running: robotController.isCalculatingTrajectory
                        }
                    }
                }
            }

            // 5. Refined Typography
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                Text {
                    text: "CALCULATING TRAJECTORY"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 15
                    font.letterSpacing: 1.5
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: "Please wait while the robotic\npath is being generated..."
                    color: "#90A4AE"
                    font.pixelSize: 13
                    horizontalAlignment: Text.AlignHCenter
                    lineHeight: 1.3
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            // 6. NEW: FORCE CANCEL BUTTON (UPDATED TO TACTILE)
            TactileButton {
                text: "⚠️ FORCE CANCEL"
                baseColor: "#D32F2F"
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 45 // Increased from 35 for 3D lip shadow
                Layout.preferredWidth: 160 // Slightly wider to fit the emoji
                Layout.topMargin: 5

                onClicked: {
                    console.log("QML: Force Canceling Trajectory...");
                    // Safely tells C++ to reset the hanging flag
                    robotController.cancelCalculation();
                }
            }
        }
    }
    // ============================================================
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
                            font.pixelSize: 20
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
                            text: {
                                // 1. Get the true machine mode
                                let opMode = robotController.isAuto ? "AUTO" : (robotController.isRemote ? "REMOTE" : "MANUAL");

                                // 2. Get the current UI action/tab
                                let uiView = (currentTab === "Jog" || currentTab === "Move") ? (currentTab + " : " + jogTab) : currentTab;

                                // 3. Combine them with the divider
                                return (opMode + " | " + uiView).toUpperCase();
                            }
                            color: "white"
                            font.pixelSize: 14
                            font.bold: true
                            font.family: "Monospace"
                        }
                    }
                }

                // ============================================================
                // 3. DYNAMIC MACHINE STATUS
                // ============================================================
                Rectangle {
                    // DYNAMIC WIDTH: Auto-scales based on the text inside
                    Layout.preferredWidth: statusInnerRow.implicitWidth + 24
                    Layout.preferredHeight: 30
                    Layout.alignment: Qt.AlignVCenter // Force vertical centering
                    radius: 3

                    // --- UPDATED BINDINGS ---
                    // Solid bright amber when moving, dark green when stopped
                    color: robotController.isPhysicallyMoving ? "#FF9800" : "#1A3320"
                    border.color: robotController.isPhysicallyMoving ? "#FF9800" : "#00E676"
                    border.width: 1

                    RowLayout {
                        id: statusInnerRow
                        anchors.centerIn: parent // Forces exact mathematical center of the Rectangle
                        spacing: 6

                        // Animated Chevrons (>>>)
                        Text {
                            text: "»"
                            color: "#000000"
                            font.pixelSize: 18
                            font.bold: true
                            // --- UPDATED BINDING ---
                            visible: robotController.isPhysicallyMoving
                            verticalAlignment: Text.AlignVCenter // Fixes baseline overlap

                            SequentialAnimation on opacity {
                                // --- UPDATED BINDING ---
                                running: robotController.isPhysicallyMoving
                                loops: Animation.Infinite
                                NumberAnimation {
                                    from: 0.2
                                    to: 1.0
                                    duration: 400
                                }
                                NumberAnimation {
                                    from: 1.0
                                    to: 0.2
                                    duration: 400
                                }
                            }
                        }

                        Text {
                            // --- UPDATED BINDINGS ---
                            // Professional phrasing
                            text: robotController.isPhysicallyMoving ? "IN MOTION" : "STANDBY"
                            color: robotController.isPhysicallyMoving ? "#000000" : "#00E676"
                            font.bold: true
                            font.pixelSize: 14
                            font.letterSpacing: 1.5
                            verticalAlignment: Text.AlignVCenter // Fixes baseline overlap
                        }
                    }
                }

                // ============================================================
                // 4. SWIPE LOCK TOGGLE (Rugged Mechanical)
                // ============================================================
                RowLayout {
                    // Force the entire row to align centrally with the main TopBar elements
                    Layout.alignment: Qt.AlignVCenter
                    Layout.leftMargin: 15
                    spacing: 10

                    Text {
                        color: appWindow.globalSwipeLocked ? "#FF5252" : "#90A4AE"
                        font.bold: true
                        font.pixelSize: 12
                        font.letterSpacing: 1.0
                        // Force vertical center relative to the switch
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Switch {
                        id: swipeLockSwitch
                        // Bind to the GLOBAL lock
                        checked: appWindow.globalSwipeLocked
                        onCheckedChanged: appWindow.globalSwipeLocked = checked
                        // Force vertical center
                        Layout.alignment: Qt.AlignVCenter

                        indicator: Rectangle {
                            implicitWidth: 46
                            implicitHeight: 24
                            radius: 3 // Squared-off industrial look
                            color: "#1a1a24" // Deep inset background
                            border.color: "#3B3B50"
                            border.width: 1
                            clip: true

                            // Red warning fill that slides in
                            Rectangle {
                                width: swipeLockSwitch.checked ? parent.width : 0
                                height: parent.height
                                color: "#D32F2F"
                                radius: 2
                                Behavior on width {
                                    NumberAnimation {
                                        duration: 200
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            // Textured Thumb
                            Rectangle {
                                x: swipeLockSwitch.checked ? parent.width - width - 2 : 2
                                // Vertically centers the thumb within the track perfectly
                                y: (parent.height - height) / 2
                                width: 20
                                height: 20
                                radius: 2
                                color: swipeLockSwitch.pressed ? "#CFD8DC" : "#ECEFF1"
                                border.color: "#90A4AE"
                                Behavior on x {
                                    NumberAnimation {
                                        duration: 150
                                        easing.type: Easing.OutQuad
                                    }
                                }

                                // 3 vertical grip lines
                                Row {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Repeater {
                                        model: 3
                                        Rectangle {
                                            width: 1
                                            height: 10
                                            color: "#78909C"
                                        }
                                    }
                                }
                            }
                        }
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
                    spacing: 10

                    Text {
                        text: "MENUS"
                        color: "#ffffff"
                        font.pixelSize: 14
                        font.bold: true
                        Layout.topMargin: 20
                        Layout.bottomMargin: 10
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
                                        currentTab = "Jog";
                                        jogTab = "Cartesian";
                                        robotController.setJogMode();
                                        jogPopup.close();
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
                                        currentTab = "Jog";
                                        jogTab = "Joints";
                                        robotController.setJogMode();
                                        jogPopup.close();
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
                                        currentTab = "Move";
                                        jogTab = "Cartesian";
                                        robotController.setMoveMode();
                                        movePopup.close();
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
                                        currentTab = "Move";
                                        jogTab = "Joints";
                                        robotController.setMoveMode();
                                        movePopup.close();
                                    }
                                }
                            }
                        }
                    }

                    StatusButton {
                        text: "Auto"
                        baseColor: "#6A1B9A"
                        isActive: robotController.isAuto
                        pathData: icons.refresh
                        setsTab: false  // <--- ADD THIS to stop it from overwriting the right side!
                        onClicked: {
                            robotController.setAutoMode();
                        }
                    }

                    StatusButton {
                        text: "Manual"
                        baseColor: "#4527A0"
                        isActive: robotController.isManual
                        pathData: icons.settings
                        setsTab: false  // <--- ADD THIS
                        onClicked: {
                            robotController.setManualMode();
                        }
                    }

                    // // REMOTE
                    // StatusButton {
                    //     text: "Remote"
                    //     baseColor: "#EF6C00"
                    //     isActive: robotController.isRemote
                    //     pathData: icons.network
                    //     onClicked: {
                    //         rightPanel.currentTab = "Remote"
                    //         rightPanel.jogTab = "Cartesian"
                    //         robotController.setRemoteMode()
                    //     }
                    // }

                    // // EMERGENCY STOP
                    // StatusButton {
                    //     text: "Emergency"
                    //     baseColor: "#C62828"
                    //     isActive: robotController.isEmergency
                    //     pathData: icons.power
                    //     onClicked: {
                    //         rightPanel.currentTab = "Emergency"
                    //         robotController.toggleEmergencyStop()
                    //     }
                    // }
                    Item {
                        Layout.fillHeight: true
                    } // Spacer
                    StatusButton {
                        text: "Close"
                        baseColor: "#C62828" // Professional dark gray
                        isActive: false
                        pathData: icons.exit // Reusing your existing exit icon
                        setsTab: false
                        onClicked: {
                            console.log("QML: Close Application Requested");
                            navDrawer.close(); // Close the side menu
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

            // ============================================================
            // A. TOP ROW (Swipeable Content) - 40% Height
            // ============================================================
            Item {
                id: topWorkspaceArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: rightPanel.height * 0.40 // Strictly 40%

                // 1. SWIPE CONTENT (Now fills the entire 40% area)
                SwipeView {
                    id: topSwipeView
                    anchors.fill: parent
                    clip: true
                    currentIndex: 0 // Default to D-Pad
                    interactive: !appWindow.globalSwipeLocked

                    // ==========================================
                    // PAGE 1: SETTINGS & D-PAD (Left Scroll)
                    // ==========================================
                    PanelCard {
                        width: topSwipeView.width
                        height: topSwipeView.height

                        // --- VIEW A: SETTINGS (Visible when Speed tab selected) ---
                        Item {
                            id: settingsViewContainer
                            visible: currentTab === "Speed"
                            anchors.fill: parent
                            clip: true

                            property bool isFullScreen: false

                            function maximizeSettings() {
                                isFullScreen = true;
                                settingsContentWrapper.parent = settingsPopupContentArea;
                                settingsFullScreenPopup.open();
                            }

                            function minimizeSettings() {
                                isFullScreen = false;
                                settingsContentWrapper.parent = settingsOriginalParent;
                                settingsFullScreenPopup.close();
                            }

                            // =========================================================
                            // FULL SCREEN MODAL POPUP FOR SETTINGS
                            // =========================================================
                            Popup {
                                id: settingsFullScreenPopup
                                parent: rightPanel
                                anchors.centerIn: parent
                                width: rightPanel.width * 0.98
                                height: rightPanel.height * 0.98
                                modal: false
                                focus: true
                                closePolicy: Popup.NoAutoClose

                                background: Item {
                                    // Base colored border matching the Speed tab baseColor
                                    Rectangle {
                                        anchors.fill: parent
                                        color: "#546E7A"
                                    }
                                    // Inner layer to mask the center, leaving a 3px border
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 3
                                        color: "#1e1e2e"
                                    }
                                }

                                contentItem: ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 3
                                    spacing: 0

                                    // --- Professional Modal Header ---
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 65
                                        color: "#1f2633"
                                        border.color: "#3B3B50"
                                        border.width: 1

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 20
                                            anchors.rightMargin: 15
                                            spacing: 0

                                            Text {
                                                text: "⚙️ GLOBAL SETTINGS (FULL VIEW)"
                                                color: "#FFFFFF"
                                                font.bold: true
                                                font.pixelSize: 18
                                                font.letterSpacing: 1.2
                                                Layout.fillWidth: true
                                            }

                                            // Close Button matching D-Pad style
                                            Button {
                                                id: closeSettingsBtn
                                                text: "CLOSE"
                                                Layout.preferredHeight: 40
                                                Layout.preferredWidth: 110
                                                property color baseColor: "#F44336"

                                                background: Item {
                                                    anchors.fill: parent
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        radius: 4
                                                        color: Qt.darker(closeSettingsBtn.baseColor, 1.8)
                                                        visible: !closeSettingsBtn.pressed
                                                    }
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        anchors.bottomMargin: closeSettingsBtn.pressed ? 0 : 4
                                                        radius: 4
                                                        border.color: Qt.darker(closeSettingsBtn.baseColor, 1.4)
                                                        border.width: 1
                                                        gradient: Gradient {
                                                            GradientStop {
                                                                position: 0.0
                                                                color: closeSettingsBtn.hovered ? Qt.lighter(closeSettingsBtn.baseColor, 1.25) : Qt.lighter(closeSettingsBtn.baseColor, 1.15)
                                                            }
                                                            GradientStop {
                                                                position: 1.0
                                                                color: closeSettingsBtn.hovered ? closeSettingsBtn.baseColor : Qt.darker(closeSettingsBtn.baseColor, 1.1)
                                                            }
                                                        }
                                                    }
                                                }
                                                contentItem: Item {
                                                    anchors.fill: parent
                                                    Text {
                                                        text: "CLOSE"
                                                        color: "white"
                                                        font.bold: true
                                                        font.pixelSize: 14
                                                        anchors.centerIn: parent
                                                        anchors.verticalCenterOffset: closeSettingsBtn.pressed ? 4 : 0
                                                        style: Text.Raised
                                                        styleColor: Qt.darker(closeSettingsBtn.baseColor, 1.8)
                                                    }
                                                }
                                                onClicked: settingsViewContainer.minimizeSettings()
                                            }
                                        }
                                    }

                                    // --- Content Container (Body) ---
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        color: "#1e1e2e"

                                        Item {
                                            id: settingsPopupContentArea
                                            anchors.fill: parent
                                            anchors.margins: 15 // Margin added here so it looks good when expanded
                                        }
                                    }
                                }
                            }

                            // --- ORIGINAL CONTAINER ---
                            Item {
                                id: settingsOriginalParent
                                anchors.fill: parent

                                // Maximize Button overlay (Matching D-pad styling)
                                Button {
                                    id: fullScreenSettingsBtn
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 15
                                    width: 42
                                    height: 35
                                    z: 10
                                    visible: !settingsViewContainer.isFullScreen
                                    background: Item {
                                        anchors.fill: parent
                                        Rectangle {
                                            anchors.fill: parent
                                            radius: 2
                                            color: "#999999"
                                            visible: !fullScreenSettingsBtn.pressed
                                        }
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.bottomMargin: fullScreenSettingsBtn.pressed ? 0 : 3
                                            radius: 2
                                            color: fullScreenSettingsBtn.pressed ? "#BCBCBC" : "#E0E0E0"
                                            border.color: "#A0A0A0"
                                            border.width: 1
                                        }
                                    }
                                    contentItem: Text {
                                        text: "🔍"
                                        font.pixelSize: 14
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    onClicked: settingsViewContainer.maximizeSettings()
                                }

                                // --- ACTUAL SETTINGS CONTENT WRAPPER ---
                                Item {
                                    id: settingsContentWrapper
                                    anchors.fill: parent
                                    // Applies margins when docked, removes them when fullscreen to utilize the popup's margins
                                    anchors.margins: settingsViewContainer.isFullScreen ? 0 : 15

                                    Text {
                                        id: settingsTitle
                                        text: "SETTINGS"
                                        color: primaryColor
                                        font.bold: true
                                        font.pixelSize: 16
                                        anchors.top: parent.top
                                        anchors.left: parent.left
                                    }

                                    // Main Split Container
                                    RowLayout {
                                        anchors.top: settingsTitle.bottom
                                        anchors.topMargin: 15
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        spacing: 30

                                        // LEFT PANEL (40%): Inputs
                                        Item {
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: parent.width * 0.40
                                            Layout.fillHeight: true

                                            ScrollView {
                                                anchors.fill: parent
                                                clip: true
                                                ScrollBar.vertical.policy: ScrollBar.AsNeeded
                                                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                                                contentWidth: width
                                                contentHeight: leftPanelContent.implicitHeight

                                                ColumnLayout {
                                                    id: leftPanelContent
                                                    width: parent.width
                                                    spacing: 15

                                                    SettingRow {
                                                        labelText: "MM Inc:"
                                                        CustomComboBox {
                                                            anchors.fill: parent
                                                            model: ["mm", "50", "25", "15", "10", "5", "2", "1", "0.1", "0.01", "0.001"]
                                                            onActivated: index => robotController.setMmIncrement(currentText)
                                                        }
                                                    }
                                                    SettingRow {
                                                        labelText: "MM/S:"
                                                        CustomTextField {
                                                            id: mmSpeedInput
                                                            anchors.fill: parent
                                                            text: "50.0"
                                                            onTextChanged: robotController.setMmSpeed(text)
                                                        }
                                                    }
                                                    SettingRow {
                                                        labelText: "DEG Inc:"
                                                        CustomComboBox {
                                                            anchors.fill: parent
                                                            model: ["deg", "20", "15", "10", "5", "2", "1", "0.1", "0.01", "0.001", "0.0001"]
                                                            onActivated: index => robotController.setDegIncrement(currentText)
                                                        }
                                                    }
                                                    SettingRow {
                                                        labelText: "DEG/S:"
                                                        CustomTextField {
                                                            id: degSpeedInput
                                                            anchors.fill: parent
                                                            text: "50.0"
                                                            onTextChanged: robotController.setDegSpeed(text)
                                                        }
                                                    }
                                                    SettingRow {
                                                        labelText: "FRAME:"
                                                        CustomComboBox {
                                                            anchors.fill: parent
                                                            model: ["frames", "Base", "Tool", "User"]
                                                            onActivated: index => robotController.setFrame(currentText)
                                                        }
                                                    }

                                                    Item {
                                                        Layout.fillHeight: true
                                                    }
                                                }
                                            }
                                        }

                                        // Divider
                                        Rectangle {
                                            Layout.preferredWidth: 1
                                            Layout.fillHeight: true
                                            color: borderColor
                                        }

                                        // RIGHT PANEL (60%): Industrial Speedometer
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: parent.width * 0.60
                                            Layout.fillHeight: true
                                            spacing: 10

                                            Item {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true

                                                Canvas {
                                                    id: speedGauge
                                                    anchors.fill: parent
                                                    property int value: speedSlider.value

                                                    onValueChanged: requestPaint()

                                                    onPaint: {
                                                        var ctx = getContext("2d");
                                                        ctx.clearRect(0, 0, width, height);

                                                        var centerX = width / 2;
                                                        var centerY = height * 0.75;
                                                        // Caps the radius to half the width minus 20px padding.
                                                        // This guarantees the 15px stroke width will never bleed off the left/right edges.
                                                        var radius = Math.min((width / 2) - 20, height * 0.55);

                                                        // --- MEMORY/LAYOUT FIX ---
                                                        // Abort drawing if the layout hasn't resolved yet or the canvas is too small.
                                                        // This prevents the "Incorrect argument radius" crash on startup.
                                                        if (radius <= 25) {
                                                            return;
                                                        }

                                                        var startAngle = Math.PI;
                                                        var endAngle = 2 * Math.PI;

                                                        // 1. Draw Background Arc (Dark Gray)
                                                        ctx.beginPath();
                                                        ctx.arc(centerX, centerY, radius, startAngle, endAngle);
                                                        ctx.lineWidth = 15;
                                                        ctx.strokeStyle = "#3B3B50";
                                                        ctx.stroke();

                                                        // 2. Draw Value Arc (Gradient: Green -> Yellow -> Red)
                                                        var valueAngle = startAngle + (endAngle - startAngle) * (value / 100.0);

                                                        var gradient = ctx.createLinearGradient(centerX - radius, 0, centerX + radius, 0);
                                                        gradient.addColorStop(0.0, "#00E676"); // Green
                                                        gradient.addColorStop(0.5, "#FFEB3B"); // Yellow
                                                        gradient.addColorStop(1.0, "#FF5252"); // Red

                                                        ctx.beginPath();
                                                        ctx.arc(centerX, centerY, radius, startAngle, valueAngle);
                                                        ctx.lineWidth = 15;
                                                        ctx.strokeStyle = gradient;
                                                        ctx.stroke();

                                                        // 3. Draw Inner Decoration Arc
                                                        ctx.beginPath();
                                                        ctx.arc(centerX, centerY, radius - 25, startAngle, endAngle);
                                                        ctx.lineWidth = 2;
                                                        ctx.strokeStyle = "#55556a";
                                                        ctx.stroke();

                                                        // 4. Draw Indicator Needle
                                                        ctx.save();
                                                        ctx.translate(centerX, centerY);
                                                        ctx.rotate(valueAngle);

                                                        ctx.beginPath();
                                                        ctx.moveTo(0, -4);
                                                        ctx.lineTo(radius - 10, 0);
                                                        ctx.lineTo(0, 4);
                                                        ctx.fillStyle = "#FFFFFF";
                                                        ctx.fill();

                                                        ctx.restore();

                                                        // 5. Draw Center Pivot (Dot)
                                                        ctx.beginPath();
                                                        ctx.arc(centerX, centerY, 12, 0, 2 * Math.PI);
                                                        ctx.fillStyle = "#27273A";
                                                        ctx.fill();
                                                        ctx.lineWidth = 3;
                                                        ctx.strokeStyle = primaryColor;
                                                        ctx.stroke();
                                                    }
                                                }

                                                Rectangle {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    anchors.bottom: parent.bottom
                                                    anchors.bottomMargin: parent.height * 0.05
                                                    width: 60
                                                    height: 35
                                                    color: "#1e1e2e"
                                                    border.color: primaryColor
                                                    border.width: 1
                                                    radius: 4

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: speedSlider.value + "%"
                                                        color: primaryColor
                                                        font.bold: true
                                                        font.pixelSize: 18
                                                    }
                                                }
                                            }

                                            Slider {
                                                id: speedSlider
                                                from: 1
                                                to: 100
                                                value: 50
                                                stepSize: 1
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 30
                                                Layout.bottomMargin: 10

                                                onMoved: robotController.setGlobalSpeed(Math.round(value))

                                                background: Rectangle {
                                                    x: speedSlider.leftPadding
                                                    y: speedSlider.topPadding + speedSlider.availableHeight / 2 - height / 2
                                                    width: speedSlider.availableWidth
                                                    height: 6
                                                    radius: 3
                                                    color: "#3B3B50"

                                                    Rectangle {
                                                        width: speedSlider.visualPosition * parent.width
                                                        height: parent.height
                                                        color: primaryColor
                                                        radius: 3
                                                    }
                                                }

                                                handle: Rectangle {
                                                    x: speedSlider.leftPadding + speedSlider.visualPosition * (speedSlider.availableWidth - width)
                                                    y: speedSlider.topPadding + speedSlider.availableHeight / 2 - height / 2
                                                    width: 22
                                                    height: 22
                                                    radius: 11
                                                    color: speedSlider.pressed ? "#f0f0f0" : "#ffffff"
                                                    border.color: primaryColor
                                                    border.width: 2
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // --- VIEW B: JOG/MOVE D-PAD (Visible when Jog/Move tab selected) ---
                        Item {
                            id: dpadViewContainer
                            visible: currentTab !== "Speed"
                            anchors.fill: parent
                            clip: true

                            property real dynamicScale: Math.max(0.1, Math.min(width / 660, height / 250))
                            property bool isTranslationMode: true
                            property bool isFullScreen: false

                            function maximizeDpad() {
                                isFullScreen = true;
                                dpadContentWrapper.parent = popupDpadContentArea;
                                dpadFullScreenPopup.open();
                            }

                            function minimizeDpad() {
                                isFullScreen = false;
                                dpadContentWrapper.parent = dpadOriginalParent;
                                dpadFullScreenPopup.close();
                            }

                            // =========================================================
                            // FULL SCREEN MODAL POPUP (UPDATED VERSION)
                            // =========================================================
                            Popup {
                                id: dpadFullScreenPopup
                                parent: rightPanel
                                anchors.centerIn: parent
                                width: rightPanel.width * 0.98
                                height: rightPanel.height * 0.98
                                modal: false
                                focus: true
                                closePolicy: Popup.NoAutoClose

                                background: Item {
                                    // Base layer split in half to act as the multi-colored border
                                    Row {
                                        anchors.fill: parent
                                        spacing: 0

                                        // --- LEFT HALF BORDER ---
                                        Rectangle {
                                            width: parent.width / 2
                                            height: parent.height
                                            // Cartesian: Blue if Translation, Green if Rotation. Joints: Red
                                            color: jogTab === "Cartesian" ? (dpadViewContainer.isTranslationMode ? "#40C4FF" : "#00E676") : "#E53935"
                                        }

                                        // --- RIGHT HALF BORDER ---
                                        Rectangle {
                                            width: parent.width / 2
                                            height: parent.height
                                            // Cartesian: Blue if Translation, Green if Rotation. Joints: Green
                                            color: jogTab === "Cartesian" ? (dpadViewContainer.isTranslationMode ? "#40C4FF" : "#00E676") : "#43A047"
                                        }
                                    }

                                    // Inner layer to mask the center, leaving a 3px colored edge
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 3 // This acts as your 3px border width
                                        color: "#1e1e2e" // Main body background
                                    }
                                }

                                contentItem: ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 3 // Ensures the 3px border is visible on all sides
                                    spacing: 0

                                    // --- Professional Modal Header (Contrasting Color) ---
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 65
                                        color: "#1f2633" // Deep Slate Blue for professional contrast
                                        border.color: "#3B3B50"
                                        border.width: 1

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 20
                                            anchors.rightMargin: 15
                                            spacing: 0

                                            // --- NEW DYNAMIC STATUS PILL ---
                                            Rectangle {
                                                Layout.preferredHeight: 40
                                                Layout.preferredWidth: fullStatusLabel.implicitWidth + 50
                                                color: "#151520" // Darker inset for the pill
                                                radius: 20
                                                border.color: "#3f3f5f"
                                                border.width: 1

                                                RowLayout {
                                                    anchors.centerIn: parent
                                                    spacing: 10

                                                    // Blinking LED (Blue for Cartesian / Green for Joints)
                                                    Rectangle {
                                                        width: 10
                                                        height: 10
                                                        radius: 5
                                                        color: jogTab === "Cartesian" ? "#40C4FF" : "#00E676"

                                                        SequentialAnimation on opacity {
                                                            loops: Animation.Infinite
                                                            NumberAnimation {
                                                                from: 1.0
                                                                to: 0.2
                                                                duration: 800
                                                            }
                                                            NumberAnimation {
                                                                from: 0.2
                                                                to: 1.0
                                                                duration: 800
                                                            }
                                                        }
                                                    }

                                                    Text {
                                                        id: fullStatusLabel
                                                        text: (currentTab + " MODE : " + jogTab).toUpperCase()
                                                        color: "#FFFFFF"
                                                        font.bold: true
                                                        font.pixelSize: 15
                                                        font.family: "Monospace"
                                                        font.letterSpacing: 1.2
                                                    }
                                                }
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            } // Spacer

                                            // CLOSE BUTTON
                                            Button {
                                                id: closeDpadBtnFinalUnique
                                                text: "CLOSE"
                                                Layout.preferredHeight: 40
                                                Layout.preferredWidth: 110
                                                property color baseColor: "#F44336"

                                                background: Item {
                                                    anchors.fill: parent
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        radius: 4
                                                        color: Qt.darker(closeDpadBtnFinalUnique.baseColor, 1.8)
                                                        visible: !closeDpadBtnFinalUnique.pressed
                                                    }
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        anchors.bottomMargin: closeDpadBtnFinalUnique.pressed ? 0 : 4
                                                        radius: 4
                                                        border.color: Qt.darker(closeDpadBtnFinalUnique.baseColor, 1.4)
                                                        border.width: 1
                                                        gradient: Gradient {
                                                            GradientStop {
                                                                position: 0.0
                                                                color: closeDpadBtnFinalUnique.hovered ? Qt.lighter(closeDpadBtnFinalUnique.baseColor, 1.25) : Qt.lighter(closeDpadBtnFinalUnique.baseColor, 1.15)
                                                            }
                                                            GradientStop {
                                                                position: 1.0
                                                                color: closeDpadBtnFinalUnique.hovered ? closeDpadBtnFinalUnique.baseColor : Qt.darker(closeDpadBtnFinalUnique.baseColor, 1.1)
                                                            }
                                                        }
                                                    }
                                                }
                                                contentItem: Item {
                                                    anchors.fill: parent
                                                    Text {
                                                        text: "CLOSE"
                                                        color: "white"
                                                        font.bold: true
                                                        font.pixelSize: 14
                                                        anchors.centerIn: parent
                                                        anchors.verticalCenterOffset: closeDpadBtnFinalUnique.pressed ? 4 : 0
                                                        style: Text.Raised
                                                        styleColor: Qt.darker(closeDpadBtnFinalUnique.baseColor, 1.8)
                                                    }
                                                }
                                                onClicked: dpadViewContainer.minimizeDpad()
                                            }
                                        }
                                    }

                                    // --- Content Container (Body) ---
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        color: "#1e1e2e" // Body color preserved

                                        Item {
                                            id: popupDpadContentArea
                                            anchors.fill: parent
                                            // This is where your D-Pad content moves into
                                        }
                                    }
                                }
                            }

                            Item {
                                id: dpadOriginalParent
                                anchors.fill: parent
                                Button {
                                    id: fullScreenDpadBtnFinalUnique
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 15
                                    width: 42
                                    height: 35
                                    z: 10
                                    visible: !dpadViewContainer.isFullScreen
                                    background: Item {
                                        anchors.fill: parent
                                        Rectangle {
                                            anchors.fill: parent
                                            radius: 2
                                            color: "#999999"
                                            visible: !fullScreenDpadBtnFinalUnique.pressed
                                        }
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.bottomMargin: fullScreenDpadBtnFinalUnique.pressed ? 0 : 3
                                            radius: 2
                                            color: fullScreenDpadBtnFinalUnique.pressed ? "#BCBCBC" : "#E0E0E0"
                                            border.color: "#A0A0A0"
                                            border.width: 1
                                        }
                                    }
                                    contentItem: Text {
                                        text: "🔍"
                                        font.pixelSize: 14
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    onClicked: dpadViewContainer.maximizeDpad()
                                }

                                Item {
                                    id: dpadContentWrapper
                                    anchors.fill: parent

                                    Rectangle {
                                        id: modeToggleFinalUnique
                                        visible: jogTab === "Cartesian"
                                        width: dpadViewContainer.isFullScreen ? 280 : 150
                                        height: dpadViewContainer.isFullScreen ? 44 : 36
                                        radius: height / 2
                                        color: "#151520"
                                        border.color: "#3B3B50"
                                        border.width: 2
                                        anchors.top: parent.top
                                        anchors.left: parent.left
                                        anchors.margins: 20
                                        z: 10
                                        Rectangle {
                                            width: (parent.width / 2) - 4
                                            height: parent.height - 8
                                            radius: height / 2
                                            y: 4
                                            x: dpadViewContainer.isTranslationMode ? 4 : (parent.width / 2)
                                            color: dpadViewContainer.isTranslationMode ? "#40C4FF" : "#00b341"
                                            Behavior on x {
                                                NumberAnimation {
                                                    duration: 250
                                                }
                                            }
                                        }
                                        Row {
                                            anchors.fill: parent
                                            MouseArea {
                                                width: parent.width / 2
                                                height: parent.height
                                                onClicked: dpadViewContainer.isTranslationMode = true
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "CART"
                                                    color: dpadViewContainer.isTranslationMode ? "black" : "white"
                                                    font.bold: true
                                                    font.pixelSize: dpadViewContainer.isFullScreen ? 14 : 11
                                                }
                                            }
                                            MouseArea {
                                                width: parent.width / 2
                                                height: parent.height
                                                onClicked: dpadViewContainer.isTranslationMode = false
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "JNT"
                                                    color: !dpadViewContainer.isTranslationMode ? "black" : "white"
                                                    font.bold: true
                                                    font.pixelSize: dpadViewContainer.isFullScreen ? 14 : 11
                                                }
                                            }
                                        }
                                    }

                                    // ==========================================
                                    // CARTESIAN D-PAD (RESIZED)
                                    // ==========================================
                                    Row {
                                        id: cartesianDpadRowFinalUnique
                                        visible: jogTab === "Cartesian"
                                        anchors.centerIn: parent
                                        spacing: dpadViewContainer.isFullScreen ? 60 : 40
                                        scale: dpadViewContainer.isFullScreen ? 1.0 : Math.min(1.2, dpadViewContainer.dynamicScale)

                                        Item {
                                            width: dpadViewContainer.isFullScreen ? 320 : 222
                                            height: dpadViewContainer.isFullScreen ? 320 : 222
                                            anchors.verticalCenter: parent.verticalCenter

                                            Item {
                                                id: centerHomeFinalUnique
                                                anchors.centerIn: parent
                                                width: dpadViewContainer.isFullScreen ? 90 : 58
                                                height: width
                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    anchors.verticalCenterOffset: 4
                                                    width: parent.width
                                                    height: parent.height
                                                    radius: width / 2
                                                    color: "#01579B"
                                                    visible: !homeMaFinalUnique.pressed
                                                }
                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    anchors.verticalCenterOffset: homeMaFinalUnique.pressed ? 4 : 0
                                                    width: parent.width
                                                    height: parent.height
                                                    radius: width / 2
                                                    color: "#0288D1"
                                                    Text {
                                                        text: "HOME"
                                                        color: "white"
                                                        font.bold: true
                                                        font.pixelSize: dpadViewContainer.isFullScreen ? 20 : 14
                                                        anchors.centerIn: parent
                                                    }
                                                }
                                                MouseArea {
                                                    id: homeMaFinalUnique
                                                    anchors.fill: parent
                                                    onClicked: robotController.triggerHome()
                                                }
                                            }

                                            JogBtn {
                                                anchors.bottom: centerHomeFinalUnique.top
                                                anchors.bottomMargin: dpadViewContainer.isFullScreen ? 20 : 14
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                width: dpadViewContainer.isFullScreen ? 100 : 68
                                                height: width
                                                text: dpadViewContainer.isTranslationMode ? "Y+" : "Ry+"
                                            }
                                            JogBtn {
                                                anchors.top: centerHomeFinalUnique.bottom
                                                anchors.topMargin: dpadViewContainer.isFullScreen ? 20 : 14
                                                anchors.horizontalCenter: parent.horizontalCenter
                                                width: dpadViewContainer.isFullScreen ? 100 : 68
                                                height: width
                                                text: dpadViewContainer.isTranslationMode ? "Y-" : "Ry-"
                                            }
                                            JogBtn {
                                                anchors.right: centerHomeFinalUnique.left
                                                anchors.rightMargin: dpadViewContainer.isFullScreen ? 20 : 14
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: dpadViewContainer.isFullScreen ? 100 : 68
                                                height: width
                                                text: dpadViewContainer.isTranslationMode ? "X-" : "Rx-"
                                            }
                                            JogBtn {
                                                anchors.left: centerHomeFinalUnique.right
                                                anchors.leftMargin: dpadViewContainer.isFullScreen ? 20 : 14
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: dpadViewContainer.isFullScreen ? 100 : 68
                                                height: width
                                                text: dpadViewContainer.isTranslationMode ? "X+" : "Rx+"
                                            }
                                        }

                                        Column {
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: dpadViewContainer.isFullScreen ? 50 : 40
                                            JogBtn {
                                                width: dpadViewContainer.isFullScreen ? 100 : 68
                                                height: width
                                                text: dpadViewContainer.isTranslationMode ? "Z+" : "Rz+"
                                            }
                                            JogBtn {
                                                width: dpadViewContainer.isFullScreen ? 100 : 68
                                                height: width
                                                text: dpadViewContainer.isTranslationMode ? "Z-" : "Rz-"
                                            }
                                        }
                                    }

                                    // ==========================================
                                    // JOINTS D-PAD (RESIZED)
                                    // ==========================================
                                    GridLayout {
                                        visible: jogTab === "Joints"
                                        anchors.centerIn: parent
                                        columns: dpadViewContainer.isFullScreen ? 1 : 3
                                        columnSpacing: dpadViewContainer.isFullScreen ? 0 : 60
                                        rowSpacing: dpadViewContainer.isFullScreen ? 25 : 40
                                        scale: dpadViewContainer.isFullScreen ? 1.0 : Math.min(1.2, dpadViewContainer.dynamicScale)

                                        readonly property int jSizeW: dpadViewContainer.isFullScreen ? 160 : 85
                                        readonly property int jSizeH: dpadViewContainer.isFullScreen ? 70 : 52

                                        GridLayout {
                                            columns: 3
                                            columnSpacing: 30
                                            rowSpacing: 10
                                            Text {
                                                text: "NEG"
                                                color: "#E53935"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 16 : 12
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            Text {
                                                text: "BASE"
                                                color: "#B0BEC5"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 16 : 12
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            Text {
                                                text: "POS"
                                                color: "#43A047"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 16 : 12
                                                Layout.alignment: Qt.AlignHCenter
                                            }

                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J1-"
                                            }
                                            Text {
                                                text: "J1"
                                                color: "white"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 22 : 16
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J1+"
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J2-"
                                            }
                                            Text {
                                                text: "J2"
                                                color: "white"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 22 : 16
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J2+"
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J3-"
                                            }
                                            Text {
                                                text: "J3"
                                                color: "white"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 22 : 16
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J3+"
                                            }
                                        }

                                        Rectangle {
                                            visible: !dpadViewContainer.isFullScreen
                                            width: 2
                                            height: 200
                                            color: "#3B3B50"
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        GridLayout {
                                            columns: 3
                                            columnSpacing: 30
                                            rowSpacing: 10
                                            Text {
                                                text: "NEG"
                                                color: "#E53935"
                                                font.bold: true
                                                font.pixelSize: 16
                                                Layout.alignment: Qt.AlignHCenter
                                                visible: dpadViewContainer.isFullScreen
                                            }
                                            Text {
                                                text: "WRIST"
                                                color: "#B0BEC5"
                                                font.bold: true
                                                font.pixelSize: 16
                                                Layout.alignment: Qt.AlignHCenter
                                                visible: dpadViewContainer.isFullScreen
                                            }
                                            Text {
                                                text: "POS"
                                                color: "#43A047"
                                                font.bold: true
                                                font.pixelSize: 16
                                                Layout.alignment: Qt.AlignHCenter
                                                visible: dpadViewContainer.isFullScreen
                                            }

                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J4-"
                                            }
                                            Text {
                                                text: "J4"
                                                color: "white"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 22 : 16
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J4+"
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J5-"
                                            }
                                            Text {
                                                text: "J5"
                                                color: "white"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 22 : 16
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J5+"
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J6-"
                                            }
                                            Text {
                                                text: "J6"
                                                color: "white"
                                                font.bold: true
                                                font.pixelSize: dpadViewContainer.isFullScreen ? 22 : 16
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            JogBtn {
                                                Layout.preferredWidth: parent.parent.jSizeW
                                                Layout.preferredHeight: parent.parent.jSizeH
                                                text: "J6+"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ==========================================
                    // PAGE 2: TABS & GRAPH (Right Scroll)
                    // ==========================================
                    PanelCard {
                        id: ioGraphPanelCard
                        width: topSwipeView.width
                        height: topSwipeView.height
                        clip: true

                        // --- FULL SCREEN STATE LOGIC ---
                        property bool isFullScreen: false

                        function maximize() {
                            isFullScreen = true;
                            ioGraphContentWrapper.parent = ioGraphPopupContentArea;
                            ioGraphFullScreenPopup.open();
                        }

                        function minimize() {
                            isFullScreen = false;
                            ioGraphContentWrapper.parent = ioGraphOriginalParent;
                            ioGraphFullScreenPopup.close();
                        }

                        // --- FULL SCREEN POPUP ---
                        Popup {
                            id: ioGraphFullScreenPopup
                            parent: rightPanel
                            anchors.centerIn: parent
                            width: rightPanel.width * 0.98
                            height: rightPanel.height * 0.98
                            modal: false
                            focus: true
                            closePolicy: Popup.NoAutoClose

                            background: Item {
                                // Dynamic colored border matching active tab
                                Rectangle {
                                    anchors.fill: parent
                                    color: footerStack.currentIndex === 0 ? "#4CAF50" : "#2196F3"
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 3
                                    color: "#1e1e2e"
                                }
                            }

                            contentItem: ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 3
                                spacing: 0

                                // Professional Modal Header
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 65
                                    color: "#1f2633"
                                    border.color: "#3B3B50"
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 20
                                        anchors.rightMargin: 15
                                        spacing: 0

                                        Text {
                                            text: (footerStack.currentIndex === 0 ? "🔌 IO MODULES" : "📈 REAL-TIME GRAPH") + " (FULL VIEW)"
                                            color: "white"
                                            font.bold: true
                                            font.pixelSize: 18
                                            font.letterSpacing: 1.2
                                            Layout.fillWidth: true
                                        }

                                        // Close Button (Matching existing tactile UI)
                                        Button {
                                            id: closeIoGraphBtn
                                            text: "CLOSE"
                                            Layout.preferredHeight: 40
                                            Layout.preferredWidth: 110
                                            property color baseColor: "#F44336"

                                            background: Item {
                                                anchors.fill: parent
                                                Rectangle {
                                                    anchors.fill: parent
                                                    radius: 4
                                                    color: Qt.darker(closeIoGraphBtn.baseColor, 1.8)
                                                    visible: !closeIoGraphBtn.pressed
                                                }
                                                Rectangle {
                                                    anchors.fill: parent
                                                    anchors.bottomMargin: closeIoGraphBtn.pressed ? 0 : 4
                                                    radius: 4
                                                    border.color: Qt.darker(closeIoGraphBtn.baseColor, 1.4)
                                                    border.width: 1
                                                    gradient: Gradient {
                                                        GradientStop {
                                                            position: 0.0
                                                            color: closeIoGraphBtn.hovered ? Qt.lighter(closeIoGraphBtn.baseColor, 1.25) : Qt.lighter(closeIoGraphBtn.baseColor, 1.15)
                                                        }
                                                        GradientStop {
                                                            position: 1.0
                                                            color: closeIoGraphBtn.hovered ? closeIoGraphBtn.baseColor : Qt.darker(closeIoGraphBtn.baseColor, 1.1)
                                                        }
                                                    }
                                                }
                                            }
                                            contentItem: Item {
                                                anchors.fill: parent
                                                Text {
                                                    text: "CLOSE"
                                                    color: "white"
                                                    font.bold: true
                                                    font.pixelSize: 14
                                                    anchors.centerIn: parent
                                                    anchors.verticalCenterOffset: closeIoGraphBtn.pressed ? 4 : 0
                                                    style: Text.Raised
                                                    styleColor: Qt.darker(closeIoGraphBtn.baseColor, 1.8)
                                                }
                                            }
                                            onClicked: ioGraphPanelCard.minimize()
                                        }
                                    }
                                }

                                // Container for reparented dynamic content
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    color: "#efebe7"
                                    Item {
                                        id: ioGraphPopupContentArea
                                        anchors.fill: parent
                                    }
                                }
                            }
                        }

                        // --- ORIGINAL CONTAINER & CONTENT ---
                        Item {
                            id: ioGraphOriginalParent
                            anchors.fill: parent

                            Item {
                                id: ioGraphContentWrapper
                                anchors.fill: parent

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 0

                                    // 1. Footer Tab Bar
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 35
                                        color: "#1e1e2d"

                                        RowLayout {
                                            anchors.fill: parent
                                            spacing: 0

                                            ComboBox {
                                                id: footerViewSelector
                                                Layout.preferredWidth: 200
                                                Layout.fillHeight: true

                                                model: appWindow.currentUserRole === "Admin" ? ["🔌 IO Card", "📈 Graph"] : ["🔌 IO Card"]
                                                currentIndex: footerStack.currentIndex

                                                onActivated: function (index) {
                                                    footerStack.currentIndex = index;
                                                }

                                                background: Rectangle {
                                                    color: footerViewSelector.pressed ? "#2a2a3d" : "transparent"
                                                    border.color: "transparent"
                                                }

                                                contentItem: Text {
                                                    text: footerViewSelector.currentText
                                                    color: typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6"
                                                    font.bold: true
                                                    font.pixelSize: 14
                                                    verticalAlignment: Text.AlignVCenter
                                                    leftPadding: 15
                                                }

                                                indicator: Text {
                                                    text: "▼"
                                                    color: typeof textSec !== "undefined" ? textSec : "#aaaaaa"
                                                    font.pixelSize: 10
                                                    anchors.right: parent.right
                                                    anchors.rightMargin: 15
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }

                                                popup: Popup {
                                                    y: footerViewSelector.height
                                                    width: footerViewSelector.width
                                                    implicitHeight: contentItem.implicitHeight
                                                    padding: 1

                                                    contentItem: ListView {
                                                        clip: true
                                                        implicitHeight: contentHeight
                                                        model: footerViewSelector.popup.visible ? footerViewSelector.delegateModel : null
                                                        currentIndex: footerViewSelector.highlightedIndex
                                                    }

                                                    background: Rectangle {
                                                        color: "#1e1e2d"
                                                        border.color: typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6"
                                                        border.width: 1
                                                    }
                                                }

                                                delegate: ItemDelegate {
                                                    width: footerViewSelector.width
                                                    height: 35
                                                    highlighted: footerViewSelector.highlightedIndex === index

                                                    contentItem: Text {
                                                        text: modelData
                                                        color: highlighted ? (typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6") : "#ffffff"
                                                        font.bold: highlighted
                                                        font.pixelSize: 13
                                                        verticalAlignment: Text.AlignVCenter
                                                        leftPadding: 15
                                                    }

                                                    background: Rectangle {
                                                        color: highlighted ? "#2a2a3d" : "transparent"
                                                    }
                                                }
                                            }

                                            // Push to right
                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            // ---> NEW MAXIMIZE BUTTON <---
                                            Button {
                                                id: fullScreenIoGraphBtn
                                                visible: !ioGraphPanelCard.isFullScreen
                                                Layout.preferredHeight: 35
                                                Layout.preferredWidth: 42
                                                hoverEnabled: true

                                                ToolTip.visible: hovered
                                                ToolTip.delay: 400
                                                ToolTip.text: "Full View"

                                                background: Item {
                                                    anchors.fill: parent
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        radius: 2
                                                        color: "#999999"
                                                        visible: !fullScreenIoGraphBtn.pressed
                                                    }
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        anchors.bottomMargin: fullScreenIoGraphBtn.pressed ? 0 : 3
                                                        radius: 2
                                                        color: fullScreenIoGraphBtn.pressed ? "#BCBCBC" : "#E0E0E0"
                                                        border.color: "#A0A0A0"
                                                        border.width: 1
                                                    }
                                                }
                                                contentItem: Text {
                                                    text: "🔍"
                                                    font.pixelSize: 14
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                    anchors.verticalCenterOffset: fullScreenIoGraphBtn.pressed ? 1 : -1
                                                }
                                                onClicked: ioGraphPanelCard.maximize()
                                            }
                                        }
                                    }

                                    // 2. Footer Content Area
                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                        StackLayout {
                                            id: footerStack
                                            anchors.fill: parent
                                            // Index 0 is IO Card, Index 1 is Graph
                                            currentIndex: 0

                                            Connections {
                                                target: appWindow
                                                function onCurrentUserRoleChanged() {
                                                    // Force the stack back to Tab 0 (IO Card)
                                                    footerStack.currentIndex = 0;

                                                    // Force the dropdown selector to match
                                                    if (typeof footerViewSelector !== "undefined") {
                                                        footerViewSelector.currentIndex = 0;
                                                    }
                                                }
                                            }

                                            // --- TAB 0: IO Card / IO View ---
                                            Rectangle {
                                                id: ioTabRoot
                                                color: "#efebe7" // Restored old background color
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true

                                                // The Professional White Card Wrapper
                                                Rectangle {
                                                    anchors.fill: parent
                                                    anchors.margins: ioGraphPanelCard.isFullScreen ? 0 : 15 // Strip margin in Full Screen
                                                    color: "white"
                                                    border.color: "#bfbfbf"
                                                    border.width: 1
                                                    radius: 6

                                                    ScrollView {
                                                        id: ioTabScroll
                                                        anchors.fill: parent
                                                        anchors.margins: 10
                                                        clip: true

                                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                                        contentWidth: ioTabMain.implicitWidth
                                                        contentHeight: ioTabMain.implicitHeight

                                                        // PERFECT CENTERING WRAPPER
                                                        Item {
                                                            width: Math.max(ioTabScroll.availableWidth, ioTabMain.implicitWidth)
                                                            height: Math.max(ioTabScroll.availableHeight, ioTabMain.implicitHeight)

                                                            ColumnLayout {
                                                                id: ioTabMain
                                                                anchors.centerIn: parent // Centers the entire IO block beautifully
                                                                spacing: 25

                                                                // --- DIGITAL INPUTS CARD ---
                                                                IOCard {
                                                                    title: "Digital Inputs (DI 1-16)"
                                                                    accentColor: "#4CAF50"
                                                                    Layout.preferredWidth: Math.max(800, ioTabScroll.availableWidth - 40)
                                                                    Layout.preferredHeight: 140

                                                                    Item {
                                                                        anchors.fill: parent
                                                                        RowLayout {
                                                                            id: rowDI
                                                                            anchors.centerIn: parent
                                                                            spacing: 15
                                                                            scale: parent.width < implicitWidth ? (parent.width - 20) / implicitWidth : 1.0

                                                                            Repeater {
                                                                                model: 16
                                                                                IOLamp {
                                                                                    label: (index + 1).toString()
                                                                                    active: (robotController.digitalInputVal & (1 << index)) !== 0
                                                                                }
                                                                            }
                                                                        }
                                                                    }
                                                                }

                                                                // --- DIGITAL OUTPUTS CARD ---
                                                                IOCard {
                                                                    title: "Digital Outputs (DO 1-16)"
                                                                    accentColor: "#2196F3"
                                                                    Layout.preferredWidth: Math.max(800, ioTabScroll.availableWidth - 40)
                                                                    Layout.preferredHeight: 140

                                                                    Item {
                                                                        anchors.fill: parent
                                                                        RowLayout {
                                                                            id: rowDO
                                                                            anchors.centerIn: parent
                                                                            spacing: 15
                                                                            scale: parent.width < implicitWidth ? (parent.width - 20) / implicitWidth : 1.0

                                                                            Repeater {
                                                                                model: 16
                                                                                IOLamp {
                                                                                    label: (index + 1).toString()
                                                                                    active: (robotController.digitalOutputVal & (1 << index)) !== 0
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

                                            // --- TAB 1: Graph ---
                                            Rectangle {
                                                color: "#efebe7"
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true

                                                // The Professional White Card Wrapper
                                                Rectangle {
                                                    anchors.fill: parent
                                                    anchors.margins: ioGraphPanelCard.isFullScreen ? 0 : 15 // Strip margin in Full Screen
                                                    color: "white"
                                                    border.color: "#bfbfbf"
                                                    border.width: 1
                                                    radius: 6

                                                    ScrollView {
                                                        id: graphTabScroll
                                                        anchors.fill: parent
                                                        anchors.margins: 10
                                                        clip: true

                                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                                        contentWidth: graphTabMain.implicitWidth
                                                        contentHeight: graphTabMain.implicitHeight

                                                        // PERFECT CENTERING WRAPPER
                                                        Item {
                                                            width: Math.max(graphTabScroll.availableWidth, graphTabMain.implicitWidth)
                                                            height: Math.max(graphTabScroll.availableHeight, graphTabMain.implicitHeight)

                                                            ColumnLayout {
                                                                id: graphTabMain
                                                                anchors.centerIn: parent
                                                                spacing: 15

                                                                // Top Controls
                                                                Rectangle {
                                                                    Layout.preferredWidth: Math.max(800, graphTabScroll.availableWidth - 40)
                                                                    Layout.preferredHeight: 50
                                                                    color: "white"
                                                                    radius: 4
                                                                    border.color: "#D6D6D6"
                                                                    border.width: 1

                                                                    RowLayout {
                                                                        anchors.fill: parent
                                                                        anchors.margins: 8
                                                                        spacing: 15

                                                                        Button {
                                                                            text: "▶ START GRAPH"
                                                                            Layout.preferredWidth: 130
                                                                            Layout.fillHeight: true
                                                                            background: Rectangle {
                                                                                color: parent.pressed ? Qt.darker("#4CAF50", 1.2) : (parent.hovered ? Qt.lighter("#4CAF50", 1.1) : "#4CAF50")
                                                                                radius: 3
                                                                            }
                                                                            contentItem: Text {
                                                                                text: parent.text
                                                                                color: "white"
                                                                                font.bold: true
                                                                                font.pixelSize: 12
                                                                                horizontalAlignment: Text.AlignHCenter
                                                                                verticalAlignment: Text.AlignVCenter
                                                                            }
                                                                            onClicked: robotController.setGraphRunning(true)
                                                                        }

                                                                        Button {
                                                                            text: "■ STOP GRAPH"
                                                                            Layout.preferredWidth: 130
                                                                            Layout.fillHeight: true
                                                                            background: Rectangle {
                                                                                color: parent.pressed ? Qt.darker("#F44336", 1.2) : (parent.hovered ? Qt.lighter("#F44336", 1.1) : "#F44336")
                                                                                radius: 3
                                                                            }
                                                                            contentItem: Text {
                                                                                text: parent.text
                                                                                color: "white"
                                                                                font.bold: true
                                                                                font.pixelSize: 12
                                                                                horizontalAlignment: Text.AlignHCenter
                                                                                verticalAlignment: Text.AlignVCenter
                                                                            }
                                                                            onClicked: robotController.setGraphRunning(false)
                                                                        }

                                                                        Rectangle {
                                                                            Layout.preferredWidth: 1
                                                                            Layout.fillHeight: true
                                                                            color: "#E0E0E0"
                                                                        }

                                                                        Text {
                                                                            text: "SELECT AXIS:"
                                                                            font.bold: true
                                                                            font.pixelSize: 12
                                                                            color: "#555555"
                                                                        }

                                                                        CompactComboBox {
                                                                            id: graphSelector
                                                                            Layout.preferredWidth: 160
                                                                            Layout.fillHeight: true
                                                                            model: ["All-axis", "X-axis", "Y-axis", "Z-axis", "J1-axis", "J2-axis", "J3-axis", "J4-axis", "J5-axis", "J6-axis"]
                                                                        }

                                                                        Item {
                                                                            Layout.fillWidth: true
                                                                        }
                                                                    }
                                                                }

                                                                // Interactive Chart Container
                                                                Rectangle {
                                                                    id: chartContainer
                                                                    Layout.preferredWidth: Math.max(800, graphTabScroll.availableWidth - 40)
                                                                    // Dynamically scales the height on the screen, minimum of 400px
                                                                    Layout.preferredHeight: Math.max(400, graphTabScroll.availableHeight - 80)
                                                                    color: "white"
                                                                    radius: 4
                                                                    border.color: "#999999"
                                                                    border.width: 1
                                                                    clip: true

                                                                    property bool autoScroll: true

                                                                    ChartView {
                                                                        id: realtimeChart
                                                                        anchors.fill: parent
                                                                        margins.top: 0
                                                                        margins.bottom: 0
                                                                        margins.left: 10
                                                                        margins.right: 15
                                                                        antialiasing: true
                                                                        theme: ChartView.ChartThemeLight
                                                                        backgroundColor: "transparent"
                                                                        legend.visible: false

                                                                        ValueAxis {
                                                                            id: axisX
                                                                            min: -6
                                                                            max: 0
                                                                            titleText: "Time [s]"
                                                                            titleFont.bold: true
                                                                            labelsFont.pixelSize: 12
                                                                            labelFormat: "%.2f"
                                                                            gridVisible: true
                                                                            gridLineColor: "#757575"
                                                                            tickCount: 7
                                                                            minorGridVisible: true
                                                                            minorGridLineColor: "#C0C0C0"
                                                                            minorTickCount: 4
                                                                        }
                                                                        ValueAxis {
                                                                            id: axisY
                                                                            min: -360
                                                                            max: 360
                                                                            titleText: "deg / mm"
                                                                            titleFont.bold: true
                                                                            labelsFont.pixelSize: 12
                                                                            labelFormat: "%.1f"
                                                                            gridVisible: true
                                                                            gridLineColor: "#757575"
                                                                            tickCount: 7
                                                                            minorGridVisible: true
                                                                            minorGridLineColor: "#C0C0C0"
                                                                            minorTickCount: 3
                                                                        }

                                                                        LineSeries {
                                                                            id: lineX
                                                                            name: "X-axis"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#D32F2F"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "X-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineY
                                                                            name: "Y-axis"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#1976D2"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "Y-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineZ
                                                                            name: "Z-axis"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#388E3C"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "Z-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineJ1
                                                                            name: "J1"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#7B1FA2"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "J1-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineJ2
                                                                            name: "J2"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#FBC02D"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "J2-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineJ3
                                                                            name: "J3"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#0097A7"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "J3-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineJ4
                                                                            name: "J4"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#E64A19"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "J4-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineJ5
                                                                            name: "J5"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#5D4037"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "J5-axis"
                                                                        }
                                                                        LineSeries {
                                                                            id: lineJ6
                                                                            name: "J6"
                                                                            axisX: axisX
                                                                            axisY: axisY
                                                                            color: "#455A64"
                                                                            width: 2
                                                                            visible: graphSelector.currentText === "All-axis" || graphSelector.currentText === "J6-axis"
                                                                        }

                                                                        MouseArea {
                                                                            anchors.fill: parent
                                                                            acceptedButtons: Qt.LeftButton
                                                                            property int lastX: 0
                                                                            property int lastY: 0
                                                                            onWheel: wheel => {
                                                                                chartContainer.autoScroll = false;
                                                                                let zoomFactor = wheel.angleDelta.y > 0 ? 0.8 : 1.25;
                                                                                let xRange = axisX.max - axisX.min;
                                                                                let yRange = axisY.max - axisY.min;
                                                                                let xCenter = (axisX.max + axisX.min) / 2;
                                                                                let yCenter = (axisY.max + axisY.min) / 2;
                                                                                axisX.min = xCenter - (xRange * zoomFactor) / 2;
                                                                                axisX.max = xCenter + (xRange * zoomFactor) / 2;
                                                                                axisY.min = yCenter - (yRange * zoomFactor) / 2;
                                                                                axisY.max = yCenter + (yRange * zoomFactor) / 2;
                                                                            }
                                                                            onPressed: mouse => {
                                                                                lastX = mouse.x;
                                                                                lastY = mouse.y;
                                                                            }
                                                                            onPositionChanged: mouse => {
                                                                                if (pressed) {
                                                                                    chartContainer.autoScroll = false;
                                                                                    let dx = mouse.x - lastX;
                                                                                    let dy = mouse.y - lastY;
                                                                                    let xRange = axisX.max - axisX.min;
                                                                                    let yRange = axisY.max - axisY.min;
                                                                                    let xShift = (dx / realtimeChart.plotArea.width) * xRange;
                                                                                    let yShift = (dy / realtimeChart.plotArea.height) * yRange;
                                                                                    axisX.min -= xShift;
                                                                                    axisX.max -= xShift;
                                                                                    axisY.min += yShift;
                                                                                    axisY.max += yShift;
                                                                                    lastX = mouse.x;
                                                                                    lastY = mouse.y;
                                                                                }
                                                                            }
                                                                        }
                                                                    }

                                                                    ColumnLayout {
                                                                        anchors.top: parent.top
                                                                        anchors.right: parent.right
                                                                        anchors.margins: 10
                                                                        spacing: 6
                                                                        z: 10

                                                                        FloatingBtn {
                                                                            iconStr: "+"
                                                                            onClicked: {
                                                                                chartContainer.autoScroll = false;
                                                                                let xRange = axisX.max - axisX.min;
                                                                                let yRange = axisY.max - axisY.min;
                                                                                let xCenter = (axisX.max + axisX.min) / 2;
                                                                                let yCenter = (axisY.max + axisY.min) / 2;
                                                                                axisX.min = xCenter - (xRange * 0.8) / 2;
                                                                                axisX.max = xCenter + (xRange * 0.8) / 2;
                                                                                axisY.min = yCenter - (yRange * 0.8) / 2;
                                                                                axisY.max = yCenter + (yRange * 0.8) / 2;
                                                                            }
                                                                        }
                                                                        FloatingBtn {
                                                                            iconStr: "−"
                                                                            onClicked: {
                                                                                chartContainer.autoScroll = false;
                                                                                let xRange = axisX.max - axisX.min;
                                                                                let yRange = axisY.max - axisY.min;
                                                                                let xCenter = (axisX.max + axisX.min) / 2;
                                                                                let yCenter = (axisY.max + axisY.min) / 2;
                                                                                axisX.min = xCenter - (xRange * 1.25) / 2;
                                                                                axisX.max = xCenter + (xRange * 1.25) / 2;
                                                                                axisY.min = yCenter - (yRange * 1.25) / 2;
                                                                                axisY.max = yCenter + (yRange * 1.25) / 2;
                                                                            }
                                                                        }
                                                                        FloatingBtn {
                                                                            iconStr: "⟲"
                                                                            onClicked: {
                                                                                chartContainer.autoScroll = true;
                                                                                axisY.min = -360;
                                                                                axisY.max = 360;
                                                                                if (lineX.count > 0) {
                                                                                    let latestT = lineX.at(lineX.count - 1).x;
                                                                                    axisX.max = latestT;
                                                                                    axisX.min = latestT - 6;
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
                    Layout.preferredHeight: rightPanel.height * 0.6 * 0.95
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 0

                        // =========================================================
                        // 1. View Selector Bar (Middle)
                        // =========================================================
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 35
                            color: "#1e1e2d"

                            RowLayout {
                                anchors.fill: parent
                                spacing: 0

                                // --- MAIN VIEW SELECTOR (Standard Tabs) ---
                                ComboBox {
                                    id: viewSelector
                                    Layout.preferredWidth: 200
                                    Layout.fillHeight: true

                                    model: appWindow.currentUserRole === "Operator" ? ["🗂️ Programs File"] : ["🗂️ Programs File", "📊 Data Variable", "🚧 IO"]

                                    // Safely map the StackLayout index back to the ComboBox index
                                    currentIndex: {
                                        let stackIdx = middleStack.currentIndex;
                                        let targetText = "🗂️ Programs File";

                                        if (stackIdx === 3)
                                            targetText = "📊 Data Variable";
                                        else if (stackIdx === 4)
                                            targetText = "🚧 IO";

                                        let idx = model.indexOf(targetText);
                                        return idx !== -1 ? idx : -1; // Return -1 if we are in a Settings Tab
                                    }

                                    // If we are in a settings tab (index -1), display this placeholder text
                                    displayText: currentIndex === -1 ? "⚙️ Advanced Settings..." : currentText

                                    // Safely map the ComboBox selection to the absolute StackLayout index
                                    onActivated: function (index) {
                                        let selectedText = model[index];
                                        if (selectedText === "🗂️ Programs File")
                                            middleStack.currentIndex = 0;
                                        else if (selectedText === "📊 Data Variable")
                                            middleStack.currentIndex = 3;
                                        else if (selectedText === "🚧 IO")
                                            middleStack.currentIndex = 4;
                                    }

                                    background: Rectangle {
                                        color: viewSelector.pressed ? "#2a2a3d" : "transparent"
                                        border.color: "transparent"
                                    }

                                    contentItem: Text {
                                        text: viewSelector.displayText
                                        color: typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6"
                                        font.bold: true
                                        font.pixelSize: 14
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 15
                                    }

                                    indicator: Text {
                                        text: "▼"
                                        color: typeof textSec !== "undefined" ? textSec : "#aaaaaa"
                                        font.pixelSize: 10
                                        anchors.right: parent.right
                                        anchors.rightMargin: 15
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    popup: Popup {
                                        y: viewSelector.height
                                        width: viewSelector.width
                                        implicitHeight: contentItem.implicitHeight
                                        padding: 1

                                        contentItem: ListView {
                                            clip: true
                                            implicitHeight: contentHeight
                                            model: viewSelector.popup.visible ? viewSelector.delegateModel : null
                                            currentIndex: viewSelector.highlightedIndex
                                        }

                                        background: Rectangle {
                                            color: "#1e1e2d"
                                            border.color: typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6"
                                            border.width: 1
                                        }
                                    }

                                    delegate: ItemDelegate {
                                        width: viewSelector.width
                                        height: 35
                                        highlighted: viewSelector.highlightedIndex === index

                                        contentItem: Text {
                                            text: modelData
                                            color: highlighted ? (typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6") : "#ffffff"
                                            font.bold: highlighted
                                            font.pixelSize: 13
                                            verticalAlignment: Text.AlignVCenter
                                            leftPadding: 15
                                        }

                                        background: Rectangle {
                                            color: highlighted ? "#2a2a3d" : "transparent"
                                        }
                                    }
                                }

                                // Pushes the settings icon all the way to the right
                                Item {
                                    Layout.fillWidth: true
                                }

                                // --- ADVANCED SETTINGS ICON MENU (Top Right) ---
                                Rectangle {
                                    visible: appWindow.currentUserRole === "Admin" // <--- ADD THIS LINE
                                    Layout.preferredWidth: settingsContent.implicitWidth + 30
                                    Layout.preferredHeight: 35

                                    color: settingsMouseArea.pressed || settingsPopup.opened ? "#2a2a3d" : "transparent"
                                    radius: 3

                                    RowLayout {
                                        id: settingsContent
                                        anchors.centerIn: parent
                                        spacing: 8

                                        Text {
                                            text: "⚙️"
                                            font.pixelSize: 15
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        Text {
                                            text: "SETTINGS"
                                            color: typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6"
                                            font.bold: true
                                            font.pixelSize: 13
                                            font.letterSpacing: 0.5
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        Text {
                                            text: "▼"
                                            color: typeof textSec !== "undefined" ? textSec : "#aaaaaa"
                                            font.pixelSize: 9
                                            Layout.alignment: Qt.AlignVCenter
                                        }
                                    }

                                    MouseArea {
                                        id: settingsMouseArea
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: settingsPopup.open()
                                    }

                                    Popup {
                                        id: settingsPopup
                                        y: parent.height
                                        x: -width + parent.width // Align right edge to the button
                                        width: 180
                                        padding: 4
                                        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                        background: Rectangle {
                                            color: "#1e1e2d"
                                            border.color: typeof primaryColor !== "undefined" ? primaryColor : "#64b5f6"
                                            border.width: 1
                                            radius: 2
                                        }

                                        contentItem: ColumnLayout {
                                            spacing: 2

                                            SettingsMenuBtn {
                                                text: "🎯 Encoder Offset"
                                                onClicked: {
                                                    middleStack.currentIndex = 1;
                                                    settingsPopup.close();
                                                }
                                            }
                                            SettingsMenuBtn {
                                                text: "⚙️ Motion Settings" // Maps to your Settings View
                                                onClicked: {
                                                    middleStack.currentIndex = 2;
                                                    settingsPopup.close();
                                                }
                                            }
                                            SettingsMenuBtn {
                                                text: "🛠️ Mech Settings"
                                                onClicked: {
                                                    middleStack.currentIndex = 5;
                                                    settingsPopup.close();
                                                }
                                            }
                                            // --- MOVED DIAGNOSTICS HERE ---
                                            SettingsMenuBtn {
                                                text: "⚠️ Error Pos"
                                                onClicked: {
                                                    middleStack.currentIndex = 6;
                                                    settingsPopup.close();
                                                }
                                            }
                                            SettingsMenuBtn {
                                                text: "🌐 Ether Cat"
                                                onClicked: {
                                                    middleStack.currentIndex = 7;
                                                    settingsPopup.close();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // =========================================================
                        // 2. Content Area (Middle)
                        // =========================================================
                        StackLayout {
                            id: middleStack

                            // Security Fallback: Always default to Tab 0 if role changes
                            currentIndex: 0

                            // <--- ADD THIS ENTIRE CONNECTIONS BLOCK --->
                            Connections {
                                target: appWindow
                                function onCurrentUserRoleChanged() {
                                    // 1. Force the stack back to the safe Tab 0 (Programs File)
                                    middleStack.currentIndex = 0;

                                    // 2. Force the dropdown menu to match Tab 0
                                    if (typeof viewSelector !== "undefined") {
                                        viewSelector.currentIndex = 0;
                                    }

                                    // 3. Clean up any weird Full Screen / Staging views the Admin left open
                                    programsFileTab.activeFullScreen = "none";
                                    programsFileTab.bottomSectionVisible = false;
                                    programsFileTab.viewMode = appWindow.currentUserRole === "Operator" ? "right" : "none";
                                }
                            }
                            // <----------------------------------------->

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            // --- TAB 0: Programs File (Integrated View) ---
                            Rectangle {
                                id: programsFileTab
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                // =========================================================
                                // 1. STATE PROPERTIES & FULL SCREEN LOGIC
                                // =========================================================
                                property string viewMode: appWindow.currentUserRole === "Operator" ? "right" : "none"
                                property string activeFullScreen: "none" // "none", "left", "right", "all"

                                property bool bottomSectionVisible: false
                                property string bottomSectionMode: "staging" // "staging", "grid"

                                function maximizeLeft() {
                                    activeFullScreen = "left";
                                    leftPanelLayout.parent = fullScreenContainer;
                                    fullScreenPopup.open();
                                }

                                function maximizeRight() {
                                    activeFullScreen = "right";
                                    rightPanelLayout.parent = fullScreenContainer;
                                    fullScreenPopup.open();
                                }

                                function maximizeAll() {
                                    activeFullScreen = "all";
                                    allTablesWrapper.parent = fullScreenContainer;
                                    fullScreenPopup.open();
                                }

                                function minimize() {
                                    if (activeFullScreen === "left") {
                                        leftPanelLayout.parent = leftWrapper;
                                    } else if (activeFullScreen === "right") {
                                        rightPanelLayout.parent = rightWrapper;
                                    } else if (activeFullScreen === "all") {
                                        allTablesWrapper.parent = originalTablesParent;
                                    }
                                    activeFullScreen = "none";
                                    fullScreenPopup.close();
                                }

                                // =========================================================
                                // MASTER COLUMN LAYOUT
                                // =========================================================
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 15

                                    // =========================================================
                                    // TOP WORKSPACE TOOLBAR (VIEW CONTROLS)
                                    // =========================================================
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 60
                                        color: "white"
                                        border.color: "#bfbfbf"
                                        border.width: 1
                                        radius: 6

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            spacing: 15

                                            Text {
                                                text: "WORKSPACE VIEWS:"
                                                color: "#555555"
                                                font.bold: true
                                                font.pixelSize: 13
                                                font.letterSpacing: 1
                                                Layout.leftMargin: 10
                                            }

                                            // --- 1. TP Table Toggle (Hidden for Operator) ---
                                            CircularIconBtn {
                                                visible: appWindow.currentUserRole !== "Operator"
                                                hoverText: (programsFileTab.viewMode === "left" || programsFileTab.viewMode === "split") ? "Hide TP Points Table" : "Show TP Points Table"
                                                baseColor: (programsFileTab.viewMode === "left" || programsFileTab.viewMode === "split") ? "#4CAF50" : "#BDBDBD"
                                                pathData: icons.document
                                                onClicked: {
                                                    if (programsFileTab.viewMode === "none")
                                                        programsFileTab.viewMode = "left";
                                                    else if (programsFileTab.viewMode === "right")
                                                        programsFileTab.viewMode = "split";
                                                    else if (programsFileTab.viewMode === "left")
                                                        programsFileTab.viewMode = "none";
                                                    else if (programsFileTab.viewMode === "split")
                                                        programsFileTab.viewMode = "right";
                                                }
                                            }

                                            // --- 2. PRG Table Toggle (Visible to All) ---
                                            CircularIconBtn {
                                                hoverText: (programsFileTab.viewMode === "right" || programsFileTab.viewMode === "split") ? "Hide PRG Table" : "Show PRG Table"
                                                baseColor: (programsFileTab.viewMode === "right" || programsFileTab.viewMode === "split") ? "#2196F3" : "#BDBDBD"
                                                pathData: icons.page
                                                onClicked: {
                                                    if (programsFileTab.viewMode === "none")
                                                        programsFileTab.viewMode = "right";
                                                    else if (programsFileTab.viewMode === "left")
                                                        programsFileTab.viewMode = "split";
                                                    else if (programsFileTab.viewMode === "right")
                                                        programsFileTab.viewMode = "none";
                                                    else if (programsFileTab.viewMode === "split")
                                                        programsFileTab.viewMode = "left";
                                                }
                                            }

                                            // --- 3. Staging Section Toggle (Hidden for Operator) ---
                                            CircularIconBtn {
                                                visible: appWindow.currentUserRole !== "Operator"
                                                hoverText: programsFileTab.bottomSectionVisible ? "Hide Bottom Section" : "Show Bottom Section"
                                                baseColor: programsFileTab.bottomSectionVisible ? "#FF9800" : "#BDBDBD"
                                                pathData: icons.target
                                                onClicked: programsFileTab.bottomSectionVisible = !programsFileTab.bottomSectionVisible
                                            }

                                            // --- 4. DYNAMIC SWAP BUTTON (Appears only when Bottom Section is visible) ---
                                            CircularIconBtn {
                                                visible: programsFileTab.bottomSectionVisible
                                                hoverText: programsFileTab.bottomSectionMode === "staging" ? "Switch to Control Grid" : "Switch to Staging Table"
                                                baseColor: programsFileTab.bottomSectionMode === "staging" ? "#E91E63" : "#9C27B0"
                                                pathData: icons.settings
                                                onClicked: programsFileTab.bottomSectionMode = (programsFileTab.bottomSectionMode === "staging" ? "grid" : "staging")
                                            }

                                            // =========================================================
                                            // SPACER: Moves everything below this line to the RIGHT
                                            // =========================================================
                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            // --- 5. UPDATED: FULL SCREEN ALL BUTTON (Industrial Gray) ---
                                            Button {
                                                id: fullScreenAllBtn
                                                visible: (programsFileTab.viewMode !== "none" || programsFileTab.bottomSectionVisible)
                                                Layout.preferredHeight: 38
                                                Layout.preferredWidth: 42
                                                hoverEnabled: true

                                                ToolTip.visible: hovered
                                                ToolTip.delay: 400
                                                ToolTip.text: "Full View"

                                                background: Item {
                                                    anchors.fill: parent
                                                    // 3D Shadow Lip
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        radius: 4
                                                        color: "#999999"
                                                        visible: !fullScreenAllBtn.pressed
                                                    }
                                                    // Main Surface
                                                    Rectangle {
                                                        anchors.fill: parent
                                                        anchors.bottomMargin: fullScreenAllBtn.pressed ? 0 : 4
                                                        radius: 4
                                                        // Removed Hover White effect: Now stays gray on hover, turns dark gray on click
                                                        color: fullScreenAllBtn.pressed ? "#BCBCBC" : "#E0E0E0"
                                                        border.color: "#A0A0A0"
                                                        border.width: 1
                                                    }
                                                }

                                                contentItem: Text {
                                                    text: "🔍"
                                                    font.pixelSize: 20
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                    anchors.verticalCenterOffset: fullScreenAllBtn.pressed ? 2 : -2
                                                }
                                                onClicked: programsFileTab.maximizeAll()
                                            }
                                        }
                                    }

                                    // =========================================================
                                    // PROFESSIONAL EMPTY STATE PLACEHOLDER
                                    // =========================================================
                                    Rectangle {
                                        visible: programsFileTab.viewMode === "none" && !programsFileTab.bottomSectionVisible
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        color: "white"
                                        border.color: "#bfbfbf"
                                        border.width: 1
                                        radius: 6

                                        ColumnLayout {
                                            anchors.centerIn: parent
                                            spacing: 15

                                            Text {
                                                text: "🗂️"
                                                font.pixelSize: 48
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            Text {
                                                text: "NO ACTIVE TABLES DISPLAYED"
                                                color: "#8888AA"
                                                font.bold: true
                                                font.pixelSize: 18
                                                font.letterSpacing: 2
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            Text {
                                                text: "Click the circular toggles in the top toolbar to view TP Points or PRG Instructions."
                                                color: "#B0BEC5"
                                                font.pixelSize: 14
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                        }
                                    }

                                    // =========================================================
                                    // MASTER TABLES WRAPPER (For "Full Screen All")
                                    // =========================================================
                                    Item {
                                        id: originalTablesParent
                                        visible: programsFileTab.viewMode !== "none" || programsFileTab.bottomSectionVisible
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                        ColumnLayout {
                                            id: allTablesWrapper
                                            anchors.fill: parent
                                            spacing: 15

                                            // --- TOP & MIDDLE SECTION: DATA TABLES ---
                                            // Changed from RowLayout to ColumnLayout for Top/Middle stacking
                                            ColumnLayout {
                                                id: programsMainCol
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                visible: programsFileTab.viewMode !== "none"
                                                spacing: 15

                                                // =========================================================
                                                // TOP SIDE: TABLE 1 (TP POINTS)
                                                // =========================================================
                                                Item {
                                                    id: leftWrapper
                                                    visible: (programsFileTab.viewMode === "split" || programsFileTab.viewMode === "left")
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    Layout.preferredHeight: 1 // Distributes height equally with PRG table

                                                    ColumnLayout {
                                                        id: leftPanelLayout
                                                        anchors.fill: parent
                                                        spacing: 10

                                                        // --- TABLE 1: TP POINT DATA ---
                                                        Rectangle {
                                                            id: leftTableContainer
                                                            Layout.fillWidth: true
                                                            Layout.fillHeight: true
                                                            color: "white"
                                                            border.color: "#bfbfbf"
                                                            border.width: 1
                                                            clip: true

                                                            property int colWidthSNo: 50
                                                            property int colWidthName: 120
                                                            property int colWidthValue: 200
                                                            property int colWidthDeg: 200
                                                            property int colWidthTool: 150
                                                            property int colWidthFrame: 150
                                                            property int totalContentWidth: colWidthSNo + colWidthName + colWidthValue + colWidthDeg + colWidthTool + colWidthFrame

                                                            // --- HEADER ---
                                                            Rectangle {
                                                                id: tpHeader
                                                                height: 35
                                                                width: parent.width
                                                                color: "#e0e0e0"
                                                                z: 2
                                                                border.color: "#a0a0a0"
                                                                border.width: 1
                                                                clip: true

                                                                Row {
                                                                    height: parent.height
                                                                    x: -tpListView.contentX
                                                                    spacing: 0

                                                                    Repeater {
                                                                        model: ["S.No", "Name", "Value", "Deg", "Tool", "Frame"]
                                                                        Rectangle {
                                                                            height: parent.height
                                                                            width: {
                                                                                if (index === 0)
                                                                                    return leftTableContainer.colWidthSNo;
                                                                                if (index === 1)
                                                                                    return leftTableContainer.colWidthName;
                                                                                if (index === 2)
                                                                                    return leftTableContainer.colWidthValue;
                                                                                if (index === 3)
                                                                                    return leftTableContainer.colWidthDeg;
                                                                                if (index === 4)
                                                                                    return leftTableContainer.colWidthTool;
                                                                                return leftTableContainer.colWidthFrame;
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

                                                            // --- WINDOW CONTROLS (Top Right) ---
                                                            Item {
                                                                anchors.right: parent.right
                                                                anchors.top: parent.top
                                                                width: 42
                                                                height: 35
                                                                z: 10
                                                                visible: programsFileTab.activeFullScreen !== "left" && programsFileTab.activeFullScreen !== "all"

                                                                Button {
                                                                    id: fullScreenLeftBtn
                                                                    anchors.fill: parent
                                                                    hoverEnabled: true

                                                                    // --- HOVER TEXT ---
                                                                    ToolTip.visible: hovered
                                                                    ToolTip.delay: 400
                                                                    ToolTip.text: "Tp F-View"

                                                                    background: Item {
                                                                        anchors.fill: parent
                                                                        Rectangle {
                                                                            anchors.fill: parent
                                                                            radius: 2
                                                                            color: "#999999"
                                                                            visible: !fullScreenLeftBtn.pressed
                                                                        }
                                                                        Rectangle {
                                                                            anchors.fill: parent
                                                                            anchors.bottomMargin: fullScreenLeftBtn.pressed ? 0 : 3
                                                                            radius: 2
                                                                            color: fullScreenLeftBtn.pressed ? "#BCBCBC" : "#E0E0E0"
                                                                            border.color: "#A0A0A0"
                                                                            border.width: 1
                                                                        }
                                                                    }

                                                                    contentItem: Text {
                                                                        text: "🔍"
                                                                        font.pixelSize: 14
                                                                        horizontalAlignment: Text.AlignHCenter
                                                                        verticalAlignment: Text.AlignVCenter
                                                                        anchors.verticalCenterOffset: fullScreenLeftBtn.pressed ? 1 : -1
                                                                    }
                                                                    onClicked: programsFileTab.maximizeLeft()
                                                                }
                                                            }
                                                            // --- DATA LIST ---
                                                            ListView {
                                                                id: tpListView
                                                                anchors.top: tpHeader.bottom
                                                                anchors.bottom: parent.bottom
                                                                anchors.left: parent.left
                                                                anchors.right: parent.right
                                                                clip: true
                                                                focus: true
                                                                currentIndex: -1

                                                                model: robotController.tpPointData

                                                                property real savedContentY: 0
                                                                property int savedIndex: -1
                                                                property bool restoreRequested: false

                                                                // --- SELECTION PROPERTIES ---
                                                                property var selectedTpIndices: []
                                                                property bool multiSelectEnabled: false

                                                                // ==========================================
                                                                // ✅ ADD THIS: PREVIEW TRIGGER LOGIC
                                                                // ==========================================
                                                                function triggerPreview() {
                                                                    if (robotController.tpRunModeName === "MOVB") {

                                                                        // ---> CHANGE THIS LINE TO > 2 <---
                                                                        if (selectedTpIndices.length > 2) {
                                                                            robotController.previewTpSequence(selectedTpIndices, robotController.tpRunModeName);
                                                                        } else {
                                                                            // If they have 2 or fewer points, clear the preview (it's invalid for a curve)
                                                                            robotController.purpleLine.clear();
                                                                            robotController.waypoints.clear();
                                                                        }
                                                                    } else {
                                                                        robotController.purpleLine.clear();
                                                                        robotController.waypoints.clear();
                                                                    }
                                                                }

                                                                function saveScrollState() {
                                                                    savedContentY = contentY;
                                                                    savedIndex = currentIndex;
                                                                    restoreRequested = true;
                                                                }

                                                                Connections {
                                                                    target: robotController
                                                                    function onTpPointDataChanged() {
                                                                        if (tpListView.restoreRequested) {
                                                                            Qt.callLater(function () {
                                                                                tpListView.contentY = tpListView.savedContentY;
                                                                                if (tpListView.savedIndex >= 0) {
                                                                                    tpListView.currentIndex = tpListView.savedIndex;
                                                                                }
                                                                                tpListView.restoreRequested = false;
                                                                            });
                                                                        }
                                                                    }
                                                                }

                                                                contentWidth: leftTableContainer.totalContentWidth
                                                                flickableDirection: Flickable.HorizontalAndVerticalFlick
                                                                boundsBehavior: Flickable.StopAtBounds

                                                                ScrollBar.vertical: ScrollBar {
                                                                    policy: ScrollBar.AlwaysOn
                                                                }
                                                                ScrollBar.horizontal: ScrollBar {
                                                                    policy: ScrollBar.AlwaysOn
                                                                    height: 10
                                                                }

                                                                Text {
                                                                    anchors.centerIn: parent
                                                                    text: "Please insert TP files"
                                                                    font.pixelSize: 18
                                                                    font.italic: true
                                                                    color: "#888888"
                                                                    visible: tpListView.count === 0
                                                                }
                                                                delegate: Rectangle {
                                                                    width: leftTableContainer.totalContentWidth
                                                                    height: Math.max(50, valueText.implicitHeight + 20, degText.implicitHeight + 20)

                                                                    // UPDATED: Dynamically switch color behavior based on the CheckBox
                                                                    color: {
                                                                        if (tpListView.multiSelectEnabled) {
                                                                            return tpListView.selectedTpIndices.includes(index) ? "#bbdefb" : (index % 2 === 0 ? "#ffffff" : "#f9f9f9");
                                                                        } else {
                                                                            return ListView.isCurrentItem ? "#64b5f6" : (index % 2 === 0 ? "#ffffff" : "#f9f9f9");
                                                                        }
                                                                    }
                                                                    border.color: "#e0e0e0"
                                                                    border.width: 1

                                                                    MouseArea {
                                                                        anchors.fill: parent
                                                                        onClicked: {
                                                                            tpListView.currentIndex = index;
                                                                            robotController.selectTpPoint(index);

                                                                            // UPDATED: Conditional logic based on CheckBox
                                                                            if (tpListView.multiSelectEnabled) {
                                                                                let temp = tpListView.selectedTpIndices.slice();
                                                                                let idx = temp.indexOf(index);
                                                                                if (idx > -1) {
                                                                                    temp.splice(idx, 1); // Deselect
                                                                                } else {
                                                                                    temp.push(index);    // Select
                                                                                }
                                                                                tpListView.selectedTpIndices = temp;
                                                                            } else {
                                                                                // If single-select, clear the array and only hold this one
                                                                                tpListView.selectedTpIndices = [index];
                                                                            }
                                                                        }
                                                                    }
                                                                    Row {
                                                                        anchors.fill: parent
                                                                        spacing: 0

                                                                        Item {
                                                                            width: leftTableContainer.colWidthSNo
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: index + 1
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: leftTableContainer.colWidthName
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.name
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: leftTableContainer.colWidthValue
                                                                            height: parent.height
                                                                            Text {
                                                                                id: valueText
                                                                                anchors.centerIn: parent
                                                                                text: modelData.value
                                                                                font.pixelSize: 16
                                                                                font.family: "Monospace"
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
                                                                        Item {
                                                                            width: leftTableContainer.colWidthDeg
                                                                            height: parent.height
                                                                            Text {
                                                                                id: degText
                                                                                anchors.centerIn: parent
                                                                                text: modelData.deg
                                                                                font.pixelSize: 16
                                                                                font.family: "Monospace"
                                                                                // --- UPDATED FOR MULTI-LINE ALIGNMENT ---
                                                                                wrapMode: Text.Wrap // Allows a, b, c to wrap to new lines
                                                                                width: parent.width - 4 // Constrains width to force the wrap
                                                                                horizontalAlignment: Text.AlignHCenter
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: leftTableContainer.colWidthTool
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.tool
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: leftTableContainer.colWidthFrame
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.frame
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                    }
                                                                }

                                                                // =========================================================
                                                                // INDUSTRIAL SMOOTH-SCROLL TO TOP (TP TABLE)
                                                                // =========================================================
                                                                Rectangle {
                                                                    id: tpScrollToTopBtn
                                                                    width: 42
                                                                    height: 42
                                                                    radius: 6 // Industrial rounded-square look
                                                                    color: "#1A1A2E" // Deep panel background
                                                                    border.color: tpScrollArea.containsMouse ? "#B2FF59" : "#69F0AE" // Matches TP Pill
                                                                    border.width: 2
                                                                    z: 100

                                                                    // Fade in smoothly when scrolled down
                                                                    opacity: tpListView.contentY > 100 ? (tpScrollArea.containsMouse ? 1.0 : 0.8) : 0.0
                                                                    visible: opacity > 0

                                                                    Behavior on opacity {
                                                                        NumberAnimation {
                                                                            duration: 200
                                                                        }
                                                                    }

                                                                    anchors.bottom: parent.bottom
                                                                    anchors.bottomMargin: 25
                                                                    anchors.right: parent.right
                                                                    anchors.rightMargin: 25

                                                                    Text {
                                                                        anchors.centerIn: parent
                                                                        text: "▲"
                                                                        color: tpScrollArea.containsMouse ? "#B2FF59" : "#69F0AE"
                                                                        font.pixelSize: 14
                                                                        anchors.verticalCenterOffset: -1
                                                                    }

                                                                    // Smooth scrolling animation
                                                                    NumberAnimation {
                                                                        id: tpSmoothScrollAnim
                                                                        target: tpListView
                                                                        property: "contentY"
                                                                        to: 0 // Scrolls back to the absolute top
                                                                        duration: 400 // 400ms duration
                                                                        easing.type: Easing.OutCubic // Starts fast, slows down at the top
                                                                    }

                                                                    MouseArea {
                                                                        id: tpScrollArea
                                                                        anchors.fill: parent
                                                                        cursorShape: Qt.PointingHandCursor
                                                                        hoverEnabled: true
                                                                        onClicked: {
                                                                            tpSmoothScrollAnim.start();
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }

                                                        // --- LEFT ACTION BUTTONS ---
                                                        RowLayout {
                                                            Layout.fillWidth: true
                                                            Layout.preferredHeight: 45
                                                            spacing: 12

                                                            CircularIconBtn {
                                                                hoverText: "TP Mode (" + robotController.tpRunModeName + ")"
                                                                baseColor: btnBlue
                                                                pathData: icons.settings
                                                                onClicked: tpMode.open()

                                                                Popup {
                                                                    id: tpMode
                                                                    y: -height - 10
                                                                    x: 0
                                                                    width: 150
                                                                    padding: 5
                                                                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                                                    background: Rectangle {
                                                                        color: panelBg
                                                                        border.color: borderColor
                                                                        radius: 0
                                                                    }

                                                                    contentItem: ColumnLayout {
                                                                        spacing: 8

                                                                        TactileButton {
                                                                            text: "🎯 TP Mode"
                                                                            baseColor: btnBlue
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            onClicked: {
                                                                                robotController.setTpRunMode("Tp");
                                                                                tpMode.close();
                                                                            }
                                                                        }

                                                                        // ---> VISIBLE ONLY WHEN SINGLE-SELECT <---
                                                                        TactileButton {
                                                                            text: "🔄 MOVJ"
                                                                            baseColor: btnBlue
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            visible: !tpListView.multiSelectEnabled
                                                                            onClicked: {
                                                                                robotController.setTpRunMode("MOVJ");
                                                                                tpMode.close();
                                                                            }
                                                                        }

                                                                        // ---> VISIBLE ONLY WHEN SINGLE-SELECT <---
                                                                        TactileButton {
                                                                            text: "📏 MOVL"
                                                                            baseColor: btnBlue
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            visible: !tpListView.multiSelectEnabled
                                                                            onClicked: {
                                                                                robotController.setTpRunMode("MOVL");
                                                                                tpMode.close();
                                                                            }
                                                                        }

                                                                        // ---> VISIBLE ONLY WHEN SINGLE-SELECT <---
                                                                        TactileButton {
                                                                            text: "🤖 ABSJ"
                                                                            baseColor: btnBlue
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            visible: !tpListView.multiSelectEnabled
                                                                            onClicked: {
                                                                                robotController.setTpRunMode("ABSJ");
                                                                                tpMode.close();
                                                                            }
                                                                        }

                                                                        // ---> VISIBLE ONLY WHEN MULTI-SELECT IS CHECKED <---
                                                                        TactileButton {
                                                                            text: "〰️ MOV B (Cubic)"
                                                                            baseColor: btnBlue
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            visible: tpListView.multiSelectEnabled
                                                                            onClicked: {
                                                                                robotController.setTpRunMode("MOVB");
                                                                                tpMode.close();
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }

                                                            Rectangle {
                                                                Layout.preferredHeight: 30
                                                                Layout.preferredWidth: modeText.implicitWidth + 20
                                                                Layout.alignment: Qt.AlignVCenter
                                                                Layout.leftMargin: 5
                                                                color: "#2a2a3d"
                                                                border.color: btnBlue
                                                                border.width: 1
                                                                radius: 4
                                                                Text {
                                                                    id: modeText
                                                                    anchors.centerIn: parent
                                                                    text: "" + robotController.tpRunModeName
                                                                    color: "#E0E0E0"
                                                                    font.pixelSize: 11
                                                                    font.bold: true
                                                                    font.letterSpacing: 0.5
                                                                }
                                                            }

                                                            CircularIconBtn {
                                                                hoverText: "TP Actions Menu"
                                                                baseColor: "#9C27B0"
                                                                pathData: icons.document
                                                                onClicked: tpPopup.open()

                                                                Popup {
                                                                    id: tpPopup
                                                                    y: -height - 10
                                                                    x: 0
                                                                    width: 150
                                                                    padding: 5
                                                                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                                                    background: Rectangle {
                                                                        color: "#1E1E1E"
                                                                        border.color: "#444"
                                                                        radius: 0
                                                                    }

                                                                    contentItem: ColumnLayout {
                                                                        spacing: 8 // Slightly increased spacing to accommodate the 3D buttons

                                                                        TactileButton {
                                                                            text: "➕ Insert TP"
                                                                            baseColor: "#9C27B0"
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            onClicked: {
                                                                                tpListView.saveScrollState();
                                                                                robotController.insertTpPoint();
                                                                                tpPopup.close();
                                                                            }
                                                                        }

                                                                        TactileButton {
                                                                            text: "📝 Modify TP"
                                                                            baseColor: "#9C27B0"
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            onClicked: {
                                                                                if (tpListView.currentIndex >= 0) {
                                                                                    var item = robotController.tpPointData[tpListView.currentIndex];
                                                                                    modifyTpPopup.currentActualId = item.actual_id;
                                                                                    modName.text = item.name;

                                                                                    // Parse Cartesian from item.value ("x:... y:... z:... a:... b:... c:...")
                                                                                    var valParts = item.value.split(" ");
                                                                                    if (valParts.length >= 6) {
                                                                                        modX.text = valParts[0].replace("x:", "");
                                                                                        modY.text = valParts[1].replace("y:", "");
                                                                                        modZ.text = valParts[2].replace("z:", "");
                                                                                        modA.text = valParts[3].replace("a:", "");
                                                                                        modB.text = valParts[4].replace("b:", "");
                                                                                        modC.text = valParts[5].replace("c:", "");
                                                                                    }

                                                                                    // Parse Joints from item.deg ("j1:... j2:... j3:... j4:... j5:... j6:...")
                                                                                    var degParts = item.deg.split(" ");
                                                                                    if (degParts.length >= 6) {
                                                                                        modJ1.text = degParts[0].replace("j1:", "");
                                                                                        modJ2.text = degParts[1].replace("j2:", "");
                                                                                        modJ3.text = degParts[2].replace("j3:", "");
                                                                                        modJ4.text = degParts[3].replace("j4:", "");
                                                                                        modJ5.text = degParts[4].replace("j5:", "");
                                                                                        modJ6.text = degParts[5].replace("j6:", "");
                                                                                    }

                                                                                    tpPopup.close();
                                                                                    modifyTpPopup.open();
                                                                                }
                                                                            }
                                                                        }

                                                                        TactileButton {
                                                                            text: "🗑️ Delete TP"
                                                                            baseColor: "#FF5252"
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            onClicked: {
                                                                                if (tpListView.currentIndex >= 0) {
                                                                                    tpListView.saveScrollState();
                                                                                    robotController.deleteTpPoint(tpListView.currentIndex);
                                                                                    tpPopup.close();
                                                                                }
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }

                                                            Popup {
                                                                id: modifyTpPopup
                                                                anchors.centerIn: Overlay.overlay
                                                                width: 340
                                                                height: 520
                                                                modal: true
                                                                focus: true
                                                                closePolicy: Popup.CloseOnEscape

                                                                property int currentActualId: -1
                                                                property string editMode: "CART" // Tracks which set of values is being edited

                                                                background: Rectangle {
                                                                    color: "#1e1e2e"
                                                                    border.color: "#9C27B0"
                                                                    border.width: 2
                                                                }

                                                                contentItem: ColumnLayout {
                                                                    anchors.fill: parent
                                                                    anchors.margins: 20
                                                                    spacing: 12

                                                                    Text {
                                                                        text: "MODIFY TP"
                                                                        color: "white"
                                                                        font.bold: true
                                                                        font.pixelSize: 16
                                                                        Layout.alignment: Qt.AlignHCenter
                                                                    }

                                                                    Rectangle {
                                                                        Layout.fillWidth: true
                                                                        height: 1
                                                                        color: "#3f3f5f"
                                                                    }

                                                                    // Mode Switcher
                                                                    RowLayout {
                                                                        Layout.fillWidth: true
                                                                        spacing: 10
                                                                        TactileButton {
                                                                            text: "Cartesian"
                                                                            baseColor: modifyTpPopup.editMode === "CART" ? "#9C27B0" : "#444"
                                                                            Layout.fillWidth: true
                                                                            Layout.preferredHeight: 35
                                                                            onClicked: modifyTpPopup.editMode = "CART"
                                                                        }
                                                                        TactileButton {
                                                                            text: "Joints"
                                                                            baseColor: modifyTpPopup.editMode === "JOINT" ? "#9C27B0" : "#444"
                                                                            Layout.fillWidth: true
                                                                            Layout.preferredHeight: 35
                                                                            onClicked: modifyTpPopup.editMode = "JOINT"
                                                                        }
                                                                    }

                                                                    CustomTextField {
                                                                        id: modName
                                                                        placeholderText: "TP Name"
                                                                        Layout.fillWidth: true
                                                                    }

                                                                    // --- CARTESIAN FIELDS (Visible only when CART is selected) ---
                                                                    ColumnLayout {
                                                                        Layout.fillWidth: true
                                                                        visible: modifyTpPopup.editMode === "CART"
                                                                        spacing: 8

                                                                        RowLayout {
                                                                            CustomTextField {
                                                                                id: modX
                                                                                placeholderText: "X (mm)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modY
                                                                                placeholderText: "Y (mm)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modZ
                                                                                placeholderText: "Z (mm)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                        }
                                                                        RowLayout {
                                                                            CustomTextField {
                                                                                id: modA
                                                                                placeholderText: "A (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modB
                                                                                placeholderText: "B (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modC
                                                                                placeholderText: "C (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                        }
                                                                    }

                                                                    // --- JOINT FIELDS (Visible only when JOINT is selected) ---
                                                                    ColumnLayout {
                                                                        Layout.fillWidth: true
                                                                        visible: modifyTpPopup.editMode === "JOINT"
                                                                        spacing: 8

                                                                        RowLayout {
                                                                            CustomTextField {
                                                                                id: modJ1
                                                                                placeholderText: "J1 (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modJ2
                                                                                placeholderText: "J2 (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modJ3
                                                                                placeholderText: "J3 (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                        }
                                                                        RowLayout {
                                                                            CustomTextField {
                                                                                id: modJ4
                                                                                placeholderText: "J4 (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modJ5
                                                                                placeholderText: "J5 (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                            CustomTextField {
                                                                                id: modJ6
                                                                                placeholderText: "J6 (deg)"
                                                                                Layout.fillWidth: true
                                                                                validator: DoubleValidator {}
                                                                            }
                                                                        }
                                                                    }

                                                                    Item {
                                                                        Layout.fillHeight: true
                                                                    }

                                                                    RowLayout {
                                                                        Layout.fillWidth: true
                                                                        spacing: 10

                                                                        TactileButton {
                                                                            text: "✖️ Cancel"
                                                                            baseColor: "#F44336"
                                                                            Layout.fillWidth: true
                                                                            Layout.preferredHeight: 45
                                                                            onClicked: modifyTpPopup.close()
                                                                        }

                                                                        TactileButton {
                                                                            text: "✅ Confirm"
                                                                            baseColor: "#4CAF50"
                                                                            Layout.fillWidth: true
                                                                            Layout.preferredHeight: 45
                                                                            onClicked: {
                                                                                tpListView.saveScrollState();
                                                                                // Send ALL data, including the edit mode so the backend knows whether to run IK or FK
                                                                                robotController.handleModifyTp(modifyTpPopup.currentActualId, modName.text, modX.text, modY.text, modZ.text, modA.text, modB.text, modC.text, modJ1.text, modJ2.text, modJ3.text, modJ4.text, modJ5.text, modJ6.text, modifyTpPopup.editMode);
                                                                                modifyTpPopup.close();
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }

                                                            // ---> NEW CHECKBOX HERE <---
                                                            CheckBox {
                                                                id: multiSelectCheck
                                                                text: "Multi-Select"
                                                                checked: tpListView.multiSelectEnabled
                                                                Layout.alignment: Qt.AlignVCenter
                                                                font.pixelSize: 14
                                                                font.bold: true

                                                                onCheckedChanged: {
                                                                    tpListView.multiSelectEnabled = checked;
                                                                    if (!checked) {
                                                                        if (tpListView.currentIndex !== -1) {
                                                                            tpListView.selectedTpIndices = [tpListView.currentIndex];
                                                                        } else {
                                                                            tpListView.selectedTpIndices = [];
                                                                        }

                                                                        // ✅ ADD THESE TWO LINES: Wipe preview when closing multi-select
                                                                        robotController.purpleLine.clear();
                                                                        robotController.waypoints.clear();
                                                                    }
                                                                }
                                                            }

                                                            // ==========================================
                                                            // ✅ NEW: MANUAL PREVIEW BUTTON (Purple)
                                                            // ==========================================
                                                            CircularIconBtn {
                                                                id: previewBtn
                                                                hoverText: "Preview Trajectory"
                                                                baseColor: "#9C27B0" // Purple color
                                                                // Standard SVG path for an "Eye" / View icon
                                                                pathData: "M12,4.5C7,4.5 2.73,7.61 1,12c1.73,4.39 6,7.5 11,7.5s9.27,-3.11 11,-7.5c-1.73,-4.39 -6,-7.5 -11,-7.5zM12,17c-2.76,0 -5,-2.24 -5,-5s2.24,-5 5,-5 5,2.24 5,5 -2.24,5 -5,5zM12,9c-1.66,0 -3,1.34 -3,3s1.34,3 3,3 3,-1.34 3,-3 -1.34,-3 -3,-3z"

                                                                // Only show the preview button if Multi-Select is on AND they are in a Spline/Circle mode
                                                                visible: tpListView.multiSelectEnabled && (robotController.tpRunModeName === "MOVB")

                                                                onClicked: {
                                                                    console.log("[UI] Manual Preview Requested.");
                                                                    tpListView.triggerPreview();
                                                                }
                                                            }
                                                            // ==========================================

                                                            CircularIconBtn {
                                                                hoverText: "Run TP"
                                                                baseColor: btnGreen
                                                                pathData: icons.play
                                                                onClicked: {
                                                                    let currentMode = robotController.tpRunModeName;

                                                                    // UPDATED: Only run the spline sequence if Multi-Select is ON and a spline mode is active
                                                                    if (tpListView.multiSelectEnabled && currentMode === "MOVB") {
                                                                        if (tpListView.selectedTpIndices.length < 2) {
                                                                            console.log("QML: Spline requires at least 2 points selected.");
                                                                            return;
                                                                        }
                                                                        robotController.runTpSequence(tpListView.selectedTpIndices, currentMode);
                                                                    } else {
                                                                        // Standard Single-Point execution
                                                                        robotController.runTpPoint();
                                                                    }
                                                                }
                                                            }

                                                            // =========================================================
                                                            // TP MODIFIER (MATCHING PRG DYNAMIC INSERTER STYLING)
                                                            // =========================================================
                                                            Rectangle {
                                                                Layout.fillWidth: true
                                                                Layout.minimumWidth: 160
                                                                Layout.maximumWidth: 300 // Matches PRG width
                                                                Layout.preferredHeight: 38 // Matches PRG height
                                                                Layout.alignment: Qt.AlignVCenter
                                                                color: "#ffffff"
                                                                border.color: "#BDBDBD"
                                                                border.width: 1
                                                                radius: 0

                                                                // REMOVED clip: true so the dropdown menu doesn't get cut off
                                                                RowLayout {
                                                                    anchors.fill: parent
                                                                    spacing: 0

                                                                    // 1. Selector (Using CustomComboBox exactly like PRG)
                                                                    CustomComboBox {
                                                                        id: tpCmdSelector
                                                                        Layout.preferredWidth: 85
                                                                        Layout.minimumWidth: 65
                                                                        Layout.fillHeight: true
                                                                        model: ["Tp name"] // Just Tp name for now, add others later

                                                                        // ==========================================
                                                                        // ADD THIS: Forces the popup to open UPWARDS
                                                                        // ==========================================
                                                                        popup.y: -popup.height

                                                                        background: Rectangle {
                                                                            color: tpCmdSelector.pressed ? "#F0F0F0" : "transparent"
                                                                        }
                                                                        contentItem: Text {
                                                                            text: tpCmdSelector.currentText
                                                                            color: "#333333"
                                                                            font.bold: true
                                                                            font.pixelSize: 18
                                                                            verticalAlignment: Text.AlignVCenter
                                                                            horizontalAlignment: Text.AlignHCenter
                                                                        }
                                                                        indicator: Text {
                                                                            text: "▼"
                                                                            color: "#888888"
                                                                            font.pixelSize: 9
                                                                            anchors.right: parent.right
                                                                            anchors.rightMargin: 8
                                                                            anchors.verticalCenter: parent.verticalCenter
                                                                        }
                                                                        onActivated: {
                                                                            tpCmdInput.text = "";
                                                                        }
                                                                    }

                                                                    // Divider 1
                                                                    Rectangle {
                                                                        Layout.preferredWidth: 1
                                                                        Layout.fillHeight: true
                                                                        Layout.topMargin: 6
                                                                        Layout.bottomMargin: 6
                                                                        color: "#E0E0E0"
                                                                    }

                                                                    // 2. Input Field
                                                                    GridInput {
                                                                        id: tpCmdInput
                                                                        Layout.fillWidth: true
                                                                        Layout.minimumWidth: 35
                                                                        Layout.fillHeight: true
                                                                        placeholderText: "Val"
                                                                        font.bold: true
                                                                        font.pixelSize: 14
                                                                        color: "#111111"
                                                                        horizontalAlignment: TextInput.AlignHCenter
                                                                        verticalAlignment: TextInput.AlignVCenter
                                                                        readOnly: true
                                                                        background: Rectangle {
                                                                            color: "transparent"
                                                                        }

                                                                        MouseArea {
                                                                            anchors.fill: parent
                                                                            cursorShape: Qt.IBeamCursor
                                                                            onClicked: {
                                                                                tpCmdInput.forceActiveFocus();
                                                                                Qt.inputMethod.hide();
                                                                                appWindow.showKeypad(tpCmdInput);
                                                                            }
                                                                        }
                                                                    }

                                                                    // Divider 2
                                                                    Rectangle {
                                                                        Layout.preferredWidth: 1
                                                                        Layout.fillHeight: true
                                                                        Layout.topMargin: 6
                                                                        Layout.bottomMargin: 6
                                                                        color: "#E0E0E0"
                                                                    }

                                                                    // 3. Apply Button
                                                                    TactileButton {
                                                                        id: tpApplyBtn
                                                                        text: "APPLY"
                                                                        baseColor: tpCmdInput.text === "" ? "#FF5252" : btnGreen
                                                                        Layout.preferredWidth: 65
                                                                        Layout.minimumWidth: 50
                                                                        Layout.fillHeight: true
                                                                        Layout.margins: 2

                                                                        onClicked: {
                                                                            let cmd = tpCmdSelector.currentText;
                                                                            let val = tpCmdInput.text;

                                                                            if (val === "") {
                                                                                console.log("QML: Missing value for " + cmd);
                                                                                return;
                                                                            }

                                                                            if (cmd === "Tp name") {
                                                                                robotController.setTpPointName(val);
                                                                            }

                                                                            // Add your future combo options here later
                                                                            tpCmdInput.text = "";
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                            Item {
                                                                Layout.fillWidth: true
                                                            }
                                                        }
                                                    }
                                                }

                                                // =========================================================
                                                // MIDDLE SIDE: TABLE 2 (PROGRAM INSTRUCTIONS)
                                                // =========================================================
                                                Item {
                                                    id: rightWrapper
                                                    visible: programsFileTab.viewMode === "split" || programsFileTab.viewMode === "right"
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    Layout.preferredHeight: 1 // Distributes height equally with TP table

                                                    ColumnLayout {
                                                        id: rightPanelLayout
                                                        anchors.fill: parent
                                                        spacing: 10

                                                        // --- TABLE 2: PROGRAM FILES ---
                                                        Rectangle {
                                                            id: rightTableContainer
                                                            Layout.fillWidth: true
                                                            Layout.fillHeight: true
                                                            color: "white"
                                                            border.color: "#bfbfbf"
                                                            border.width: 1
                                                            clip: true

                                                            property int colWidthSNo: 50
                                                            property int colWidthInst: 80
                                                            property int colWidthName: 120
                                                            property int colWidthValue: 200
                                                            property int colWidthSpeed: 80
                                                            property int colWidthDeg: 80
                                                            property int colWidthRad: 80
                                                            property int colWidthTool: 100
                                                            property int colWidthFrame: 100
                                                            property int colWidthCom: 150
                                                            property int colWidthDist: 80
                                                            property int colWidthTime: 80
                                                            property int totalContentWidth: colWidthSNo + colWidthInst + colWidthName + colWidthValue + colWidthSpeed + colWidthDeg + colWidthRad + colWidthTool + colWidthFrame + colWidthCom + colWidthDist + colWidthTime

                                                            // --- HEADER ---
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
                                                                    x: -progListView.contentX
                                                                    spacing: 0

                                                                    Repeater {
                                                                        model: ["S.No", "Inst", "Name", "Value", "Speed", "Deg", "Rad", "Tool", "Frame", "Com", "Dist", "Time"]
                                                                        Rectangle {
                                                                            height: parent.height
                                                                            width: {
                                                                                if (index === 0)
                                                                                    return rightTableContainer.colWidthSNo;
                                                                                if (index === 1)
                                                                                    return rightTableContainer.colWidthInst;
                                                                                if (index === 2)
                                                                                    return rightTableContainer.colWidthName;
                                                                                if (index === 3)
                                                                                    return rightTableContainer.colWidthValue;
                                                                                if (index === 4)
                                                                                    return rightTableContainer.colWidthSpeed;
                                                                                if (index === 5)
                                                                                    return rightTableContainer.colWidthDeg;
                                                                                if (index === 6)
                                                                                    return rightTableContainer.colWidthRad;
                                                                                if (index === 7)
                                                                                    return rightTableContainer.colWidthTool;
                                                                                if (index === 8)
                                                                                    return rightTableContainer.colWidthFrame;
                                                                                if (index === 9)
                                                                                    return rightTableContainer.colWidthCom;
                                                                                if (index === 10)
                                                                                    return rightTableContainer.colWidthDist;
                                                                                return rightTableContainer.colWidthTime;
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

                                                            // --- WINDOW CONTROLS (Top Right) ---
                                                            Item {
                                                                anchors.right: parent.right
                                                                anchors.top: parent.top
                                                                width: 42
                                                                height: 35
                                                                z: 10
                                                                visible: programsFileTab.activeFullScreen !== "right" && programsFileTab.activeFullScreen !== "all"

                                                                Button {
                                                                    id: fullScreenRightBtn
                                                                    anchors.fill: parent
                                                                    hoverEnabled: true

                                                                    // --- HOVER TEXT ---
                                                                    ToolTip.visible: hovered
                                                                    ToolTip.delay: 400
                                                                    ToolTip.text: "Prg F-View"

                                                                    background: Item {
                                                                        anchors.fill: parent
                                                                        Rectangle {
                                                                            anchors.fill: parent
                                                                            radius: 2
                                                                            color: "#999999"
                                                                            visible: !fullScreenRightBtn.pressed
                                                                        }
                                                                        Rectangle {
                                                                            anchors.fill: parent
                                                                            anchors.bottomMargin: fullScreenRightBtn.pressed ? 0 : 3
                                                                            radius: 2
                                                                            color: fullScreenRightBtn.pressed ? "#BCBCBC" : "#E0E0E0"
                                                                            border.color: "#A0A0A0"
                                                                            border.width: 1
                                                                        }
                                                                    }

                                                                    contentItem: Text {
                                                                        text: "🔍"
                                                                        font.pixelSize: 14
                                                                        horizontalAlignment: Text.AlignHCenter
                                                                        verticalAlignment: Text.AlignVCenter
                                                                        anchors.verticalCenterOffset: fullScreenRightBtn.pressed ? 1 : -1
                                                                    }
                                                                    onClicked: programsFileTab.maximizeRight()
                                                                }
                                                            }
                                                            // --- DATA LIST ---
                                                            ListView {
                                                                id: progListView
                                                                anchors.top: progHeader.bottom
                                                                anchors.bottom: parent.bottom
                                                                anchors.left: parent.left
                                                                anchors.right: parent.right
                                                                clip: true
                                                                focus: true
                                                                currentIndex: -1

                                                                model: robotController.prProgramData

                                                                property real savedContentY: 0
                                                                property int savedIndex: -1
                                                                property bool restoreRequested: false

                                                                function saveScrollState() {
                                                                    savedContentY = contentY;
                                                                    savedIndex = currentIndex;
                                                                    restoreRequested = true;
                                                                }

                                                                Connections {
                                                                    target: robotController
                                                                    function onHighlightedInstructionChanged() {
                                                                        let hl_id = robotController.highlightedInstruction;
                                                                        if (hl_id < 0)
                                                                            return; // Ignore if no valid row is active

                                                                        // 1. Find the visual index matching the hardware ID
                                                                        let visualIndex = -1;
                                                                        for (var i = 0; i < progListView.count; i++) {
                                                                            // Check against your existing mapped prProgramData
                                                                            if (robotController.prProgramData[i].actual_id === hl_id) {
                                                                                visualIndex = i;
                                                                                break;
                                                                            }
                                                                        }

                                                                        // 2. Auto-scroll to it
                                                                        if (visualIndex !== -1) {
                                                                            // Turn off user manual scroll restore while auto-tracking
                                                                            progListView.restoreRequested = false;

                                                                            // Center it perfectly in the view (Professional tracking style)
                                                                            progListView.positionViewAtIndex(visualIndex, ListView.Center);
                                                                        }
                                                                    }
                                                                }

                                                                contentWidth: rightTableContainer.totalContentWidth
                                                                flickableDirection: Flickable.HorizontalAndVerticalFlick
                                                                boundsBehavior: Flickable.StopAtBounds

                                                                ScrollBar.vertical: ScrollBar {
                                                                    policy: ScrollBar.AlwaysOn
                                                                }
                                                                ScrollBar.horizontal: ScrollBar {
                                                                    policy: ScrollBar.AlwaysOn
                                                                    height: 10
                                                                }

                                                                Text {
                                                                    anchors.centerIn: parent
                                                                    text: "Please insert program files"
                                                                    font.pixelSize: 18
                                                                    font.italic: true
                                                                    color: "#888888"
                                                                    visible: progListView.count === 0
                                                                }

                                                                delegate: Rectangle {
                                                                    width: rightTableContainer.totalContentWidth
                                                                    height: 50 // Increased to 50 for professional spacing with larger fonts

                                                                    property bool isHighlighted: modelData.actual_id === robotController.highlightedInstruction

                                                                    color: isHighlighted ? "#FFF9C4" : (ListView.isCurrentItem ? "#64b5f6" : (index % 2 === 0 ? "#ffffff" : "#f9f9f9"))
                                                                    border.color: isHighlighted ? "#FBC02D" : "#e0e0e0"
                                                                    border.width: isHighlighted ? 2 : 1
                                                                    z: isHighlighted ? 2 : 1

                                                                    MouseArea {
                                                                        anchors.fill: parent
                                                                        onClicked: {
                                                                            progListView.currentIndex = index;
                                                                            robotController.selectProgramRow(index);
                                                                        }
                                                                    }

                                                                    Row {
                                                                        anchors.fill: parent
                                                                        spacing: 0

                                                                        Item {
                                                                            width: rightTableContainer.colWidthSNo
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: index + 1
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthInst
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.inst
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthName
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.name
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthValue
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.value
                                                                                font.pixelSize: 16
                                                                                font.family: "Monospace"
                                                                                wrapMode: Text.Wrap // Enabled multi-line wrap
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
                                                                        Item {
                                                                            width: rightTableContainer.colWidthSpeed
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.speed
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthDeg
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.deg !== undefined ? modelData.deg : "--"
                                                                                font.pixelSize: 16
                                                                                font.family: "Monospace"
                                                                                wrapMode: Text.Wrap // Enabled multi-line wrap for a,b,c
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
                                                                        Item {
                                                                            width: rightTableContainer.colWidthRad
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.rad
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthTool
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.tool
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthFrame
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.frame
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthCom
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: modelData.comt
                                                                                font.pixelSize: 14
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
                                                                        Item {
                                                                            width: rightTableContainer.colWidthDist
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: "--"
                                                                                font.pixelSize: 18
                                                                            }
                                                                            Rectangle {
                                                                                width: 1
                                                                                height: parent.height
                                                                                color: "#e0e0e0"
                                                                                anchors.right: parent.right
                                                                            }
                                                                        }
                                                                        Item {
                                                                            width: rightTableContainer.colWidthTime
                                                                            height: parent.height
                                                                            Text {
                                                                                anchors.centerIn: parent
                                                                                text: "--"
                                                                                font.pixelSize: 18
                                                                            }
                                                                        }
                                                                    }
                                                                }

                                                                // =========================================================
                                                                // INDUSTRIAL SMOOTH-SCROLL TO TOP (PRG TABLE)
                                                                // =========================================================
                                                                Rectangle {
                                                                    id: prgScrollToTopBtn
                                                                    width: 42
                                                                    height: 42
                                                                    radius: 6 // Industrial rounded-square look
                                                                    color: "#1A1A2E" // Deep panel background
                                                                    border.color: prgScrollArea.containsMouse ? "#80D8FF" : "#40C4FF" // Matches PRG Pill
                                                                    border.width: 2
                                                                    z: 100

                                                                    // Fade in smoothly when scrolled down
                                                                    opacity: progListView.contentY > 100 ? (prgScrollArea.containsMouse ? 1.0 : 0.8) : 0.0
                                                                    visible: opacity > 0

                                                                    Behavior on opacity {
                                                                        NumberAnimation {
                                                                            duration: 200
                                                                        }
                                                                    }

                                                                    anchors.bottom: parent.bottom
                                                                    anchors.bottomMargin: 25
                                                                    anchors.right: parent.right
                                                                    anchors.rightMargin: 25

                                                                    Text {
                                                                        anchors.centerIn: parent
                                                                        text: "▲"
                                                                        color: prgScrollArea.containsMouse ? "#80D8FF" : "#40C4FF"
                                                                        font.pixelSize: 14
                                                                        anchors.verticalCenterOffset: -1
                                                                    }

                                                                    // Smooth scrolling animation
                                                                    NumberAnimation {
                                                                        id: prgSmoothScrollAnim
                                                                        target: progListView
                                                                        property: "contentY"
                                                                        to: 0 // Scrolls back to the absolute top
                                                                        duration: 400 // 400ms duration
                                                                        easing.type: Easing.OutCubic // Starts fast, slows down at the top
                                                                    }

                                                                    MouseArea {
                                                                        id: prgScrollArea
                                                                        anchors.fill: parent
                                                                        cursorShape: Qt.PointingHandCursor
                                                                        hoverEnabled: true
                                                                        onClicked: {
                                                                            prgSmoothScrollAnim.start();
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }

                                                        // --- RIGHT ACTION BUTTONS ---
                                                        RowLayout {
                                                            Layout.fillWidth: true
                                                            Layout.preferredHeight: 45
                                                            spacing: 8

                                                            // RBAC: Disable Instruction Menu for Operator
                                                            CircularIconBtn {
                                                                visible: appWindow.currentUserRole !== "Operator"
                                                                hoverText: "Instruction Menu"
                                                                baseColor: btnPurple
                                                                pathData: icons.document
                                                                onClicked: instPopup.open()

                                                                Popup {
                                                                    id: instPopup
                                                                    y: -height - 10
                                                                    x: 0
                                                                    width: 170
                                                                    padding: 5
                                                                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                                                                    background: Rectangle {
                                                                        color: panelBg
                                                                        border.color: borderColor
                                                                        radius: 0
                                                                    }

                                                                    contentItem: ColumnLayout {
                                                                        spacing: 8 // Slightly increased for 3D buttons

                                                                        RowLayout {
                                                                            Layout.fillWidth: true
                                                                            spacing: 5

                                                                            CustomTextField {
                                                                                id: prgInsertIndexInput
                                                                                placeholderText: "S.No"
                                                                                Layout.preferredWidth: 45
                                                                                Layout.preferredHeight: 40 // Matches the button height for alignment
                                                                                readOnly: false
                                                                                validator: IntValidator {
                                                                                    bottom: 1
                                                                                }
                                                                            }

                                                                            TactileButton {
                                                                                text: "➕ Insert Inst"
                                                                                baseColor: btnPurple
                                                                                Layout.preferredHeight: 40
                                                                                Layout.fillWidth: true
                                                                                onClicked: {
                                                                                    let targetIndex = progListView.currentIndex;
                                                                                    if (prgInsertIndexInput.text !== "") {
                                                                                        targetIndex = parseInt(prgInsertIndexInput.text) - 1;
                                                                                    }
                                                                                    if (targetIndex >= 0) {
                                                                                        progListView.saveScrollState();
                                                                                        robotController.insertProgramInstructionAt(targetIndex);
                                                                                    }
                                                                                    prgInsertIndexInput.text = "";
                                                                                    instPopup.close();
                                                                                }
                                                                            }
                                                                        }

                                                                        TactileButton {
                                                                            text: "📝 Modify Inst"
                                                                            baseColor: btnPurple
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            onClicked: instPopup.close()
                                                                        }

                                                                        TactileButton {
                                                                            text: "🗑️ Delete Inst"
                                                                            baseColor: "#FF5252"
                                                                            Layout.preferredHeight: 40
                                                                            Layout.fillWidth: true
                                                                            onClicked: {
                                                                                if (progListView.currentIndex >= 0) {
                                                                                    progListView.saveScrollState();
                                                                                    robotController.deleteProgramInstruction();
                                                                                    instPopup.close();
                                                                                }
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }

                                                            CircularIconBtn {
                                                                hoverText: "Run Instruction"
                                                                baseColor: btnGreen
                                                                pathData: icons.play
                                                                onClicked: robotController.runProgram()
                                                            }

                                                            CircularIconBtn {
                                                                hoverText: "Calculate Trajectory"
                                                                baseColor: robotController.isCalculatingTrajectory ? "#F44336" : btnTeal
                                                                pathData: icons.calculator
                                                                onClicked: robotController.calculateTrajectory()
                                                            }

                                                            // =========================================================
                                                            // NEW: DYNAMIC SWAP BUTTON FOR "FULL SCREEN ALL" MODE
                                                            // =========================================================
                                                            CircularIconBtn {
                                                                visible: programsFileTab.bottomSectionVisible && programsFileTab.activeFullScreen === "all"
                                                                hoverText: programsFileTab.bottomSectionMode === "staging" ? "Switch to Control Grid" : "Switch to Staging Table"
                                                                baseColor: programsFileTab.bottomSectionMode === "staging" ? "#E91E63" : "#9C27B0"
                                                                pathData: icons.settings
                                                                onClicked: programsFileTab.bottomSectionMode = (programsFileTab.bottomSectionMode === "staging" ? "grid" : "staging")
                                                            }

                                                            // =========================================================
                                                            // OPERATOR EXCLUSIVE: OP PG DISPLAY
                                                            // =========================================================
                                                            RowLayout {
                                                                // UPDATED: Added the check for appWindow.currentUserRole === "Operator"
                                                                visible: appWindow.currentUserRole === "Operator" && programsFileTab.activeFullScreen !== "right" && programsFileTab.activeFullScreen !== "all"
                                                                Layout.preferredHeight: 38
                                                                Layout.maximumHeight: 38 // Stops vertical stretching for the row
                                                                Layout.alignment: Qt.AlignVCenter
                                                                Layout.fillWidth: false
                                                                Layout.fillHeight: false // Stops vertical stretching
                                                                spacing: 8

                                                                // New Pill Button
                                                                PillIconBtn {
                                                                    btnText: "Op Pg"
                                                                    baseColor: "#607D8B"
                                                                    pathData: icons.page
                                                                }

                                                                // Fixed Size Input Box
                                                                TextField {
                                                                    readOnly: true
                                                                    text: robotController.programCountOutput
                                                                    placeholderText: "0"
                                                                    Layout.preferredWidth: 50
                                                                    Layout.preferredHeight: 38 // MATCH THE BUTTON HEIGHT
                                                                    Layout.fillHeight: false // <-- FIX: TURN OFF FILL HEIGHT
                                                                    Layout.fillWidth: false
                                                                    horizontalAlignment: TextInput.AlignHCenter
                                                                    verticalAlignment: TextInput.AlignVCenter
                                                                    font.pixelSize: 16
                                                                    font.bold: true
                                                                    color: "#333333"
                                                                    background: Rectangle {
                                                                        color: "#e8e8e8"
                                                                        border.color: "#b0b0b0"
                                                                        radius: 4 // Explicitly set to half of 38 for a perfect pill shape
                                                                    }
                                                                }
                                                            }
                                                            // =========================================================
                                                            // DYNAMIC COMMAND INSERTER (UPDATED FOR PRG ONLY)
                                                            // =========================================================
                                                            Rectangle {
                                                                visible: appWindow.currentUserRole !== "Operator"
                                                                Layout.fillWidth: true
                                                                Layout.minimumWidth: 160
                                                                Layout.maximumWidth: 300
                                                                Layout.preferredHeight: 38
                                                                Layout.alignment: Qt.AlignVCenter
                                                                color: "#ffffff"
                                                                border.color: "#BDBDBD"
                                                                border.width: 1
                                                                radius: 0
                                                                clip: true

                                                                RowLayout {
                                                                    anchors.fill: parent
                                                                    spacing: 0

                                                                    // 1. Selector
                                                                    CustomComboBox {
                                                                        id: dynamicCmdSelector
                                                                        Layout.preferredWidth: 85
                                                                        Layout.minimumWidth: 65
                                                                        Layout.fillHeight: true
                                                                        // REMOVED "Tp name" FROM MODEL HERE:
                                                                        model: ["Com", "Delay", "Go to", "Loop", "Speed", "Ip Pg", "Radius", "AN ip"]

                                                                        background: Rectangle {
                                                                            color: dynamicCmdSelector.pressed ? "#F0F0F0" : "transparent"
                                                                        }
                                                                        contentItem: Text {
                                                                            text: dynamicCmdSelector.currentText
                                                                            color: "#333333"
                                                                            font.bold: true
                                                                            font.pixelSize: 18
                                                                            verticalAlignment: Text.AlignVCenter
                                                                            horizontalAlignment: Text.AlignHCenter
                                                                        }
                                                                        indicator: Text {
                                                                            text: "▼"
                                                                            color: "#888888"
                                                                            font.pixelSize: 9
                                                                            anchors.right: parent.right
                                                                            anchors.rightMargin: 8
                                                                            anchors.verticalCenter: parent.verticalCenter
                                                                        }
                                                                        onActivated: {
                                                                            dynamicCmdInput.text = "";
                                                                        }
                                                                    }

                                                                    // Divider 1
                                                                    Rectangle {
                                                                        Layout.preferredWidth: 1
                                                                        Layout.fillHeight: true
                                                                        Layout.topMargin: 6
                                                                        Layout.bottomMargin: 6
                                                                        color: "#E0E0E0"
                                                                    }

                                                                    // 2. Input Field
                                                                    GridInput {
                                                                        id: dynamicCmdInput
                                                                        Layout.fillWidth: true
                                                                        Layout.minimumWidth: 35
                                                                        Layout.fillHeight: true
                                                                        placeholderText: "Val"
                                                                        font.bold: true
                                                                        font.pixelSize: 14
                                                                        color: "#111111"
                                                                        horizontalAlignment: TextInput.AlignHCenter
                                                                        verticalAlignment: TextInput.AlignVCenter
                                                                        readOnly: true
                                                                        background: Rectangle {
                                                                            color: "transparent"
                                                                        }

                                                                        MouseArea {
                                                                            anchors.fill: parent
                                                                            cursorShape: Qt.IBeamCursor
                                                                            onClicked: {
                                                                                dynamicCmdInput.forceActiveFocus();
                                                                                Qt.inputMethod.hide();
                                                                                appWindow.showKeypad(dynamicCmdInput);
                                                                            }
                                                                        }
                                                                        onEditingFinished: {

                                                                            // Removed unused varInput logic
                                                                        }
                                                                    }

                                                                    // Divider 2
                                                                    Rectangle {
                                                                        Layout.preferredWidth: 1
                                                                        Layout.fillHeight: true
                                                                        Layout.topMargin: 6
                                                                        Layout.bottomMargin: 6
                                                                        color: "#E0E0E0"
                                                                    }

                                                                    // 3. Apply Button
                                                                    TactileButton {
                                                                        id: dynamicApplyBtn
                                                                        text: "APPLY"
                                                                        baseColor: dynamicCmdInput.text === "" ? "#FF5252" : btnGreen
                                                                        Layout.preferredWidth: 65
                                                                        Layout.minimumWidth: 50
                                                                        Layout.fillHeight: true
                                                                        Layout.margins: 2

                                                                        onClicked: {
                                                                            let cmd = dynamicCmdSelector.currentText;
                                                                            let val = dynamicCmdInput.text;

                                                                            if (val === "") {
                                                                                console.log("QML: Missing value for " + cmd);
                                                                                return;
                                                                            }

                                                                            // REMOVED "Tp name" LOGIC HERE:
                                                                            if (cmd === "Com") {
                                                                                robotController.setProgramComment(val);
                                                                            } else if (cmd === "Delay") {
                                                                                robotController.setDelay(val);
                                                                            } else if (cmd === "Go to") {
                                                                                robotController.setGoToProgram(val);
                                                                            } else if (cmd === "Loop") {
                                                                                robotController.setLoop(val);
                                                                            } else if (cmd === "Speed") {
                                                                                robotController.setProgramSpeed(val);
                                                                            } else if (cmd === "Ip Pg") {
                                                                                robotController.setProgramInput(val);
                                                                            } else if (cmd === "Radius") {

                                                                                // Handle Radius
                                                                            } else if (cmd === "AN ip") {

                                                                                // Handle AN ip
                                                                            }

                                                                            dynamicCmdInput.text = "";
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                            Item {
                                                                Layout.fillWidth: true
                                                            }
                                                        }
                                                    }
                                                }
                                            }

                                            // =========================================================
                                            // BOTTOM SECTION: STAGING TABLE & GRID INPUT CONTROLS
                                            // =========================================================
                                            Rectangle {
                                                visible: programsFileTab.bottomSectionVisible
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 130
                                                color: "#efebe7"
                                                border.color: "#bfbfbf"
                                                border.width: 1
                                                radius: 0
                                                clip: true

                                                StackLayout {
                                                    anchors.fill: parent
                                                    currentIndex: programsFileTab.bottomSectionMode === "staging" ? 0 : 1

                                                    // --- INDEX 0: EXISTING STAGING TABLE ---
                                                    Item {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true

                                                        ScrollView {
                                                            id: tableScrollView
                                                            anchors.fill: parent
                                                            anchors.margins: 5
                                                            clip: true

                                                            contentWidth: layoutContent.implicitWidth
                                                            contentHeight: parent.height

                                                            ScrollBar.horizontal.policy: ScrollBar.AlwaysOn
                                                            ScrollBar.vertical.policy: ScrollBar.AlwaysOff

                                                            ColumnLayout {
                                                                id: layoutContent
                                                                height: parent.height
                                                                width: Math.max(tableScrollView.width, implicitWidth)
                                                                spacing: 0

                                                                // --- HEADER ROW ---
                                                                RowLayout {
                                                                    spacing: 0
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
                                                                            txt: robotController.currentInstructionString
                                                                            w: 120
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingName1
                                                                            w: 220
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingValue1
                                                                            w: 220
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingDeg1
                                                                            w: 220
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingName2
                                                                            w: 100
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingValue2
                                                                            w: 100
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingDeg2
                                                                            w: 80
                                                                        }
                                                                        FooterCell {
                                                                            txt: robotController.stagingSpeed
                                                                            w: 80
                                                                        }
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
                                                                            txt: robotController.stagingComment
                                                                            w: 150
                                                                        }
                                                                    }
                                                                }

                                                                Item {
                                                                    Layout.fillHeight: true
                                                                    Layout.fillWidth: true
                                                                }
                                                            }
                                                        }
                                                    }

                                                    // --- INDEX 1: NEW CONTROL PANEL GRID ---
                                                    Item {
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true

                                                        // Outer border wrap matching the image
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 5
                                                            color: "transparent"
                                                            border.color: "#d0d0d0"
                                                            border.width: 1
                                                            radius: 4

                                                            GridLayout {
                                                                anchors.fill: parent
                                                                anchors.margins: 10
                                                                columns: 6
                                                                rowSpacing: 10
                                                                columnSpacing: 10

                                                                // ================= ROW 1 =================
                                                                CustomComboBox {
                                                                    model: ["Inst", "MOVJ", "MOVJ_dg", "MOVL", "MOVC", "MVLEX_Deg", "MVLEX_mm", "Pallet_Matrix", "Num_of_row", "Num_of_colm", "pos_add_x", "pos_add_y", "pos_add_z", "delay_ms", "go_to", "loop", "Start If", "End If", "Start-Con", "End-Con", "Wait", "DI-1", "DI-2", "DI-3", "DI-4", "DI-5", "DI-6", "DI-7", "DI-8", "DI-9", "DI-10", "DI-11", "DI-12", "DI-13", "DI-14", "DI-15", "DI-16", "DO-1", "DO-2", "DO-3", "DO-4", "DO-5", "DO-6", "DO-7", "DO-8", "DO-9", "DO-10", "DO-11", "DO-12", "DO-13", "DO-14", "DO-15", "DO-16", "AI-1", "AI-2", "AI-3", "AI-4", "AO-1", "AO-2", "AO-3", "AO-4", "DI-1 Chk", "DI-2 Chk", "DI-3 Chk", "DI-4 Chk", "DI-5 Chk", "DI-6 Chk", "DI-7 Chk", "DI-8 Chk", "DI-9 Chk", "DI-10 Chk", "DI-11 Chk", "DI-12 Chk", "DI-13 Chk", "DI-14 Chk", "DI-15 Chk", "DI-16 Chk", "DI-1 Un Chk", "DI-2 Un Chk", "DI-3 Un Chk", "DI-4 Un Chk", "DI-5 Un Chk", "DI-6 Un Chk", "DI-7 Un Chk", "DI-8 Un Chk", "DI-9 Un Chk", "DI-10 Un Chk", "DI-11 Un Chk", "DI-12 Un Chk", "DI-13 Un Chk", "DI-14 Un Chk", "DI-15 Un Chk", "DI-16 Un Chk", "= Assign", "== Equal", "!= Not Eql", "<", ">", "<=", ">=", "+", "-", "&", "stop", "Servo off"]
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100 // Relative width weight
                                                                    onActivated: index => {
                                                                        robotController.setInstructionType(currentText);
                                                                    }
                                                                }

                                                                CustomComboBox {
                                                                    model: ["Di-1", "D-1", "D-2", "D-3", "D-4", "D-5", "D-6", "D-7", "D-8", "D-9", "D-10", "D-11", "D-12", "D-13", "D-14", "D-15", "D-16"]
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                    onActivated: robotController.setDigi1(currentText)
                                                                }

                                                                CustomComboBox {
                                                                    model: ["Di-2", "D-1", "D-2", "D-3", "D-4", "D-5", "D-6", "D-7", "D-8", "D-9", "D-10", "D-11", "D-12", "D-13", "D-14", "D-15", "D-16"]
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                    onActivated: robotController.setDigi2(currentText)
                                                                }

                                                                ActionBtn {
                                                                    text: "H/L"
                                                                    baseColor: "#607D8B"
                                                                    pathData: ""
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                    onClicked: robotController.confirmHighLow()
                                                                }

                                                                ActionBtn {
                                                                    text: "Op Pg"
                                                                    baseColor: "#607D8B"
                                                                    pathData: icons.page
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                }

                                                                GridInput {
                                                                    id: opPgDisplay
                                                                    readOnly: true
                                                                    text: robotController.programCountOutput
                                                                    placeholderText: "0"
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 35 // Narrower column for the right edge
                                                                    background: Rectangle {
                                                                        color: "#e8e8e8"
                                                                        border.color: "#b0b0b0"
                                                                        radius: 2
                                                                    }
                                                                }

                                                                // ================= ROW 2 =================
                                                                CustomComboBox {
                                                                    model: ["Dig-state", "High", "Low"]
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                    onActivated: robotController.setHighLow(currentText)
                                                                }

                                                                CustomComboBox {
                                                                    model: ["Vr_1", "V-1", "V-2", "V-3", "V-4", "V-5", "V-6", "V-7", "V-8", "V-9", "V-10", "AI-1", "AI-2", "AI-3", "AI-4", "AO-1", "AO-2", "AO-3", "AO-4"]
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                    onActivated: robotController.setVariable1(currentText)
                                                                }

                                                                GridInput {
                                                                    id: varInput
                                                                    placeholderText: "0"
                                                                    readOnly: true
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100 // Same width as the combos above it
                                                                    background: Rectangle {
                                                                        color: "#ffffff"
                                                                        border.color: "#b0b0b0"
                                                                        radius: 2
                                                                    }
                                                                    MouseArea {
                                                                        anchors.fill: parent
                                                                        cursorShape: Qt.IBeamCursor
                                                                        onClicked: {
                                                                            varInput.forceActiveFocus();
                                                                            appWindow.showKeypad(varInput);
                                                                        }
                                                                    }
                                                                    onEditingFinished: {
                                                                        if (varInput.text !== "") {
                                                                            robotController.setVariableValue(varInput.text);
                                                                        }
                                                                    }
                                                                }

                                                                CustomComboBox {
                                                                    model: ["Vr_2", "V-1", "V-2", "V-3", "V-4", "V-5", "V-6", "V-7", "V-8", "V-9", "V-10", "AI-1", "AI-2", "AI-3", "AI-4", "AO-1", "AO-2", "AO-3", "AO-4"]
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                    onActivated: robotController.setVariable2(currentText)
                                                                }

                                                                ActionBtn {
                                                                    text: "AN op"
                                                                    baseColor: "#607D8B"
                                                                    pathData: icons.network
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 100
                                                                }

                                                                GridInput {
                                                                    placeholderText: "0"
                                                                    readOnly: true
                                                                    Layout.fillWidth: true
                                                                    Layout.fillHeight: true
                                                                    Layout.preferredWidth: 35 // Narrower column for the right edge
                                                                    background: Rectangle {
                                                                        color: "#e8e8e8"
                                                                        border.color: "#b0b0b0"
                                                                        radius: 2
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    // =========================================================
                                    // FULL SCREEN MODAL POPUP
                                    // =========================================================
                                    Popup {
                                        id: fullScreenPopup

                                        // Restricted to the Right Panel only, replacing the full overlay
                                        parent: rightPanel
                                        anchors.centerIn: parent

                                        width: rightPanel.width * 0.98
                                        height: rightPanel.height * 0.98

                                        modal: false
                                        focus: true
                                        closePolicy: Popup.NoAutoClose

                                        background: Rectangle {
                                            color: "#1e1e2e"
                                            border.color: programsFileTab.activeFullScreen === "left" ? btnBlue : programsFileTab.activeFullScreen === "right" ? btnPurple : "#E91E63"
                                            border.width: 2
                                            radius: 0
                                            clip: true
                                        }

                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 0

                                            // ==========================================
                                            // Professional Modal Header with Center Icons
                                            // ==========================================
                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 65 // Slightly taller for better touch-target and visibility
                                                color: "#27273A"
                                                border.color: "#3B3B50"
                                                border.width: 1

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 20
                                                    anchors.rightMargin: 10
                                                    spacing: 0

                                                    // 1. LEFT SECTION: View Title
                                                    Text {
                                                        color: textMain
                                                        font.bold: true
                                                        font.pixelSize: 20
                                                        font.letterSpacing: 1.5
                                                        Layout.preferredWidth: implicitWidth
                                                    }

                                                    // --- FIRST SPACER (Forces files to center) ---
                                                    Item {
                                                        Layout.fillWidth: true
                                                    }
                                                    // --- FILE NAME DISPLAY SECTION ---
                                                    RowLayout {
                                                        spacing: 20
                                                        // Visible only if some full screen mode is active
                                                        visible: programsFileTab.activeFullScreen !== "none"

                                                        // --- TP File Pill ---
                                                        Rectangle {
                                                            Layout.preferredHeight: 40
                                                            // Calculate width based on content, but cap it at 300px
                                                            Layout.preferredWidth: tpRow.implicitWidth + 30
                                                            Layout.maximumWidth: 300

                                                            color: "#1A1A2E"
                                                            border.color: "#69F0AE"
                                                            border.width: 2
                                                            radius: 8
                                                            clip: true // Prevents text from bleeding outside the border

                                                            visible: programsFileTab.activeFullScreen === "left" || (programsFileTab.activeFullScreen === "all" && (programsFileTab.viewMode === "left" || programsFileTab.viewMode === "split"))

                                                            RowLayout {
                                                                id: tpRow
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 15
                                                                anchors.rightMargin: 15
                                                                spacing: 10

                                                                Text {
                                                                    text: "📍"
                                                                    font.pixelSize: 18
                                                                    color: "#69F0AE"
                                                                    Layout.alignment: Qt.AlignVCenter
                                                                }
                                                                Text {
                                                                    text: "TP: " + appWindow.activeTpFileName
                                                                    color: "#FFFFFF"
                                                                    font.bold: true
                                                                    font.pixelSize: 18
                                                                    font.family: "Consolas"
                                                                    Layout.fillWidth: true // Takes up remaining space
                                                                    elide: Text.ElideRight // Truncates long names with "..."
                                                                    verticalAlignment: Text.AlignVCenter
                                                                }
                                                            }
                                                        }

                                                        // --- PR File Pill ---
                                                        Rectangle {
                                                            Layout.preferredHeight: 40
                                                            // Calculate width based on content, but cap it at 300px
                                                            Layout.preferredWidth: prRow.implicitWidth + 30
                                                            Layout.maximumWidth: 300

                                                            color: "#1A1A2E"
                                                            border.color: "#40C4FF"
                                                            border.width: 2
                                                            radius: 8
                                                            clip: true // Prevents text from bleeding outside the border

                                                            // LOGIC: Show if in PR Full Screen OR "All" Full screen where PR is active
                                                            visible: programsFileTab.activeFullScreen === "right" || (programsFileTab.activeFullScreen === "all" && (programsFileTab.viewMode === "right" || programsFileTab.viewMode === "split"))

                                                            RowLayout {
                                                                id: prRow
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 15
                                                                anchors.rightMargin: 15
                                                                spacing: 10

                                                                Text {
                                                                    text: "📁"
                                                                    font.pixelSize: 18
                                                                    color: "#40C4FF"
                                                                    Layout.alignment: Qt.AlignVCenter
                                                                }
                                                                Text {
                                                                    text: "PR: " + appWindow.activePrFileName
                                                                    color: "#FFFFFF"
                                                                    font.bold: true
                                                                    font.pixelSize: 18
                                                                    font.family: "Consolas"
                                                                    Layout.fillWidth: true // Takes up remaining space
                                                                    elide: Text.ElideRight // Truncates long names with "..."
                                                                    verticalAlignment: Text.AlignVCenter
                                                                }
                                                            }
                                                        }
                                                    }

                                                    // --- SECOND SPACER (Balances the layout) ---
                                                    Item {
                                                        Layout.fillWidth: true
                                                    }

                                                    // 3. RIGHT SECTION: Close Button
                                                    Button {
                                                        id: closeBtn
                                                        text: "CLOSE"
                                                        Layout.preferredHeight: 40
                                                        Layout.preferredWidth: 110

                                                        property color baseColor: "#F44336" // Industrial Red

                                                        background: Item {
                                                            anchors.fill: parent

                                                            // 1. 3D Base Layer (The mechanical lip)
                                                            Rectangle {
                                                                anchors.fill: parent
                                                                radius: 4
                                                                color: Qt.darker(closeBtn.baseColor, 1.8) // Dark solid shadow
                                                                visible: !closeBtn.pressed
                                                            }

                                                            // 2. Main Top Surface (Convex industrial plastic look)
                                                            Rectangle {
                                                                anchors.fill: parent
                                                                anchors.bottomMargin: closeBtn.pressed ? 0 : 4
                                                                radius: 4

                                                                border.color: Qt.darker(closeBtn.baseColor, 1.4)
                                                                border.width: 1

                                                                // Subtle gradient to simulate curved plastic catching ambient room light
                                                                gradient: Gradient {
                                                                    GradientStop {
                                                                        position: 0.0
                                                                        color: closeBtn.hovered ? Qt.lighter(closeBtn.baseColor, 1.25) : Qt.lighter(closeBtn.baseColor, 1.15)
                                                                    }
                                                                    GradientStop {
                                                                        position: 1.0
                                                                        color: closeBtn.hovered ? closeBtn.baseColor : Qt.darker(closeBtn.baseColor, 1.1)
                                                                    }
                                                                }

                                                                // 3. Crisp Top Light Catch (Sharp industrial edge reflection)
                                                                Rectangle {
                                                                    anchors.top: parent.top
                                                                    anchors.left: parent.left
                                                                    anchors.right: parent.right
                                                                    anchors.topMargin: 1
                                                                    anchors.leftMargin: 1
                                                                    anchors.rightMargin: 1
                                                                    height: 1 // Single pixel bright line
                                                                    radius: 3
                                                                    color: "#FFFFFF"
                                                                    opacity: closeBtn.pressed ? 0.0 : 0.45
                                                                }

                                                                // 4. Subtle Bottom Inner Shadow (Adds physical volume)
                                                                Rectangle {
                                                                    anchors.bottom: parent.bottom
                                                                    anchors.left: parent.left
                                                                    anchors.right: parent.right
                                                                    anchors.bottomMargin: 1
                                                                    anchors.leftMargin: 1
                                                                    anchors.rightMargin: 1
                                                                    height: 2
                                                                    radius: 3
                                                                    color: "#000000"
                                                                    opacity: closeBtn.pressed ? 0.0 : 0.15
                                                                }
                                                            }
                                                        }

                                                        contentItem: Item {
                                                            anchors.fill: parent
                                                            Text {
                                                                text: closeBtn.text
                                                                color: "white"
                                                                font.bold: true
                                                                font.pixelSize: 14
                                                                font.family: "Segoe UI"
                                                                font.letterSpacing: 1.0
                                                                anchors.centerIn: parent
                                                                // Physically shift the text down by 4 pixels when pressed
                                                                anchors.verticalCenterOffset: closeBtn.pressed ? 4 : 0

                                                                style: Text.Raised
                                                                styleColor: Qt.darker(closeBtn.baseColor, 1.8)
                                                                renderType: Text.NativeRendering
                                                            }
                                                        }

                                                        onClicked: programsFileTab.minimize()
                                                    }
                                                }
                                            }
                                            // Dynamic Content Container
                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                color: "#efebe7"

                                                Item {
                                                    id: fullScreenContainer
                                                    anchors.fill: parent
                                                    anchors.margins: 10
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // --- TAB 1: Encoder Offset ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                // The Professional White Card
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab1Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true

                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        // FIX: Use implicit dimensions directly to avoid binding loops
                                        contentWidth: tab1Main.implicitWidth
                                        contentHeight: tab1Main.implicitHeight

                                        Item {
                                            // FIX: Make the wrapper at least the size of the view to allow centering
                                            width: Math.max(tab1Scroll.availableWidth, tab1Main.implicitWidth)
                                            height: Math.max(tab1Scroll.availableHeight, tab1Main.implicitHeight)

                                            ColumnLayout {
                                                id: tab1Main
                                                anchors.centerIn: parent // PERFECT CENTERING
                                                spacing: 25

                                                Text {
                                                    text: "🎯 ENCODER CALIBRATION"
                                                    font.bold: true
                                                    font.pixelSize: 16
                                                    color: "#333"
                                                    Layout.alignment: Qt.AlignHCenter
                                                }

                                                GridLayout {
                                                    columns: 4
                                                    columnSpacing: 40
                                                    rowSpacing: 10

                                                    ColumnLayout {
                                                        spacing: 8
                                                        Repeater {
                                                            model: 6
                                                            EncoderField {
                                                                lbl: "J" + (index + 1) + "-Encoder Pos"
                                                            }
                                                        }
                                                    }
                                                    ColumnLayout {
                                                        spacing: 8
                                                        Repeater {
                                                            model: 6
                                                            EncoderField {
                                                                lbl: "J" + (index + 1) + "-Encoder Offset"
                                                            }
                                                        }
                                                    }
                                                    ColumnLayout {
                                                        spacing: 8
                                                        Repeater {
                                                            model: 6
                                                            EncoderField {
                                                                lbl: "J" + (index + 1)
                                                                isButton: true
                                                                onClicked: robotController.setZeroAxis(index + 1)
                                                            }
                                                        }
                                                    }
                                                    ColumnLayout {
                                                        spacing: 8
                                                        Repeater {
                                                            model: 6
                                                            TextField {
                                                                Layout.preferredWidth: 100
                                                                Layout.preferredHeight: 30
                                                                font.bold: true
                                                                readOnly: true
                                                                font.pixelSize: 13
                                                                horizontalAlignment: TextInput.AlignHCenter
                                                                verticalAlignment: TextInput.AlignVCenter
                                                                background: Rectangle {
                                                                    border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                                    border.width: parent.activeFocus ? 2 : 1
                                                                    radius: 3
                                                                    color: "#F9F9F9"
                                                                }
                                                                MouseArea {
                                                                    anchors.fill: parent
                                                                    cursorShape: Qt.IBeamCursor
                                                                    onClicked: {
                                                                        parent.forceActiveFocus();
                                                                        Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                                                                        appWindow.showKeypad(parent);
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

                            // --- TAB 2: Settings View ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab2Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true

                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        contentWidth: tab2MainLayout.implicitWidth
                                        contentHeight: tab2MainLayout.implicitHeight

                                        Item {
                                            width: Math.max(tab2Scroll.availableWidth, tab2MainLayout.implicitWidth)
                                            height: Math.max(tab2Scroll.availableHeight, tab2MainLayout.implicitHeight)

                                            ColumnLayout {
                                                id: tab2MainLayout
                                                anchors.centerIn: parent // PERFECT CENTERING
                                                spacing: 30

                                                Text {
                                                    text: "⚙️ MOTION SETTINGS"
                                                    font.bold: true
                                                    font.pixelSize: 16
                                                    color: "#333"
                                                    Layout.alignment: Qt.AlignHCenter
                                                }

                                                RowLayout {
                                                    Layout.alignment: Qt.AlignHCenter
                                                    spacing: 60

                                                    ColumnLayout {
                                                        spacing: 15
                                                        SettingField {
                                                            lbl: "Ace_tm %"
                                                            textValue: "50"
                                                            highlighted: true
                                                        }
                                                        SettingField {
                                                            lbl: "Dec_tm %"
                                                            textValue: "50"
                                                        }
                                                        SettingField {
                                                            lbl: "Ace sp %"
                                                            textValue: "100"
                                                        }
                                                    }

                                                    Rectangle {
                                                        Layout.preferredWidth: 1
                                                        Layout.fillHeight: true
                                                        color: "#E0E0E0"
                                                    }

                                                    ColumnLayout {
                                                        spacing: 15
                                                        SettingField {
                                                            lbl: "Dec sp %"
                                                            textValue: "100"
                                                        }
                                                        SettingField {
                                                            lbl: "Init_vel %"
                                                            textValue: "0"
                                                        }
                                                        SettingField {
                                                            lbl: "end_vel %"
                                                            textValue: "0"
                                                        }
                                                    }
                                                }

                                                Button {
                                                    text: "APPLY SETTINGS"
                                                    Layout.alignment: Qt.AlignHCenter
                                                    Layout.preferredWidth: 160
                                                    Layout.preferredHeight: 40
                                                    contentItem: Text {
                                                        text: parent.text
                                                        color: "white"
                                                        font.bold: true
                                                        font.pixelSize: 13
                                                        horizontalAlignment: Text.AlignHCenter
                                                        verticalAlignment: Text.AlignVCenter
                                                    }
                                                    background: Rectangle {
                                                        color: parent.pressed ? Qt.darker("#2196F3", 1.2) : "#2196F3"
                                                        radius: 4
                                                    }
                                                    onClicked: console.log("Settings OK Clicked")
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // --- TAB 3: Data Variables ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab3Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true

                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        contentWidth: tab3Layout.implicitWidth
                                        contentHeight: tab3Layout.implicitHeight

                                        Item {
                                            width: Math.max(tab3Scroll.availableWidth, tab3Layout.implicitWidth)
                                            height: Math.max(tab3Scroll.availableHeight, tab3Layout.implicitHeight)

                                            RowLayout {
                                                id: tab3Layout
                                                anchors.centerIn: parent // PERFECT CENTERING
                                                spacing: 40

                                                ColumnLayout {
                                                    Layout.alignment: Qt.AlignVCenter
                                                    spacing: 15
                                                    Text {
                                                        text: "📺 OUTPUT MONITOR"
                                                        font.pixelSize: 13
                                                        font.bold: true
                                                        color: "#555"
                                                        Layout.alignment: Qt.AlignHCenter
                                                    }
                                                    RowLayout {
                                                        Layout.alignment: Qt.AlignHCenter
                                                        spacing: 10
                                                        CustomComboBox {
                                                            model: ["V-1", "V-2", "V-3", "V-4", "V-5", "V-6", "V-7", "V-8", "V-9", "V-10", "AI-1", "AI-2", "AI-3", "AI-4", "AO-1", "AO-2", "AO-3", "AO-4"]
                                                            Layout.preferredWidth: 90
                                                            onActivated: robotController.setVariableOutputSelector(currentText)
                                                        }
                                                        TextField {
                                                            text: robotController.variableOutputValue
                                                            readOnly: true
                                                            Layout.preferredWidth: 90
                                                            Layout.preferredHeight: 35
                                                            horizontalAlignment: TextInput.AlignHCenter
                                                            verticalAlignment: TextInput.AlignVCenter
                                                            font.bold: true
                                                            font.pixelSize: 14
                                                            color: "#2196F3"
                                                            background: Rectangle {
                                                                border.color: "#BDBDBD"
                                                                border.width: 1
                                                                color: "#F5F5F5"
                                                                radius: 3
                                                            }
                                                        }
                                                    }
                                                }

                                                Rectangle {
                                                    Layout.fillHeight: true
                                                    Layout.preferredWidth: 1
                                                    Layout.margins: 10
                                                    color: "#E0E0E0"
                                                }

                                                ColumnLayout {
                                                    Layout.alignment: Qt.AlignVCenter
                                                    spacing: 15
                                                    Text {
                                                        text: "🎛️ INPUT CONTROL"
                                                        font.pixelSize: 13
                                                        font.bold: true
                                                        color: "#555"
                                                        Layout.alignment: Qt.AlignHCenter
                                                    }
                                                    RowLayout {
                                                        Layout.alignment: Qt.AlignHCenter
                                                        spacing: 10
                                                        CustomComboBox {
                                                            model: ["V-1", "V-2", "V-3", "V-4", "V-5", "V-6", "V-7", "V-8", "V-9", "V-10", "AI-1", "AI-2", "AI-3", "AI-4", "AO-1", "AO-2", "AO-3", "AO-4"]
                                                            Layout.preferredWidth: 90
                                                            onActivated: robotController.setVariableInputSelector(currentText)
                                                        }
                                                        TextField {
                                                            id: tab3VarInput
                                                            placeholderText: "Value"
                                                            Layout.preferredWidth: 90
                                                            Layout.preferredHeight: 35
                                                            horizontalAlignment: TextInput.AlignHCenter
                                                            verticalAlignment: TextInput.AlignVCenter
                                                            font.bold: true
                                                            font.pixelSize: 14

                                                            readOnly: true // <--- 1. ADD THIS LINE

                                                            background: Rectangle {
                                                                border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                                border.width: parent.activeFocus ? 2 : 1
                                                                radius: 3
                                                            }
                                                            onEditingFinished: {
                                                                if (text !== "") {
                                                                    robotController.setVariableInputValue(text);
                                                                    focus = false;
                                                                }
                                                            }
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                cursorShape: Qt.IBeamCursor
                                                                onClicked: {
                                                                    tab3VarInput.forceActiveFocus();
                                                                    Qt.inputMethod.hide(); // <--- 2. ADD THIS LINE
                                                                    appWindow.showKeypad(tab3VarInput);
                                                                }
                                                            }
                                                        }
                                                    }
                                                }

                                                Rectangle {
                                                    Layout.fillHeight: true
                                                    Layout.preferredWidth: 1
                                                    Layout.margins: 10
                                                    color: "#E0E0E0"
                                                }

                                                ColumnLayout {
                                                    Layout.alignment: Qt.AlignVCenter
                                                    spacing: 15
                                                    Text {
                                                        text: "🏷️ INSTRUCTION NO."
                                                        font.pixelSize: 13
                                                        font.bold: true
                                                        color: "#555"
                                                        Layout.alignment: Qt.AlignHCenter
                                                    }
                                                    RowLayout {
                                                        Layout.alignment: Qt.AlignHCenter
                                                        spacing: 10
                                                        Text {
                                                            text: "Inst #"
                                                            font.pixelSize: 13
                                                            font.bold: true
                                                            color: "#777"
                                                        }
                                                        TextField {
                                                            id: tab3InstInput
                                                            placeholderText: "#"
                                                            Layout.preferredWidth: 80
                                                            Layout.preferredHeight: 35
                                                            horizontalAlignment: TextInput.AlignHCenter
                                                            verticalAlignment: TextInput.AlignVCenter
                                                            font.bold: true
                                                            font.pixelSize: 14

                                                            readOnly: true // <--- 1. ADD THIS LINE

                                                            background: Rectangle {
                                                                border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                                border.width: parent.activeFocus ? 2 : 1
                                                                radius: 3
                                                            }
                                                            onEditingFinished: {
                                                                if (text !== "") {
                                                                    robotController.setVariableInstructionNumber(text);
                                                                    focus = false;
                                                                }
                                                            }
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                onClicked: {
                                                                    tab3InstInput.forceActiveFocus();
                                                                    Qt.inputMethod.hide(); // <--- 2. ADD THIS LINE
                                                                    appWindow.showKeypad(tab3InstInput);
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

                            // --- TAB 4: IO  ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab4Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true

                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        contentWidth: tab4Layout.implicitWidth
                                        contentHeight: tab4Layout.implicitHeight

                                        Item {
                                            width: Math.max(tab4Scroll.availableWidth, tab4Layout.implicitWidth)
                                            height: Math.max(tab4Scroll.availableHeight, tab4Layout.implicitHeight)

                                            RowLayout {
                                                id: tab4Layout
                                                anchors.centerIn: parent // PERFECT CENTERING
                                                spacing: 40

                                                ColumnLayout {
                                                    Layout.alignment: Qt.AlignTop
                                                    spacing: 20
                                                    Text {
                                                        text: "🔌 HARDWARE OUTPUTS"
                                                        font.bold: true
                                                        font.pixelSize: 13
                                                        color: "#555"
                                                    }
                                                    GridLayout {
                                                        columns: 2
                                                        columnSpacing: 15
                                                        rowSpacing: 15
                                                        Text {
                                                            text: "Digital Out"
                                                            font.bold: true
                                                            font.pixelSize: 13
                                                            color: "#333"
                                                        }
                                                        TextField {
                                                            Layout.preferredWidth: 100
                                                            Layout.preferredHeight: 30
                                                            font.pixelSize: 13
                                                            font.bold: true
                                                            readOnly: true
                                                            verticalAlignment: Text.AlignVCenter
                                                            horizontalAlignment: Text.AlignHCenter
                                                            background: Rectangle {
                                                                radius: 3
                                                                border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                            }
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                cursorShape: Qt.IBeamCursor
                                                                onClicked: {
                                                                    parent.forceActiveFocus();
                                                                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                                                                    appWindow.showKeypad(parent);
                                                                }
                                                            }
                                                        }
                                                        Text {
                                                            text: "Analog 1"
                                                            font.bold: true
                                                            font.pixelSize: 13
                                                            color: "#333"
                                                        }
                                                        TextField {
                                                            Layout.preferredWidth: 100
                                                            Layout.preferredHeight: 30
                                                            font.pixelSize: 13
                                                            readOnly: true
                                                            font.bold: true
                                                            verticalAlignment: Text.AlignVCenter
                                                            horizontalAlignment: Text.AlignHCenter
                                                            background: Rectangle {
                                                                radius: 3
                                                                border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                            }
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                cursorShape: Qt.IBeamCursor
                                                                onClicked: {
                                                                    parent.forceActiveFocus();
                                                                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                                                                    appWindow.showKeypad(parent);
                                                                }
                                                            }
                                                        }
                                                        Text {
                                                            text: "Analog 2"
                                                            font.bold: true
                                                            font.pixelSize: 13
                                                            color: "#333"
                                                        }
                                                        TextField {
                                                            Layout.preferredWidth: 100
                                                            Layout.preferredHeight: 30
                                                            font.pixelSize: 13
                                                            readOnly: true
                                                            font.bold: true
                                                            verticalAlignment: Text.AlignVCenter
                                                            horizontalAlignment: Text.AlignHCenter
                                                            background: Rectangle {
                                                                radius: 3
                                                                border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                            }
                                                            MouseArea {
                                                                anchors.fill: parent
                                                                cursorShape: Qt.IBeamCursor
                                                                onClicked: {
                                                                    parent.forceActiveFocus();
                                                                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                                                                    appWindow.showKeypad(parent);
                                                                }
                                                            }
                                                        }
                                                    }
                                                }

                                                Rectangle {
                                                    Layout.fillHeight: true
                                                    Layout.preferredWidth: 1
                                                    color: "#E0E0E0"
                                                }

                                                ColumnLayout {
                                                    Layout.alignment: Qt.AlignTop
                                                    spacing: 20
                                                    Text {
                                                        text: "🔘 DIGITAL INPUTS"
                                                        font.bold: true
                                                        font.pixelSize: 13
                                                        color: "#555"
                                                    }
                                                    GridLayout {
                                                        columns: 2
                                                        columnSpacing: 10
                                                        rowSpacing: 15
                                                        Repeater {
                                                            model: ["High_1", "low_1", "High_2", "low_2", "test_1"]
                                                            Button {
                                                                text: modelData
                                                                Layout.preferredWidth: 90
                                                                Layout.preferredHeight: 32
                                                                font.pixelSize: 12
                                                                font.bold: true
                                                                contentItem: Text {
                                                                    text: parent.text
                                                                    color: "#37474F"
                                                                    font.bold: true
                                                                    horizontalAlignment: Text.AlignHCenter
                                                                    verticalAlignment: Text.AlignVCenter
                                                                }
                                                                background: Rectangle {
                                                                    color: parent.pressed ? "#CFD8DC" : "#ECEFF1"
                                                                    border.color: "#B0BEC5"
                                                                    radius: 3
                                                                }
                                                            }
                                                        }
                                                    }
                                                }

                                                Rectangle {
                                                    Layout.fillHeight: true
                                                    Layout.preferredWidth: 1
                                                    color: "#E0E0E0"
                                                }

                                                ColumnLayout {
                                                    Layout.alignment: Qt.AlignTop
                                                    spacing: 20
                                                    Text {
                                                        text: "🖥️ SIMULATION"
                                                        font.bold: true
                                                        font.pixelSize: 13
                                                        color: "#555"
                                                    }
                                                    GridLayout {
                                                        columns: 3
                                                        columnSpacing: 10
                                                        rowSpacing: 15
                                                        Text {
                                                            text: "DI Sim:"
                                                            font.bold: true
                                                            font.pixelSize: 13
                                                            color: "#333"
                                                        }
                                                        CompactComboBox {
                                                            Layout.preferredWidth: 100
                                                            model: ["DI", "DI-1", "DI-2", "DI-3", "DI-4", "DI-5", "DI-6", "DI-7", "DI-8", "DI-9", "DI-10", "DI-11", "DI-12", "DI-13", "DI-14", "DI-15", "DI-16"]
                                                            onActivated: robotController.setSimDiNumber(currentText)
                                                        }
                                                        CompactComboBox {
                                                            Layout.preferredWidth: 100
                                                            model: ["State", "High", "Low"]
                                                            onActivated: robotController.setSimDiState(currentText)
                                                        }

                                                        Text {
                                                            text: "DO Sim:"
                                                            font.bold: true
                                                            font.pixelSize: 13
                                                            color: "#333"
                                                        }
                                                        CompactComboBox {
                                                            Layout.preferredWidth: 100
                                                            model: ["DO", "DO-1", "DO-2", "DO-3", "DO-4", "DO-5", "DO-6", "DO-7", "DO-8", "DO-9", "DO-10", "DO-11", "DO-12", "DO-13", "DO-14", "DO-15", "DO-16"]
                                                            onActivated: robotController.setSimDoNumber(currentText)
                                                        }
                                                        CompactComboBox {
                                                            Layout.preferredWidth: 100
                                                            model: ["State", "High", "Low"]
                                                            onActivated: robotController.setSimDoState(currentText)
                                                        }

                                                        Text {
                                                            text: "Remote:"
                                                            font.bold: true
                                                            font.pixelSize: 13
                                                            color: "#333"
                                                        }
                                                        RowLayout {
                                                            Layout.columnSpan: 2
                                                            spacing: 10
                                                            Repeater {
                                                                model: ["rem_h", "rem_l"]
                                                                Button {
                                                                    text: modelData
                                                                    Layout.preferredWidth: 80
                                                                    Layout.preferredHeight: 30
                                                                    contentItem: Text {
                                                                        text: parent.text
                                                                        color: "#37474F"
                                                                        font.bold: true
                                                                        horizontalAlignment: Text.AlignHCenter
                                                                        verticalAlignment: Text.AlignVCenter
                                                                    }
                                                                    background: Rectangle {
                                                                        color: parent.pressed ? "#CFD8DC" : "#ECEFF1"
                                                                        border.color: "#B0BEC5"
                                                                        radius: 3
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

                            // --- TAB 5: Mech Setting (Fixed Version) ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab5Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true

                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        contentWidth: tab5Main.implicitWidth
                                        contentHeight: tab5Main.implicitHeight

                                        Item {
                                            width: Math.max(tab5Scroll.availableWidth, tab5Main.implicitWidth)
                                            height: Math.max(tab5Scroll.availableHeight, tab5Main.implicitHeight)

                                            ColumnLayout {
                                                id: tab5Main
                                                anchors.centerIn: parent // PERFECT CENTERING
                                                spacing: 20

                                                Text {
                                                    text: "🛠️ MECHANICAL CONFIGURATION"
                                                    font.bold: true
                                                    font.pixelSize: 16
                                                    color: "#333"
                                                    Layout.alignment: Qt.AlignHCenter
                                                    Layout.bottomMargin: 10
                                                }

                                                RowLayout {
                                                    spacing: 20

                                                    // 1. Row Labels (l1, l2, l3...)
                                                    ColumnLayout {
                                                        Layout.alignment: Qt.AlignTop
                                                        spacing: 8

                                                        Rectangle {
                                                            Layout.preferredWidth: 25
                                                            Layout.preferredHeight: 25
                                                            color: "transparent"
                                                        }

                                                        Repeater {
                                                            model: ["l1", "l2", "l3", "l4", "l5", "l6", "l7", "j5"]
                                                            Text {
                                                                text: modelData
                                                                font.bold: true
                                                                font.pixelSize: 14
                                                                color: "#555"
                                                                font.capitalization: Font.AllUppercase
                                                                Layout.preferredHeight: 30
                                                                verticalAlignment: Text.AlignVCenter
                                                                horizontalAlignment: Text.AlignRight
                                                            }
                                                        }
                                                    }

                                                    // 2. Data Columns Grid
                                                    Repeater {
                                                        id: columnRepeater
                                                        model: [
                                                            {
                                                                "title": "Dh-nal",
                                                                "type": "dh",
                                                                "w": 75
                                                            },
                                                            {
                                                                "title": "Encod",
                                                                "type": "enc",
                                                                "w": 75
                                                            },
                                                            {
                                                                "title": "Gear R",
                                                                "type": "gear",
                                                                "w": 75
                                                            },
                                                            {
                                                                "title": "deg c",
                                                                "type": "degc",
                                                                "w": 75
                                                            },
                                                            {
                                                                "title": "couple",
                                                                "type": "couple",
                                                                "w": 75
                                                            },
                                                            {
                                                                "title": "joint min",
                                                                "type": "jmin",
                                                                "w": 90
                                                            },
                                                            {
                                                                "title": "joint max",
                                                                "type": "jmax",
                                                                "w": 90
                                                            }
                                                        ]

                                                        delegate: ColumnLayout {
                                                            Layout.alignment: Qt.AlignTop
                                                            spacing: 8

                                                            readonly property string colType: modelData.type
                                                            readonly property real colWidth: modelData.w

                                                            // Column Header
                                                            Rectangle {
                                                                Layout.preferredWidth: colWidth
                                                                Layout.preferredHeight: 25
                                                                color: "#ECEFF1"
                                                                border.color: "#CFD8DC"
                                                                border.width: 1
                                                                radius: 3
                                                                Text {
                                                                    text: modelData.title
                                                                    anchors.centerIn: parent
                                                                    font.bold: true
                                                                    font.pixelSize: 12
                                                                    color: "#37474F"
                                                                }
                                                            }

                                                            // Text Fields
                                                            Repeater {
                                                                model: colType === "dh" ? 8 : 6
                                                                TextField {
                                                                    Layout.preferredWidth: colWidth
                                                                    Layout.preferredHeight: 30
                                                                    readOnly: true
                                                                    font.pixelSize: 13
                                                                    font.bold: true
                                                                    horizontalAlignment: TextInput.AlignHCenter
                                                                    verticalAlignment: TextInput.AlignVCenter
                                                                    color: "#111"

                                                                    background: Rectangle {
                                                                        border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                                                                        border.width: parent.activeFocus ? 2 : 1
                                                                        radius: 3
                                                                        color: "#F9F9F9"
                                                                    }

                                                                    MouseArea {
                                                                        anchors.fill: parent
                                                                        cursorShape: Qt.IBeamCursor
                                                                        onClicked: {
                                                                            parent.forceActiveFocus();
                                                                            Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                                                                            appWindow.showKeypad(parent);
                                                                        }
                                                                    }

                                                                    onEditingFinished: {
                                                                        robotController.updateMechSetting(colType, index, text);
                                                                        focus = false;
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

                            // --- TAB 6: Error Pos (Moved from Footer) ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab6Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true
                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        contentWidth: tab6Main.implicitWidth
                                        contentHeight: tab6Main.implicitHeight

                                        // PERFECT CENTERING WRAPPER
                                        Item {
                                            width: Math.max(tab6Scroll.availableWidth, tab6Main.implicitWidth)
                                            height: Math.max(tab6Scroll.availableHeight, tab6Main.implicitHeight)

                                            ColumnLayout {
                                                id: tab6Main
                                                anchors.centerIn: parent // This now centers the grid perfectly!
                                                spacing: 20

                                                Text {
                                                    text: "⚠️ ERROR POSITIONS"
                                                    font.bold: true
                                                    font.pixelSize: 16
                                                    color: "#333"
                                                    Layout.alignment: Qt.AlignHCenter
                                                    Layout.bottomMargin: 10
                                                }

                                                GridLayout {
                                                    Layout.alignment: Qt.AlignHCenter
                                                    columns: 7
                                                    columnSpacing: 25
                                                    rowSpacing: 5

                                                    // Column 1: Cartesian Start (X-S to c-S)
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

                                                    // Column 2: Joint Start (J1-S to J6-S)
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

                                                    // Column 3: Cartesian End (X-E to c-E)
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

                                                    // Column 4: Joint End (J1-E to J6-E)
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

                                                    // Column 5: Cartesian Error (X-Er to c-Er)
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

                                                    // Column 6: Joint Error (J1-Er to J6-Er)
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

                                                    // Column 7: Special/Info Fields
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
                                        }
                                    }
                                }
                            }

                            // --- TAB 7: Ether Cat (Moved from Footer) ---
                            Rectangle {
                                color: "#efebe7"
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 15
                                    color: "white"
                                    border.color: "#bfbfbf"
                                    border.width: 1
                                    radius: 6

                                    ScrollView {
                                        id: tab7Scroll
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        clip: true
                                        ScrollBar.horizontal.policy: ScrollBar.AsNeeded
                                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                                        contentWidth: tab7Main.implicitWidth
                                        contentHeight: tab7Main.implicitHeight

                                        // PERFECT CENTERING WRAPPER
                                        Item {
                                            width: Math.max(tab7Scroll.availableWidth, tab7Main.implicitWidth)
                                            height: Math.max(tab7Scroll.availableHeight, tab7Main.implicitHeight)

                                            ColumnLayout {
                                                id: tab7Main
                                                anchors.centerIn: parent // This now centers the grid perfectly!
                                                spacing: 20

                                                Text {
                                                    text: "🌐 ETHER CAT DIAGNOSTICS"
                                                    font.bold: true
                                                    font.pixelSize: 16
                                                    color: "#333"
                                                    Layout.alignment: Qt.AlignHCenter
                                                    Layout.bottomMargin: 10
                                                }

                                                GridLayout {
                                                    Layout.alignment: Qt.AlignHCenter
                                                    columns: 4
                                                    columnSpacing: 40
                                                    rowSpacing: 5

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
    // Define the component locally
    component StatusButton: Button {
        id: statusBtnRoot
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 50

        // --- PROPERTIES ---
        property color baseColor: "#546E7A"
        property color txtColor: "white"
        property bool isActive: false
        property string pathData: ""
        property bool setsTab: true
        property int lipHeight: 4 // The 3D thickness

        // Physical push-down effect:
        // It pushes down if pressed OR if it's currently the active tab
        topPadding: (statusBtnRoot.pressed || statusBtnRoot.isActive) ? lipHeight : 0

        background: Item {
            id: bgContainer

            // 1. THE BOTTOM SHADOW (The "Lip")
            Rectangle {
                anchors.fill: parent
                radius: 2
                // Darker shade creates the "depth" of the button socket
                color: Qt.darker(statusBtnRoot.baseColor, 1.8)
                // Only show the lip if the button isn't fully depressed
                visible: !(statusBtnRoot.pressed || statusBtnRoot.isActive)
            }

            // 2. THE TOP SURFACE
            Rectangle {
                id: bgRect
                anchors.fill: parent

                // If active or pressed, the margin is 0 (it touches the bottom)
                // If idle, it sits 4px above the bottom
                anchors.bottomMargin: (statusBtnRoot.pressed || statusBtnRoot.isActive) ? 0 : statusBtnRoot.lipHeight

                radius: 2
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: statusBtnRoot.pressed ? Qt.darker(statusBtnRoot.baseColor, 1.2) : Qt.lighter(statusBtnRoot.baseColor, 1.3)
                    }
                    GradientStop {
                        position: 1.0
                        color: statusBtnRoot.pressed ? Qt.darker(statusBtnRoot.baseColor, 1.4) : statusBtnRoot.baseColor
                    }
                }

                // High-visibility border for the active state
                border.color: statusBtnRoot.isActive ? "white" : statusBtnRoot.hovered ? Qt.lighter(statusBtnRoot.baseColor, 1.8) : Qt.lighter(statusBtnRoot.baseColor, 1.5)

                border.width: (statusBtnRoot.hovered || statusBtnRoot.isActive) ? 2 : 1

                // 3. TOP BEVEL HIGHLIGHT (Matching JogBtn Style)
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 2
                    radius: 2
                    color: "#FFFFFF"
                    opacity: (statusBtnRoot.pressed || statusBtnRoot.isActive) ? 0.0 : 0.2
                }
            }
        }

        contentItem: RowLayout {
            id: contentLayout
            spacing: 8

            // Note: RowLayout centers itself, but the topPadding on the parent
            // handles the physical "push down" of this content.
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
                font.pixelSize: 22

                // Professional contrast styling
                style: Text.Outline
                styleColor: "#80000000"
            }
        }

        onClicked: {
            if (setsTab) {
                rightPanel.currentTab = text;
            }
        }
    }

    // Helper component for perfectly uniform rows
    component SettingRow: RowLayout {
        property string labelText: ""
        default property alias content: container.data
        Layout.fillWidth: true
        // Explicit height instead of fillHeight to ensure they stack properly
        Layout.preferredHeight: 35

        Text {
            text: labelText
            color: textSpeed
            font.bold: true
            font.pixelSize: 15
            Layout.preferredWidth: 80
            Layout.alignment: Qt.AlignVCenter
        }
        Item {
            id: container
            Layout.fillWidth: true
            Layout.preferredHeight: 35
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // =========================================================
    // INDUSTRIAL PANEL CARD COMPONENT (LIGHT THEME)
    // =========================================================
    component IOCard: Rectangle {
        id: cardRoot
        property string title: "MODULE"
        property color accentColor: "#2E7D32"
        default property alias content: contentArea.data

        // Ensures both cards share exactly 50% of the layout
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 80

        // Restored crisp white industrial look
        color: "white"
        radius: 6
        border.color: "#D6D6D6"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // --- Header Area ---
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 35

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 15
                    spacing: 10

                    // Colored Pill Indicator
                    Rectangle {
                        width: 20
                        height: 6
                        radius: 3
                        color: cardRoot.accentColor
                        Layout.alignment: Qt.AlignVCenter
                    }

                    // Professional Title
                    Text {
                        text: cardRoot.title
                        font.bold: true
                        font.pixelSize: 13
                        color: "#333333" // Dark text for light background
                        font.letterSpacing: 1
                        font.capitalization: Font.AllUppercase
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }

            // --- Content Area ---
            Item {
                id: contentArea
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
            }
        }
    }

    // =========================================================
    // REALISTIC INDUSTRIAL LED COMPONENT (CENTER ALIGNED NUMBERS)
    // =========================================================
    component IOLamp: ColumnLayout {
        property string label: "1"
        property bool active: false

        // Restored Old Colors
        property color inactiveColor: "#00E676" // Green
        property color activeColor: "#D50000" // Red

        spacing: 6

        // Outer Bezel (Dark Metallic Ring for contrast on white)
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 32
            height: 32
            radius: 16
            color: "#424242"
            border.color: "#212121"
            border.width: 2

            // The Glass Lens / Inner LED
            Rectangle {
                anchors.centerIn: parent
                width: 22
                height: 22
                radius: 11
                color: active ? activeColor : inactiveColor

                // Inner dark rim to simulate depth
                border.color: "#000000"
                border.width: 1

                // Active Glow Effect
                Rectangle {
                    anchors.centerIn: parent
                    width: 34
                    height: 34
                    radius: 17
                    color: active ? activeColor : inactiveColor
                    opacity: 0.35
                    z: -1
                }

                // Glass Reflection Highlight
                Rectangle {
                    x: 4
                    y: 2
                    width: 12
                    height: 6
                    radius: 4
                    color: "#FFFFFF"
                    opacity: 0.5
                }
            }
        }

        // Fixed Alignment: Perfectly centered beneath the LED
        Text {
            text: label
            color: "#555555" // Clean gray text for white background
            font.pixelSize: 12
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }
    }
    component FloatingBtn: Rectangle {
        property string iconStr: ""
        signal clicked
        Layout.preferredWidth: 36
        Layout.preferredHeight: 36
        radius: 4
        color: floatingBtnArea.pressed ? "#E0E0E0" : "#FFFFFF"
        border.color: "#BDBDBD"
        border.width: 1
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            anchors.topMargin: 2
            color: "black"
            opacity: 0.1
            z: -1
            radius: 4
        }
        Text {
            anchors.centerIn: parent
            text: parent.iconStr
            font.pixelSize: 22
            font.bold: true
            color: "#333"
        }
        MouseArea {
            id: floatingBtnArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    // Helper component for popup buttons
    component SettingsMenuBtn: Button {
        Layout.fillWidth: true
        Layout.preferredHeight: 35
        background: Rectangle {
            color: parent.pressed ? "#35354A" : (parent.hovered ? "#2a2a3d" : "transparent")
            radius: 2
        }
        contentItem: Text {
            text: parent.text
            color: parent.hovered ? "#ffffff" : "#B0BEC5"
            font.bold: true
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            leftPadding: 15
        }
    }

    // Internal helper for this specific tab's style
    component EncoderField: RowLayout {
        id: fieldRoot
        property string lbl: ""
        property bool isButton: false

        signal clicked
        spacing: 10

        Text {
            text: lbl
            font.bold: true
            font.pixelSize: 13
            color: "#555555"
            visible: !isButton
            Layout.preferredWidth: 120
            horizontalAlignment: Text.AlignRight
        }
        TextField {
            visible: !isButton
            Layout.preferredWidth: 100
            Layout.preferredHeight: 30
            font.pixelSize: 13
            readOnly: true
            font.bold: true
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            background: Rectangle {
                border.color: parent.activeFocus ? "#4CAF50" : "#BDBDBD"
                border.width: parent.activeFocus ? 2 : 1
                radius: 3
                color: "#F9F9F9"
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onClicked: {
                    parent.forceActiveFocus();
                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                    appWindow.showKeypad(parent);
                }
            }
        }
        Rectangle {
            visible: isButton
            Layout.preferredWidth: 90
            Layout.preferredHeight: 30
            color: btnMouseArea.pressed ? "#CFD8DC" : "#ECEFF1"
            border.color: "#B0BEC5"
            border.width: 1
            radius: 3

            Text {
                text: lbl ? (lbl.split("-")[0].trim() + " - Zero") : ""
                anchors.centerIn: parent
                font.bold: true
                color: "#37474F"
                font.pixelSize: 12
            }
            MouseArea {
                id: btnMouseArea
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: fieldRoot.clicked()
            }
        }
    }

    component SettingField: RowLayout {
        property string lbl: ""
        property alias textValue: inputField.text
        property bool highlighted: false
        signal editingFinished(string value)
        spacing: 15

        Text {
            text: lbl
            font.bold: true
            font.pixelSize: 14
            color: "#555555"
            horizontalAlignment: Text.AlignRight
            Layout.preferredWidth: 90
        }
        TextField {
            id: inputField
            text: "0"
            Layout.preferredWidth: 80
            Layout.preferredHeight: 32
            font.pixelSize: 14
            font.bold: true
            readOnly: true
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            background: Rectangle {
                color: highlighted ? "#00E676" : "#F9F9F9"
                border.color: highlighted ? "#00C853" : "#BDBDBD"
                border.width: 1
                radius: 3
            }
            onEditingFinished: {
                parent.editingFinished(text);
                focus = false;
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onClicked: {
                    parent.forceActiveFocus();
                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                    appWindow.showKeypad(parent);
                }
            }
        }
    }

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
            readOnly: true
            Layout.preferredWidth: 60
            Layout.preferredHeight: 24
            font.pixelSize: 12
            verticalAlignment: TextInput.AlignVCenter
            background: Rectangle {
                border.color: "#bcbcbc"
                border.width: 1
                radius: 2
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onClicked: {
                    parent.forceActiveFocus();
                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                    appWindow.showKeypad(parent);
                }
            }
        }
    }

    // --- HELPER COMPONENTS ---
    component PanelCard: Rectangle {
        color: panelBg
        radius: 0
        border.color: borderColor
        border.width: 1
    }

    // *** JOG BUTTON (Professional Industrial 3D Hardware Styling) ***
    component JogBtn: Button {
        id: jogBtnControl

        // --- DYNAMIC COLOR LOGIC ---
        // We calculate the color once here so the background and borders can use it
        property color btnBaseColor: {
            var t = jogBtnControl.text;

            // Check for X axis (X+, X-, Rx+, Rx-)
            if (t.indexOf("X") !== -1 || t.indexOf("x") !== -1) {
                return "#E53935"; // Red
            } // Check for Y axis (Y+, Y-, Ry+, Ry-)
            else if (t.indexOf("Y") !== -1 || t.indexOf("y") !== -1) {
                return "#43A047"; // Green
            } // Check for Z axis (Z+, Z-, Rz+, Rz-)
            else if (t.indexOf("Z") !== -1 || t.indexOf("z") !== -1) {
                return "#0288D1"; // Blue
            } // Fallback for Joint buttons (J1+, J2-, etc.)
            else if (t.indexOf("-") !== -1) {
                return "#E53935"; // Red for negative
            } else if (t.indexOf("+") !== -1) {
                return "#43A047"; // Green for positive
            }

            return "#546E7A"; // Default industrial grey
        }

        // Push the text down slightly when the button is pressed to simulate a physical click
        topPadding: jogBtnControl.pressed ? 4 : 0

        background: Item {
            // 1. Bottom Shadow / 3D Base (Creates the mechanical lip)
            Rectangle {
                anchors.fill: parent
                radius: 5
                color: Qt.darker(jogBtnControl.btnBaseColor, 1.8) // Dark shadow of the button color
                visible: !jogBtnControl.pressed // Disappears when pushed down
            }

            // 2. Main Top Surface of the Button
            Rectangle {
                anchors.fill: parent
                // When pressed, this surface moves down to cover the shadow base
                anchors.bottomMargin: jogBtnControl.pressed ? 0 : 4
                radius: 5
                border.color: jogBtnControl.pressed ? Qt.darker(jogBtnControl.btnBaseColor, 1.2) : Qt.lighter(jogBtnControl.btnBaseColor, 1.4)
                border.width: 1

                // Subtle industrial plastic gradient
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: jogBtnControl.pressed ? Qt.darker(jogBtnControl.btnBaseColor, 1.1) : Qt.lighter(jogBtnControl.btnBaseColor, 1.2)
                    }
                    GradientStop {
                        position: 1.0
                        color: jogBtnControl.pressed ? Qt.darker(jogBtnControl.btnBaseColor, 1.4) : jogBtnControl.btnBaseColor
                    }
                }

                // 3. Inner Top Highlight (gives a slight bevel reflection like physical plastic)
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 1
                    height: 2
                    radius: 4
                    color: "#FFFFFF"
                    opacity: jogBtnControl.pressed ? 0.0 : 0.35 // Lowered opacity so the color shines through
                }
            }
        }

        contentItem: Text {
            text: jogBtnControl.text
            color: "#FFFFFF"
            font.bold: true
            // DYNAMIC FONT SIZE
            font.pixelSize: dpadViewContainer.isFullScreen ? 45 : 35
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            style: Text.Raised
            styleColor: Qt.darker(jogBtnControl.btnBaseColor, 1.6)
        }

        // --- INTEGRATED MOVE / JOG LOGIC (UNCHANGED) ---
        onPressed: {
            if (rightPanel.currentTab === "Jog") {
                robotController.handleButtonPress(text);
            }
        }

        onReleased: {
            if (rightPanel.currentTab === "Jog") {
                robotController.handleButtonRelease(text);
            }
        }

        onClicked: {
            if (rightPanel.currentTab === "Move") {
                robotController.handleButtonClick(text);
            }
        }
    }

    component CustomComboBox: ComboBox {
        id: control
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 35
        model: ["Option"]

        // --- POPUP CONFIGURATION ---
        popup: Popup {
            y: control.height - 1
            width: Math.max(control.width, 200) // Minimum width 200px
            height: Math.min(contentItem.implicitHeight, 300)

            padding: 1

            contentItem: ListView {
                id: listView
                clip: true
                implicitHeight: contentHeight
                model: control.popup.visible ? control.delegateModel : null
                currentIndex: control.highlightedIndex

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    width: 10
                    active: true
                }
            }

            background: Rectangle {
                border.color: "#3B3B50"
                radius: 2
                color: "white"
            }
        }

        // --- DELEGATE (With Separator & Hover Effect) ---
        delegate: ItemDelegate {
            width: ListView.view.width
            height: 35

            contentItem: Text {
                text: modelData
                color: "black"
                font.pixelSize: 20
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                leftPadding: 10
            }

            background: Rectangle {
                // *** HOVER LOGIC ***
                // 1. If highlighted (selected), show Blue (#40C4FF)
                // 2. If hovered (mouse over), show Light Gray (#E0E0E0)
                // 3. Otherwise, show White (#ffffff)
                color: highlighted ? "#40C4FF" : (parent.hovered ? "#E0E0E0" : "#ffffff")

                // Horizontal Separator Line
                Rectangle {
                    width: parent.width
                    height: 1
                    color: "#E0E0E0"
                    anchors.bottom: parent.bottom
                }
            }
        }

        // --- BUTTON BACKGROUND ---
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
            font.pixelSize: 17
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
    component ActionBtn: Button {
        id: btnRoot
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: 35
        property color baseColor: primaryColor // Default to Primary Blue
        property string pathData: "" // Path data for icon

        // --- NEW: Tracks if the user has entered data but not clicked apply ---
        property bool pendingData: false

        background: Rectangle {
            // If pending data, force color to Red (#FF5252). Otherwise, use standard color.
            property color effectiveColor: btnRoot.pendingData ? "#FF5252" : (btnRoot.baseColor === primaryColor ? primaryColor : btnRoot.baseColor)

            color: btnRoot.pressed ? Qt.darker(effectiveColor, 1.2) : effectiveColor
            radius: 2
            border.color: Qt.lighter(effectiveColor, 1.2)
            border.width: 1

            // Subtle industrial pulse effect to alert the operator
            SequentialAnimation on opacity {
                running: btnRoot.pendingData
                loops: Animation.Infinite
                NumberAnimation {
                    from: 1.0
                    to: 0.6
                    duration: 600
                }
                NumberAnimation {
                    from: 0.6
                    to: 1.0
                    duration: 600
                }
            }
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
                scale: 14 / 24
                transformOrigin: Item.Center
            }
            // Text
            Text {
                text: btnRoot.text
                color: "white"
                font.bold: true
                font.pixelSize: 16
                fontSizeMode: Text.Fit
                minimumPixelSize: 8
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                Layout.fillWidth: true
            }
        }

        // Automatically reset the red warning state when the button is clicked
        onClicked: {
            pendingData = false;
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
        id: compactcontrol
        Layout.fillWidth: false
        Layout.preferredHeight: 25
        Layout.alignment: Qt.AlignVCenter

        // --- POPUP CONFIGURATION ---
        popup: Popup {
            y: compactcontrol.height - 1
            // Ensure popup is at least 160px wide to read text like "Dig-state"
            width: Math.max(compactcontrol.width, 100)
            // Limit height to 250px so scrollbar appears
            height: Math.min(contentItem.implicitHeight, 250)
            padding: 1

            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: compactcontrol.popup.visible ? compactcontrol.delegateModel : null
                currentIndex: compactcontrol.highlightedIndex

                // Enable ScrollBar
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                    width: 10
                    active: true
                }
            }

            background: Rectangle {
                border.color: "#3B3B50"
                radius: 2
                color: "white"
            }
        }

        // --- DELEGATE ---
        delegate: ItemDelegate {
            width: ListView.view.width
            height: 25 // Keep compact height

            contentItem: Text {
                text: modelData
                color: "black"
                font.pixelSize: 18
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                leftPadding: 10 // Padding for readability
            }

            background: Rectangle {
                // Hover + Highlight Logic
                color: highlighted ? "#40C4FF" : (parent.hovered ? "#E0E0E0" : "#ffffff")

                // Horizontal Separator Line
                Rectangle {
                    width: parent.width
                    height: 1
                    color: "#E0E0E0"
                    anchors.bottom: parent.bottom
                }
            }
        }

        // --- BUTTON BACKGROUND ---
        background: Rectangle {
            color: "#ffffff"
            border.color: "#3B3B50"
            radius: 2
        }

        contentItem: Text {
            text: parent.displayText
            color: "black"
            verticalAlignment: Text.AlignVCenter
            leftPadding: 5
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
    component DebugBtn: Rectangle {
        property alias text: label.text
        property string btnColor: "#f0f0f0" // Default gray
        property bool isBold: true
        signal clicked

        Layout.preferredWidth: 90
        Layout.preferredHeight: 30
        color: btnArea.pressed ? Qt.darker(btnColor, 1.1) : btnColor
        border.color: "#999999"
        border.width: 1
        radius: 3

        Text {
            id: label
            anchors.centerIn: parent
            font.pixelSize: 13
            font.bold: isBold
            color: "#111"
        }
        MouseArea {
            id: btnArea
            anchors.fill: parent
            onClicked: parent.clicked()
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
            readOnly: true
            background: Rectangle {
                border.color: "#999"
                border.width: 1
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onClicked: {
                    parent.forceActiveFocus();
                    Qt.inputMethod.hide(); // <--- ADD THIS LINE TO ALL OF THEM
                    appWindow.showKeypad(parent);
                }
            }
        }
    }

    // *** INDIVIDUAL CIRCULAR ICON BUTTON (Professional Industrial 3D Styling - Larger Size) ***
    component CircularIconBtn: Button {
        id: circularBtnRoot
        property color baseColor: "#40C4FF"
        property string pathData: ""
        property string hoverText: ""

        // INCREASED: Overall bounding box size
        Layout.preferredWidth: 48
        Layout.preferredHeight: 48

        hoverEnabled: true

        // Tooltip showing the actual label on hover
        ToolTip {
            id: customToolTip
            delay: 300
            timeout: 3000
            visible: circularBtnRoot.hovered
            text: circularBtnRoot.hoverText

            background: Rectangle {
                color: "#1e1e2e"
                border.color: circularBtnRoot.baseColor
                border.width: 1
                radius: 4
            }
            contentItem: Text {
                text: customToolTip.text
                color: "#ffffff"
                font.pixelSize: 12
                font.bold: true
            }
        }

        // 3D Industrial Background
        background: Item {
            anchors.fill: parent

            // 1. Bottom Shadow / 3D Base Layer
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                // INCREASED: Button base size
                width: 44
                height: 44
                radius: 22 // Must be exactly half of width/height for a perfect circle
                color: Qt.darker(circularBtnRoot.baseColor, 1.8) // Deep shadow of the base color
            }

            // 2. Main Top Surface of the Button
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                // Shifts down by 4 pixels when pressed to simulate mechanical click
                anchors.bottomMargin: circularBtnRoot.pressed ? 0 : 4
                // INCREASED: Top face size
                width: 44
                height: 44
                radius: 22

                border.color: circularBtnRoot.pressed ? Qt.darker(circularBtnRoot.baseColor, 1.2) : Qt.lighter(circularBtnRoot.baseColor, 1.4)
                border.width: 1

                // Subtle industrial plastic gradient
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: circularBtnRoot.pressed ? Qt.darker(circularBtnRoot.baseColor, 1.1) : Qt.lighter(circularBtnRoot.baseColor, 1.3)
                    }
                    GradientStop {
                        position: 1.0
                        color: circularBtnRoot.pressed ? Qt.darker(circularBtnRoot.baseColor, 1.4) : circularBtnRoot.baseColor
                    }
                }

                // 3. Inner Top Highlight (Plastic curvature reflection)
                Rectangle {
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.topMargin: 2
                    // INCREASED: Highlight size scaled up to match the new button size
                    width: 24
                    height: 14
                    radius: 12
                    opacity: circularBtnRoot.pressed ? 0.0 : 0.35
                    gradient: Gradient {
                        GradientStop {
                            position: 0.0
                            color: "#FFFFFF"
                        }
                        GradientStop {
                            position: 1.0
                            color: "transparent"
                        }
                    }
                }
            }
        }

        // White Icon Centered
        contentItem: Item {
            anchors.fill: parent
            Shape {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                // Shift the icon down by exactly 4 pixels when pressed so it tracks the top face
                anchors.verticalCenterOffset: circularBtnRoot.pressed ? 2 : -2

                // INCREASED: SVG Container size
                width: 24
                height: 24
                ShapePath {
                    strokeWidth: 0
                    fillColor: "#ffffff"
                    PathSvg {
                        path: circularBtnRoot.pathData
                    }
                }
                // INCREASED: Scale factor so the icon looks bigger inside the button
                scale: 18 / 24
                transformOrigin: Item.Center
            }
        }
    }

    // *** PILL SHAPED ICON & TEXT BUTTON ***
    component PillIconBtn: Button {
        id: pillRoot
        property color baseColor: "#607D8B"
        property string pathData: ""
        property string btnText: "Button"

        Layout.preferredHeight: 38
        Layout.preferredWidth: implicitContentWidth + 30
        Layout.fillWidth: false // <-- CRITICAL: Prevents ugly stretching!

        hoverEnabled: true

        background: Rectangle {
            color: pillRoot.pressed ? Qt.darker(pillRoot.baseColor, 1.2) : (pillRoot.hovered ? Qt.lighter(pillRoot.baseColor, 1.1) : pillRoot.baseColor)
            border.color: Qt.lighter(pillRoot.baseColor, 1.3)
            border.width: 1
            radius: 4 // Creates a perfect pill/capsule shape
        }

        contentItem: RowLayout {
            spacing: 6
            anchors.centerIn: parent
            Shape {
                visible: pillRoot.pathData !== ""
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                Layout.alignment: Qt.AlignVCenter
                ShapePath {
                    strokeWidth: 0
                    fillColor: "#ffffff"
                    PathSvg {
                        path: pillRoot.pathData
                    }
                }
                scale: 16 / 24
                transformOrigin: Item.Center
            }
            Text {
                text: pillRoot.btnText
                color: "#ffffff"
                font.bold: true
                font.pixelSize: 13
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    component TactileButton: Button {
        // New Professional ID: tBtn (Shorthand for TactileButton)
        id: tBtn

        property color baseColor: "#555"
        property color txtColor: "white"
        property int lipHeight: 4

        background: Rectangle {
            // Uses the new ID to reference properties
            color: tBtn.pressed ? Qt.darker(tBtn.baseColor, 1.2) : tBtn.baseColor
            radius: 4
            border.color: Qt.darker(tBtn.baseColor, 1.5)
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
                visible: !tBtn.pressed
            }

            // Bottom 3D Shadow Lip
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: tBtn.lipHeight
                color: Qt.darker(tBtn.baseColor, 1.8)
                radius: 4
                visible: !tBtn.pressed
            }
        }

        contentItem: Text {
            text: tBtn.text
            font.bold: true
            font.pixelSize: tBtn.font.pixelSize ? tBtn.font.pixelSize : 14
            color: tBtn.txtColor
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            // Physical push-down effect using the new ID
            topPadding: tBtn.pressed ? Math.max(tBtn.lipHeight - 1, 1) : 0
        }
    }

    // =========================================================
    // NEW: FORCE CLOSE ALL MENUS ON REMOTE CONNECTION
    // =========================================================
    Connections {
        target: robotController
        function onIsWebClientConnectedChanged() {
            if (robotController.isWebClientConnected) {
                console.log("[UI] RightPanel: Remote client connected. Closing all open popups.");
                rightPanel.closeAllPopups(); // <--- Much cleaner!
            }
        }
    }
}
