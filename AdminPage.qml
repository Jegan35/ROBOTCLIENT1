import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15



Rectangle {
    id: root
    color: "#1E1E2E"
    radius: 8

    property var socket: null
    property color primaryColor: "#40C4FF"
    property color panelBg: "#27273A"
    property color inputBg: "#151520"
    property color borderColor: "#3B3B50"

    // Internal State
    property string activeCreateRole: "Operator"
    property var allProgrammersList: []
    property var allOperatorsList: []

    signal returnToMain

    // --- WEBSOCKET DATA RECEIVER ---
    function refreshUsers(role, listData) {
        if (role === "Programmer") {
            allProgrammersList = listData;
            updateProgrammerFilter();
        } else if (role === "Operator") {
            allOperatorsList = listData;
            updateOperatorFilter();
        }
    }

    // --- SEARCH FILTER LOGIC ---
    function updateProgrammerFilter() {
        var term = searchProgInput.text.toLowerCase().trim();
        progModel.clear();
        for (var i = 0; i < allProgrammersList.length; i++) {
            var uName = allProgrammersList[i].username || "";
            var uPass = allProgrammersList[i].password || "";
            if (term === "" || uName.toLowerCase().indexOf(term) !== -1) {
                progModel.append({
                    "username": uName,
                    "password": uPass // <--- Store password in the model
                    ,
                    "role": "Programmer"
                });
            }
        }
    }

    function updateOperatorFilter() {
        var term = searchOperInput.text.toLowerCase().trim();
        operModel.clear();
        for (var i = 0; i < allOperatorsList.length; i++) {
            var uName = allOperatorsList[i].username || "";
            var uPass = allOperatorsList[i].password || "";
            if (term === "" || uName.toLowerCase().indexOf(term) !== -1) {
                operModel.append({
                    "username": uName,
                    "password": uPass // <--- Store password in the model
                    ,
                    "role": "Operator"
                });
            }
        }
    }
    onVisibleChanged: {
        if (visible && socket && socket.isWebClientConnected) {
            requestAllUsers();
        }
    }

    function requestAllUsers() {
        if (socket) {
            socket.sendTextMessage(JSON.stringify({
                "command": "GET_USERS",
                "role_type": "Programmer"
            }));
            socket.sendTextMessage(JSON.stringify({
                "command": "GET_USERS",
                "role_type": "Operator"
            }));
        }
    }

    // --- PROFESSIONAL VALIDATION LOGIC ---
    function checkUserExists(newUsername) {
        var term = newUsername.toLowerCase();
        if (term === "admin")
            return "Admin";

        // Must check .username because the list now holds objects!
        for (var i = 0; i < allProgrammersList.length; i++) {
            if (allProgrammersList[i].username.toLowerCase() === term)
                return "Programmer";
        }
        for (var j = 0; j < allOperatorsList.length; j++) {
            if (allOperatorsList[j].username.toLowerCase() === term)
                return "Operator";
        }
        return "";
    }

    Popup {
        id: updateUserPopup
        anchors.centerIn: parent
        width: 350
        height: 320
        modal: true
        focus: true
        closePolicy: Popup.NoAutoClose

        property string targetRole: ""
        property string targetUser: ""
        property bool showPassword: false

        // UPDATE THIS FUNCTION TO ACCEPT THE PASSWORD
        function openForUser(r, u, p) {
            targetRole = r;
            targetUser = u;
            updateUserInput.text = u;
            updatePassInput.text = p; // <--- Auto-fill the old password
            showPassword = false;
            open();
        }

        background: Rectangle {
            color: root.panelBg
            border.color: "#FFAB40"
            border.width: 2
            radius: 8
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 25
            spacing: 15

            Text {
                text: "UPDATE " + updateUserPopup.targetRole.toUpperCase()
                color: "#FFAB40"
                font.bold: true
                font.pixelSize: 18
                Layout.alignment: Qt.AlignHCenter
            }

            // --- NOW EDITABLE ---
            TextField {
                id: updateUserInput
                color: "white"
                font.pixelSize: 14
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                leftPadding: 15
                readOnly: true // Read-only for native keyboard, handled by custom keypad
                background: Rectangle {
                    color: root.inputBg
                    border.color: updateUserInput.activeFocus ? "#FFAB40" : root.borderColor
                    radius: 4
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        updateUserInput.forceActiveFocus();
                        Qt.inputMethod.hide();
                        appWindow.showKeypad(updateUserInput);
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 45
                color: root.inputBg
                border.color: updatePassInput.activeFocus ? "#FFAB40" : root.borderColor
                radius: 4
                RowLayout {
                    anchors.fill: parent
                    spacing: 0
                    TextField {
                        id: updatePassInput
                        placeholderText: "Enter New Password"
                        color: "white"
                        font.pixelSize: 14
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        leftPadding: 15
                        echoMode: updateUserPopup.showPassword ? TextInput.Normal : TextInput.Password
                        background: null
                        readOnly: true
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                updatePassInput.forceActiveFocus();
                                Qt.inputMethod.hide();
                                appWindow.showKeypad(updatePassInput);
                            }
                        }
                    }
                    Button {
                        text: updateUserPopup.showPassword ? "HIDE" : "SHOW"
                        Layout.preferredWidth: 60
                        Layout.fillHeight: true
                        background: null
                        contentItem: Text {
                            text: parent.text
                            color: "#FFAB40"
                            font.bold: true
                            font.pixelSize: 11
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        onClicked: updateUserPopup.showPassword = !updateUserPopup.showPassword
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Button {
                    text: "CANCEL"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    background: Rectangle {
                        color: "#3B3B50"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: updateUserPopup.close()
                }
                Button {
                    text: "CONFIRM"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    background: Rectangle {
                        color: "#FFAB40"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#1E1E2E"
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        if (updateUserInput.text.trim() === "" || updatePassInput.text.trim() === "")
                            return;
                        var req = {
                            "command": "MODIFY_USER",
                            "role_type": updateUserPopup.targetRole,
                            "target_user": updateUserPopup.targetUser,
                            "new_user": updateUserInput.text.trim() // Send new username
                            ,
                            "new_pass": updatePassInput.text.trim()
                        };
                        if (socket)
                            socket.sendTextMessage(JSON.stringify(req));
                        updateUserPopup.close();
                    }
                }
            }
        }
    }
    Popup {
        id: deleteUserPopup
        anchors.centerIn: parent
        width: 350
        height: 200
        modal: true
        focus: true
        closePolicy: Popup.NoAutoClose

        property string targetRole: ""
        property string targetUser: ""

        function confirmDelete(r, u) {
            targetRole = r;
            targetUser = u;
            open();
        }

        background: Rectangle {
            color: root.panelBg
            border.color: "#FF5252"
            border.width: 2
            radius: 8
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Text {
                text: "⚠️ DELETE USER"
                color: "#FF5252"
                font.bold: true
                font.pixelSize: 18
                Layout.alignment: Qt.AlignHCenter
            }
            Text {
                text: "Are you sure you want to delete\n" + deleteUserPopup.targetUser + "?"
                color: "white"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                Button {
                    text: "CANCEL"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    background: Rectangle {
                        color: "#3B3B50"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: deleteUserPopup.close()
                }
                Button {
                    text: "DELETE"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    background: Rectangle {
                        color: "#FF5252"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        var req = {
                            "command": "DELETE_USER",
                            "role_type": deleteUserPopup.targetRole,
                            "target_user": deleteUserPopup.targetUser
                        };
                        if (socket)
                            socket.sendTextMessage(JSON.stringify(req));
                        deleteUserPopup.close();
                    }
                }
            }
        }
    }

    // ==========================================================
    // ERROR NOTIFICATION POPUP
    // ==========================================================
    Popup {
        id: errorPopup
        anchors.centerIn: parent
        width: 380
        height: 220
        modal: true
        focus: true
        closePolicy: Popup.NoAutoClose

        property string errorTitle: "ERROR"
        property string errorMessage: ""

        function showError(title, message) {
            errorTitle = title;
            errorMessage = message;
            open();
        }

        background: Rectangle {
            color: root.panelBg
            border.color: "#FF5252"
            border.width: 2
            radius: 8
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            Text {
                text: "⚠️ " + errorPopup.errorTitle
                color: "#FF5252"
                font.bold: true
                font.pixelSize: 18
                Layout.alignment: Qt.AlignHCenter
            }
            Text {
                text: errorPopup.errorMessage
                color: "white"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
            }

            Item {
                Layout.fillHeight: true
            }

            Button {
                text: "ACKNOWLEDGE"
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                background: Rectangle {
                    color: "#3B3B50"
                    radius: 4
                }
                contentItem: Text {
                    text: parent.text
                    color: "white"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                onClicked: errorPopup.close()
            }
        }
    }
    // ==========================================================
    // MAIN LAYOUT
    // ==========================================================
    RowLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 15

        // --- LEFT PANEL (20%) - CREATION & NAVIGATION ---
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: parent.width * 0.20 // 20% width
            color: root.panelBg
            border.color: root.borderColor
            border.width: 1
            radius: 6

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 20

                Text {
                    text: "ADMIN PANEL"
                    color: root.primaryColor
                    font.bold: true
                    font.pixelSize: 18
                    font.letterSpacing: 1
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: root.borderColor
                }

                Item {
                    Layout.preferredHeight: 10
                }

                Text {
                    text: "CREATE NEW USER"
                    color: "#00E676"
                    font.bold: true
                    font.pixelSize: 14
                }

                // --- ANIMATED ROLE SLIDER ---
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    color: root.inputBg
                    border.color: root.borderColor
                    radius: 22

                    Rectangle {
                        width: parent.width / 2
                        height: parent.height
                        radius: 22
                        color: "#00E676"
                        x: root.activeCreateRole === "Operator" ? 0 : width
                        Behavior on x {
                            NumberAnimation {
                                duration: 250
                                easing.type: Easing.OutQuart
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 0
                        MouseArea {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.activeCreateRole = "Operator"
                            Text {
                                text: "Operator"
                                anchors.centerIn: parent
                                font.bold: true
                                color: root.activeCreateRole === "Operator" ? "#1E1E2E" : "#777"
                            }
                        }
                        MouseArea {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            onClicked: root.activeCreateRole = "Programmer"
                            Text {
                                text: "Programmer"
                                anchors.centerIn: parent
                                font.bold: true
                                color: root.activeCreateRole === "Programmer" ? "#1E1E2E" : "#777"
                            }
                        }
                    }
                }

                TextField {
                    id: newUserInput
                    placeholderText: "New Username"
                    color: "white"
                    font.pixelSize: 14
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    leftPadding: 15
                    readOnly: true // <--- 1. ADD THIS
                    background: Rectangle {
                        color: root.inputBg
                        border.color: newUserInput.activeFocus ? "#00E676" : root.borderColor
                        radius: 4
                    }
                    // <--- 2. ADD THIS
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            newUserInput.forceActiveFocus();
                            Qt.inputMethod.hide();
                            appWindow.showKeypad(newUserInput);
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    color: root.inputBg
                    border.color: newPassInput.activeFocus ? "#00E676" : root.borderColor
                    radius: 4
                    property bool showNewPass: false
                    RowLayout {
                        anchors.fill: parent
                        spacing: 0
                        TextField {
                            id: newPassInput
                            placeholderText: "New Password"
                            color: "white"
                            font.pixelSize: 14
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            leftPadding: 15
                            echoMode: parent.parent.showNewPass ? TextInput.Normal : TextInput.Password
                            background: null
                            readOnly: true // <--- 1. ADD THIS
                            // <--- 2. ADD THIS
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    newPassInput.forceActiveFocus();
                                    Qt.inputMethod.hide();
                                    appWindow.showKeypad(newPassInput);
                                }
                            }
                        }
                        Button {
                            text: parent.parent.showNewPass ? "HIDE" : "SHOW"
                            Layout.preferredWidth: 60
                            Layout.fillHeight: true
                            background: null
                            contentItem: Text {
                                text: parent.text
                                color: "#00E676"
                                font.bold: true
                                font.pixelSize: 11
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            onClicked: parent.parent.showNewPass = !parent.parent.showNewPass
                        }
                    }
                }

                Button {
                    text: "ADD USER"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    background: Rectangle {
                        color: "#00E676"
                        radius: 4
                        opacity: parent.down ? 0.8 : 1.0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#1E1E2E"
                        font.bold: true
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        var newUser = newUserInput.text.trim();
                        var newPass = newPassInput.text.trim();

                        // 1. Check for empty fields
                        if (newUser === "" || newPass === "") {
                            errorPopup.showError("Missing Information", "Please provide both a username and a password.");
                            return;
                        }

                        // 2. Minimum length constraint
                        if (newUser.length < 3) {
                            errorPopup.showError("Invalid Username", "Usernames must be at least 3 characters long.");
                            return;
                        }

                        // 3. Check for duplicates across the entire system
                        var existingRole = checkUserExists(newUser);
                        if (existingRole !== "") {
                            errorPopup.showError("User Already Exists", "The username '" + newUser + "' is already registered as an " + existingRole + ".\n\nPlease choose a unique username.");
                            return;
                        }

                        // 4. If all checks pass, send creation request
                        var req = {
                            "command": "CREATE_USER",
                            "role_type": root.activeCreateRole,
                            "new_user": newUser,
                            "new_pass": newPass
                        };

                        if (socket) {
                            socket.sendTextMessage(JSON.stringify(req));
                        }

                        // Clear inputs after successful submission
                        newUserInput.text = "";
                        newPassInput.text = "";
                    }
                }

                Item {
                    Layout.preferredHeight: 10
                }

                Button {
                    text: "JOINT LIMITS"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 45
                    background: Rectangle {
                        color: "#0091EA"
                        radius: 4
                        opacity: parent.down ? 0.8 : 1.0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: jointLimitsPopup.open()
                }

                Item {
                    Layout.fillHeight: true
                } // Pu
                Button {
                    text: "RETURN TO MAIN"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    background: Rectangle {
                        color: "#3B3B50"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: root.returnToMain()
                }
            }
        }

        // --- RIGHT PANEL (80%) - DATABASE VIEWS ---
        ColumnLayout {
            Layout.fillHeight: true
            Layout.fillWidth: true
            spacing: 15

            // --- TOGGLED PROGRAMMERS LIST ---
            Rectangle {
                visible: root.activeCreateRole === "Programmer" // <--- ADDED LINE
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: root.panelBg
                border.color: root.borderColor
                border.width: 1
                radius: 6

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "PROGRAMMER DATABASE"
                            color: "#FFAB40"
                            font.bold: true
                            font.pixelSize: 16
                            Layout.fillWidth: true
                        }
                        TextField {
                            id: searchProgInput
                            placeholderText: "🔍 Search Programmers..."
                            color: "white"
                            // font.pixelSize: 14; Layout.preferredWidth: 250; Layout.preferredHeight: 35; leftPadding: 10
                            readOnly: true // <--- 1. ADD THIS
                            background: Rectangle {
                                color: root.inputBg
                                border.color: root.borderColor
                                radius: 4
                            }
                            onTextChanged: root.updateProgrammerFilter()
                            // <--- 2. ADD THIS
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    searchProgInput.forceActiveFocus();
                                    Qt.inputMethod.hide();
                                    appWindow.showKeypad(searchProgInput);
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: root.borderColor
                    }

                    ListView {
                        id: progListView
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 8
                        model: ListModel {
                            id: progModel
                        }
                        delegate: userRowDelegate

                        // --- PROFESSIONAL SCROLLBAR ---
                        ScrollBar.vertical: ScrollBar {
                            active: true
                            contentItem: Rectangle {
                                implicitWidth: 6
                                radius: 3
                                color: parent.pressed ? root.primaryColor : "#3B3B50"
                            }
                        }
                    }
                }

                Text {
                    text: "No Programmers found."
                    color: "#777"
                    font.pixelSize: 14
                    anchors.centerIn: parent
                    visible: progModel.count === 0
                }
            }

            // --- TOGGLED OPERATORS LIST ---
            Rectangle {
                visible: root.activeCreateRole === "Operator" // <--- ADDED LINE
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: root.panelBg
                border.color: root.borderColor
                border.width: 1
                radius: 6

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "OPERATOR DATABASE"
                            color: "#0091EA"
                            font.bold: true
                            font.pixelSize: 16
                            Layout.fillWidth: true
                        }
                        TextField {
                            id: searchOperInput
                            placeholderText: "🔍 Search Operators..."
                            color: "white"
                            font.pixelSize: 14
                            readOnly: true
                            Layout.preferredWidth: 250
                            Layout.preferredHeight: 35
                            leftPadding: 10
                            background: Rectangle {
                                color: root.inputBg
                                border.color: root.borderColor
                                radius: 4
                            }
                            onTextChanged: root.updateOperatorFilter()

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    searchOperInput.forceActiveFocus();
                                    Qt.inputMethod.hide();
                                    appWindow.showKeypad(searchOperInput);
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: root.borderColor
                    }

                    ListView {
                        id: operListView
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 8
                        model: ListModel {
                            id: operModel
                        }
                        delegate: userRowDelegate

                        // --- PROFESSIONAL SCROLLBAR ---
                        ScrollBar.vertical: ScrollBar {
                            active: true
                            contentItem: Rectangle {
                                implicitWidth: 6
                                radius: 3
                                color: parent.pressed ? root.primaryColor : "#3B3B50"
                            }
                        }
                    }
                }

                Text {
                    text: "No Operators found."
                    color: "#777"
                    font.pixelSize: 14
                    anchors.centerIn: parent
                    visible: operModel.count === 0
                }
            }
        }
    }

    // ==========================================================
    // REUSABLE DELEGATE FOR USER ROWS
    // ==========================================================
    Component {
        id: userRowDelegate
        Rectangle {
            width: ListView.view ? ListView.view.width : 0
            height: 50
            color: "#151520"
            border.color: "#3B3B50"
            radius: 6

            RowLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 15

                Text {
                    text: "👤"
                    font.pixelSize: 18
                    color: "#aaa"
                    Layout.leftMargin: 5
                }

                Text {
                    text: model.username
                    color: "white"
                    font.pixelSize: 15
                    font.bold: true
                    font.family: "Monospace"
                    Layout.preferredWidth: 150
                }

                Item {
                    Layout.fillWidth: true
                } // Pushes remaining elements right

                // Secured Password Indicator
                Rectangle {
                    Layout.preferredWidth: 120
                    Layout.fillHeight: true
                    color: "#1E1E2E"
                    border.color: "#3B3B50"
                    radius: 4
                    Text {
                        text: "••••••••"
                        color: "#666"
                        font.bold: true
                        font.pixelSize: 18
                        font.letterSpacing: 2
                        anchors.centerIn: parent
                    }
                }

                Button {
                    text: "UPDATE"
                    Layout.preferredWidth: 90
                    Layout.fillHeight: true
                    background: Rectangle {
                        color: "#FFAB40"
                        radius: 4
                        opacity: parent.down ? 0.8 : 1.0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "#1E1E2E"
                        font.bold: true
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: updateUserPopup.openForUser(model.role, model.username, model.password)
                }

                Button {
                    text: "DELETE"
                    Layout.preferredWidth: 90
                    Layout.fillHeight: true
                    background: Rectangle {
                        color: "#FF5252"
                        radius: 4
                        opacity: parent.down ? 0.8 : 1.0
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: deleteUserPopup.confirmDelete(model.role, model.username)
                }
            }
        }
    }

    Popup {
            id: jointLimitsPopup
            anchors.centerIn: parent
            width: 480
            height: 520
            modal: true
            closePolicy: Popup.NoAutoClose

            background: Rectangle {
                color: root.panelBg
                border.color: "#0091EA"
                border.width: 2
                radius: 8
            }

            onOpened: {
                if(socket) socket.requestJointLimits();
            }

            Connections {
                target: socket
                function onJointLimitsChanged() {
                    var limits = socket.jointLimits;
                    if (!limits) return;

                    j1Min.text = limits["j1_min"] !== undefined ? limits["j1_min"] : "";
                    j1Max.text = limits["j1_max"] !== undefined ? limits["j1_max"] : "";
                    j2Min.text = limits["j2_min"] !== undefined ? limits["j2_min"] : "";
                    j2Max.text = limits["j2_max"] !== undefined ? limits["j2_max"] : "";
                    j3Min.text = limits["j3_min"] !== undefined ? limits["j3_min"] : "";
                    j3Max.text = limits["j3_max"] !== undefined ? limits["j3_max"] : "";
                    j4Min.text = limits["j4_min"] !== undefined ? limits["j4_min"] : "";
                    j4Max.text = limits["j4_max"] !== undefined ? limits["j4_max"] : "";
                    j5Min.text = limits["j5_min"] !== undefined ? limits["j5_min"] : "";
                    j5Max.text = limits["j5_max"] !== undefined ? limits["j5_max"] : "";
                    j6Min.text = limits["j6_min"] !== undefined ? limits["j6_min"] : "";
                    j6Max.text = limits["j6_max"] !== undefined ? limits["j6_max"] : "";
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 25
                spacing: 15

                Text {
                    text: "⚙️ JOINT LIMIT CONFIGURATION"
                    color: "#0091EA"
                    font.bold: true
                    font.pixelSize: 18
                    Layout.alignment: Qt.AlignHCenter
                }

                GridLayout {
                    columns: 3
                    columnSpacing: 15
                    rowSpacing: 10
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true

                    // Headers
                    Text { text: "AXIS"; color: "#B0BEC5"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    Text { text: "MIN LIMIT (-)"; color: "#B0BEC5"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    Text { text: "MAX LIMIT (+)"; color: "#B0BEC5"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }

                    // J1
                    Text { text: "J1"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    TextField { id: j1Min; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j1Min.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j1Min.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j1Min); } } }
                    TextField { id: j1Max; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j1Max.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j1Max.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j1Max); } } }

                    // J2
                    Text { text: "J2"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    TextField { id: j2Min; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j2Min.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j2Min.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j2Min); } } }
                    TextField { id: j2Max; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j2Max.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j2Max.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j2Max); } } }

                    // J3
                    Text { text: "J3"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    TextField { id: j3Min; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j3Min.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j3Min.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j3Min); } } }
                    TextField { id: j3Max; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j3Max.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j3Max.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j3Max); } } }

                    // J4
                    Text { text: "J4"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    TextField { id: j4Min; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j4Min.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j4Min.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j4Min); } } }
                    TextField { id: j4Max; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j4Max.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j4Max.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j4Max); } } }

                    // J5
                    Text { text: "J5"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    TextField { id: j5Min; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j5Min.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j5Min.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j5Min); } } }
                    TextField { id: j5Max; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j5Max.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j5Max.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j5Max); } } }

                    // J6
                    Text { text: "J6"; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
                    TextField { id: j6Min; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j6Min.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j6Min.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j6Min); } } }
                    TextField { id: j6Max; color: "white"; font.pixelSize: 14; readOnly: true; Layout.preferredWidth: 100; Layout.preferredHeight: 35; background: Rectangle{color: root.inputBg; border.color: j6Max.activeFocus ? "#FFAB40" : root.borderColor; radius: 4} MouseArea { anchors.fill: parent; onClicked: { j6Max.forceActiveFocus(); Qt.inputMethod.hide(); appWindow.showKeypad(j6Max); } } }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "DEFAULT"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        background: Rectangle { color: "#FF5252"; radius: 4 }
                        contentItem: Text { text: parent.text; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: {
                            if(socket) socket.resetJointLimits();
                        }
                    }
                    Button {
                        text: "CANCEL"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        background: Rectangle { color: "#3B3B50"; radius: 4 }
                        contentItem: Text { text: parent.text; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: jointLimitsPopup.close()
                    }
                    Button {
                        text: "UPDATE"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        background: Rectangle { color: "#00E676"; radius: 4 }
                        contentItem: Text { text: parent.text; color: "#1E1E2E"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: {
                            var limitsObj = {
                                "j1_min": parseFloat(j1Min.text), "j1_max": parseFloat(j1Max.text),
                                "j2_min": parseFloat(j2Min.text), "j2_max": parseFloat(j2Max.text),
                                "j3_min": parseFloat(j3Min.text), "j3_max": parseFloat(j3Max.text),
                                "j4_min": parseFloat(j4Min.text), "j4_max": parseFloat(j4Max.text),
                                "j5_min": parseFloat(j5Min.text), "j5_max": parseFloat(j5Max.text),
                                "j6_min": parseFloat(j6Min.text), "j6_max": parseFloat(j6Max.text)
                            };
                            if(socket) socket.updateJointLimits(limitsObj);
                            jointLimitsPopup.close();
                        }
                    }
                }
            }
        }
}
