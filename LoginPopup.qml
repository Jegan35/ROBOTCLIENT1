import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Popup {
    id: root
    anchors.centerIn: parent
    width: parent.width
    height: parent.height
    modal: true
    focus: true
    closePolicy: Popup.NoAutoClose

    // Properties to communicate with Main.qml
    property string lastIp: ""
    property color panelBg: "#27273A"
    property color inputBg: "#151520"
    property color borderColor: "#3B3B50"
    property color accentColor: "#40C4FF"

    // NEW: Track selected role, defaults to Admin
    property string selectedRole: "Admin"

    // NEW: Error tracking
    property string errorMessage: ""

    signal loginRequested(string ip, string role, string user, string pass)

    function showError(msg) {
        errorMessage = msg;
    }

    background: Rectangle {
        color: "#CC0a0a12" // Industrial dark blurred background
    }

    Rectangle {
        width: 400
        // Dynamically adjust height to fit the error banner if it's visible
        height: root.errorMessage !== "" ? 530 : 480
        anchors.centerIn: parent
        color: root.panelBg
        border.color: root.errorMessage !== "" ? "#FF5252" : root.borderColor
        border.width: 2
        radius: 8

        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutQuart } }

        // Top accent line
        Rectangle {
            width: parent.width
            height: 4
            color: root.errorMessage !== "" ? "#FF5252" : root.accentColor
            anchors.top: parent.top
            radius: 8
            Rectangle {
                width: parent.width; height: 2
                color: root.errorMessage !== "" ? "#FF5252" : root.accentColor
                anchors.bottom: parent.bottom
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 25

            Text {
                text: "SYSTEM AUTHENTICATION"
                color: root.errorMessage !== "" ? "#FF5252" : root.accentColor
                font.pixelSize: 20
                font.bold: true
                font.letterSpacing: 1
                Layout.alignment: Qt.AlignHCenter
            }

            // --- INDUSTRIAL ERROR BANNER ---
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: errorText.implicitHeight + 20
                color: "#2A1115" // Deep dark red background
                border.color: "#FF5252"
                border.width: 1
                radius: 4
                visible: root.errorMessage !== ""

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10
                    Text { text: "⚠️"; font.pixelSize: 16 }
                    Text {
                        id: errorText
                        text: root.errorMessage
                        color: "#FF5252"
                        font.bold: true
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // --- NEW: ROLE SELECTION (Segmented Control) ---
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                color: root.inputBg
                border.color: root.borderColor
                border.width: 1
                radius: 4
                clip: true // Keeps the active state highlight within the rounded corners

                Row {
                    anchors.fill: parent

                    Repeater {
                        model: ["Operator", "Programmer", "Admin"]

                        Rectangle {
                            width: parent.width / 3
                            height: parent.height
                            color: root.selectedRole === modelData ? root.accentColor : "transparent"

                            // Internal vertical separators
                            Rectangle {
                                anchors.right: parent.right
                                width: 1
                                height: parent.height
                                color: root.borderColor
                                visible: index < 2 // Don't draw line after the last item
                            }

                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                // Dark text on active (for contrast), light text on inactive
                                color: root.selectedRole === modelData ? "#1E1E2E" : "#A0A0B5"
                                font.pixelSize: 15
                                font.bold: root.selectedRole === modelData
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    root.selectedRole = modelData;
                                    root.errorMessage = ""; // Clear error on change, just like the old ComboBox
                                }
                            }
                        }
                    }
                }
            }

            TextField {
                id: ipInput
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                placeholderText: "Server IP"
                placeholderTextColor: "#555577"
                text: root.lastIp
                color: "white"
                font.pixelSize: 16
                font.family: "Monospace"
                leftPadding: 10
                readOnly: true
                onTextChanged: root.errorMessage = "" // Clear error on edit
                background: Rectangle {
                    color: root.inputBg
                    border.color: ipInput.activeFocus ? root.accentColor : root.borderColor
                    border.width: ipInput.activeFocus ? 2 : 1
                    radius: 4
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: { ipInput.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(ipInput); }
                }
            }

            TextField {
                id: userInput
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                placeholderText: "Username"
                placeholderTextColor: "#555577"
                text: "admin" // <-- ADDED DEFAULT TEXT HERE
                color: "white"
                font.pixelSize: 16
                leftPadding: 10
                readOnly: true
                onTextChanged: root.errorMessage = "" // Clear error on edit
                background: Rectangle {
                    color: root.inputBg
                    border.color: userInput.activeFocus ? root.accentColor : root.borderColor
                    border.width: userInput.activeFocus ? 2 : 1
                    radius: 4
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: { userInput.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(userInput); }
                }
            }

            TextField {
                id: passInput
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                placeholderText: "Password"
                placeholderTextColor: "#555577"
                text: "1234" // <-- ADDED DEFAULT TEXT HERE
                echoMode: TextInput.Password
                color: "white"
                font.pixelSize: 16
                leftPadding: 10
                readOnly: true
                onTextChanged: root.errorMessage = "" // Clear error on edit
                background: Rectangle {
                    color: root.inputBg
                    border.color: passInput.activeFocus ? root.accentColor : root.borderColor
                    border.width: passInput.activeFocus ? 2 : 1
                    radius: 4
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: { passInput.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(passInput); }
                }
            }

            Item { Layout.fillHeight: true } // Spacer

            Button {
                text: root.errorMessage !== "" ? "RETRY CONNECTION" : "CONNECT & LOGIN"
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                contentItem: Text {
                    text: parent.text
                    color: "#1E1E2E"
                    font.bold: true
                    font.pixelSize: 16
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: root.errorMessage !== "" ? "#FFAB40" : "#00E676" // Turns Amber if retrying
                    radius: 4
                    opacity: parent.down ? 0.8 : 1.0
                }
                onClicked: {
                    root.errorMessage = ""; // Clear existing errors on attempt
                    // Passes the newly structured selectedRole
                    root.loginRequested(ipInput.text, root.selectedRole, userInput.text, passInput.text);
                }
            }
        }
    }

    // <-- UPDATED ONOPENED TO KEEP DEBUG PASSWORD
    onOpened: passInput.text = "1234"
}