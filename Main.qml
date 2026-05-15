import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import QtCore
import sampleUI 1.0

ApplicationWindow {
    id: appWindow
    visible: true
    width: 1400
    height: 900
    title: "Robot Control Interface - TEXSONICS (CLIENT)"
    color: "#1E1E2E"

    // contentOrientation: Qt.LandscapeOrientation
    // visibility: Window.FullScreen
    // onClosing: function (closeEvent) {
    //     closeEvent.accepted = false;
    //     console.log("[WARNING] OS gesture intercepted. Use the HMI Close button to exit.");
    // }

    // --- GLOBAL THEME PROPERTIES ---
    property color primaryColor: "#40C4FF"
    property color accentColor: "#69F0AE"
    property color dangerColor: "#FF5252"
    property color successColor: "#00E676"
    property color warningColor: "#FFAB40"

    property color textMain: "#FFFFFF"
    property color textSec: "#B0BEC5"
    property color textDark: "#1E1E2E"

    property color panelBg: "#27273A"
    property color inputBg: "#151520"
    property color borderColor: "#3B3B50"
    property color hoverColor: "#32324A"

    property string fontFamily: "Segoe UI"
    property bool globalSwipeLocked: false

    // --- APP WIDE STATE ---
    property string currentUserRole: ""
    property string currentUserName: ""
    property bool showingAdminPage: false

    property bool canEditFiles: currentUserRole === "Admin" || currentUserRole === "Programmer"

    property string activeTpFileName: "None"
    property string activePrFileName: "None"

    onShowingAdminPageChanged: {
        // We must check if mainAppLoader is ready before calling functions on its children
        if (showingAdminPage && mainAppLoader.status === Loader.Ready) {
            mainAppLoader.item.closeLeftPopups();
            mainAppLoader.item.closeRightPopups();
        }
    }

    Settings {
        id: appSettings
        property string lastIp: "100.111.250.11"
    }

    // ========================================================
    // 1. REUSABLE LOADING OVERLAY
    // ========================================================
    Rectangle {
        id: loadingOverlay
        anchors.fill: parent
        color: "#1E1E2E"
        z: 9999 // Ensure it stays on top of everything
        opacity: 1
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 400
            }
        }

        property string loadingText: "Initializing System..."

        function show(text) {
            loadingText = text;
            opacity = 1;
        }

        function hide() {
            opacity = 0;
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 24

            Image {
                source: "logo.png"
                Layout.alignment: Qt.AlignHCenter
                sourceSize.width: 120
                sourceSize.height: 120
                fillMode: Image.PreserveAspectFit
            }

            Text {
                text: "🤖 Smart Robot Controller"
                color: textMain
                font.pixelSize: 28
                font.bold: true
                font.letterSpacing: 1.5
                Layout.alignment: Qt.AlignHCenter
            }

            BusyIndicator {
                Layout.alignment: Qt.AlignHCenter
                width: 50
                height: 50
            }

            Text {
                text: loadingOverlay.loadingText
                color: primaryColor
                font.pixelSize: 14
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    // ========================================================
    // NATIVE C++ BACKEND
    // ========================================================
    ClientBackend {
        id: robotController
        authId: HardwareId

        onLoginAccepted: function (role) {
            currentUserRole = role;
            currentUserName = loginPopup.pendingUser;

            loadingOverlay.hide();
            loginPopup.close();

            if (role === "Admin") {
                adminChoicePopup.open();
            } else {
                showingAdminPage = false;
            }
        }

        onLoginRejected: function (message) {
            loadingOverlay.hide();
            loginPopup.showError(message);
        }

        onConnectionClosed: function () {
            console.log("Connection closed or rejected by server.");
            loginPopup.open();
            showingAdminPage = false;
        }

        onUserListResult: function (roleType, users) {
            if (mainAppLoader.status === Loader.Ready) {
                mainAppLoader.item.refreshAdminUsers(roleType, users);
            }
        }

        onUserModificationResult: function () {
            if (showingAdminPage && mainAppLoader.status === Loader.Ready) {
                mainAppLoader.item.requestAdminAllUsers();
            }
        }

        onGraphUpdate: function (data) {
            if (mainAppLoader.status === Loader.Ready) {
                mainAppLoader.item.updateGraph(data);
            }
        }
    }

    Component.onCompleted: {
        robotController.authId = HardwareId;
        robotController.targetIp = appSettings.lastIp;
        console.log("Hardware Device ID Loaded: " + robotController.authId);

        loadingOverlay.show("Loading 3D Environment...");
    }

    // ========================================================
    // 2. ASYNCHRONOUS UI LOADER
    // ========================================================
    Loader {
        id: mainAppLoader
        anchors.fill: parent
        asynchronous: true
        sourceComponent: mainUiContent

        onStatusChanged: {
            if (status === Loader.Ready) {
                loadingOverlay.hide();
                loginPopup.open();
            }
        }
    }
    // ========================================================
    // 3. THE HEAVY UI (Wrapped in a Component)
    // ========================================================
    Component {
        id: mainUiContent

        Item {
            anchors.fill: parent
            anchors.margins: 12

            // Expose internal functions to the root window so the Backend can call them
            function updateGraph(data) {
                rightPanelControl.updateGraph(data);
            }
            function closeLeftPopups() {
                leftPanelControl.closeAllPopups();
            }
            function closeRightPopups() {
                rightPanelControl.closeAllPopups();
            }
            function refreshAdminUsers(roleType, users) {
                adminPage.refreshUsers(roleType, users);
            }
            function requestAdminAllUsers() {
                adminPage.requestAllUsers();
            }

            RowLayout {
                anchors.fill: parent
                spacing: 12
                visible: !showingAdminPage

                LeftPanel {
                    id: leftPanelControl
                    enabled: robotController.isWebClientConnected
                    opacity: enabled ? 1.0 : 0.4
                    Layout.preferredWidth: parent.width * 0.5
                    Layout.fillHeight: true
                    currentCoordinateSystem: rightPanelControl.jogTab

                    Component.onCompleted: {
                        if (typeof leftPanelControl.blueLineObj !== "undefined") {
                            robotController.blueLine = leftPanelControl.blueLineObj;
                        }
                        if (typeof leftPanelControl.redLineObj !== "undefined") {
                            robotController.redLine = leftPanelControl.redLineObj;
                        }
                    }
                }

                RightPanel {
                    id: rightPanelControl
                    enabled: robotController.isWebClientConnected
                    opacity: enabled ? 1.0 : 0.4
                    Layout.preferredWidth: parent.width * 0.5
                    Layout.fillHeight: true
                }
            }

            AdminPage {
                id: adminPage
                anchors.fill: parent
                visible: showingAdminPage
                onReturnToMain: showingAdminPage = false
                socket: robotController
            }
        }
    }

    // --- GLOBAL FUNCTION TO OPEN KEYPAD ---
    function showKeypad(targetTextField) {
        globalKeypad.x = (appWindow.width - globalKeypad.width) / 2;
        globalKeypad.y = (appWindow.height - globalKeypad.height) / 2;
        globalKeypad.openFor(targetTextField);
    }

    VirtualKeypad {
        id: globalKeypad
    }

    // ========================================================
    // EXTERNAL SEPARATED COMPONENTS
    // ========================================================
    LoginPopup {
        id: loginPopup
        lastIp: appSettings.lastIp
        property string pendingUser: ""

        onLoginRequested: function (ip, role, user, pass) {
            loadingOverlay.show("Authenticating...");

            if (user === "dummy" && pass === "dummy") {
                console.log("[DEBUG] Dummy Login Bypass Activated!");
                robotController.isWebClientConnected = true;
                currentUserRole = "Admin";
                currentUserName = "Dummy";

                loadingOverlay.hide();
                loginPopup.close();
                adminChoicePopup.open();
                return;
            }

            pendingUser = user;
            appSettings.lastIp = ip;
            robotController.connectAndLogin(ip, role, user, pass);
        }
    }

    Popup {
        id: adminChoicePopup
        anchors.centerIn: parent
        width: 400
        height: 250
        modal: true
        closePolicy: Popup.NoAutoClose

        Overlay.modal: Rectangle {
            color: "#CC0a0a12"
        }

        background: Rectangle {
            color: panelBg
            border.color: primaryColor
            border.width: 2
            radius: 8
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 25
            spacing: 20

            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8

                Text {
                    text: "🔓"
                    font.pixelSize: 32
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: "ADMIN ACCESS GRANTED"
                    color: "#00E676"
                    font.pixelSize: 18
                    font.bold: true
                    font.letterSpacing: 1.5
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: "Where would you like to navigate?"
                    color: "#B0BEC5"
                    font.pixelSize: 13
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 15

                Button {
                    id: mainScreenBtn
                    text: "MAIN SCREEN"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45

                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        font.pixelSize: 13
                        font.letterSpacing: 1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: mainScreenBtn.pressed ? Qt.darker("#40C4FF", 1.2) : "#40C4FF"
                        radius: 4
                    }
                    onClicked: {
                        adminChoicePopup.close();
                        showingAdminPage = false;
                    }
                }

                Button {
                    id: adminPageBtn
                    text: "ADMIN PAGE"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45

                    contentItem: Text {
                        text: parent.text
                        color: "#1E1E2E"
                        font.bold: true
                        font.pixelSize: 13
                        font.letterSpacing: 1
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: adminPageBtn.pressed ? Qt.darker("#00E676", 1.2) : "#00E676"
                        radius: 4
                    }
                    onClicked: {
                        adminChoicePopup.close();
                        showingAdminPage = true;
                    }
                }
            }
        }
    }

    Popup {
        id: powerLockoutPopup
        anchors.centerIn: Overlay.overlay
        width: 420
        height: 240
        modal: true
        closePolicy: Popup.NoAutoClose

        property bool isLocked: robotController.powerLockout
        onIsLockedChanged: {
            if (isLocked)
                powerLockoutPopup.open();
            else
                powerLockoutPopup.close();
        }

        Overlay.modal: Rectangle {
            color: "#DD000000"
        }

        background: Rectangle {
            color: "#27273A"
            border.color: "#FF5252"
            border.width: 2
            radius: 8
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Text {
                text: "⛔ SAFETY LOCKOUT: LOW POWER"
                color: "#FF5252"
                font.bold: true
                font.pixelSize: 18
                Layout.alignment: Qt.AlignHCenter
            }

            Text {
                text: "HMI battery is at " + robotController.batteryLevel + "%.\n\nOperating the robot with critically low battery risks a sudden loss of control.\n\nPlease connect the AC charger to restore interface access."
                color: "white"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                Text {
                    text: "🔌"
                    font.pixelSize: 24
                }
                Text {
                    text: "Waiting for power connection..."
                    color: "#FFA726"
                    font.bold: true
                    font.pixelSize: 14
                    font.letterSpacing: 1
                }
            }
        }
    }
}
