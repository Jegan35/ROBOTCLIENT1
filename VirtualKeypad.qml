import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

// sabarish
Popup {
    id: keypadRoot

    // --- NEW: DYNAMIC INDUSTRIAL SCALING SYSTEM ---
    // 0 = Small (Glove-off), 1 = Medium (Standard), 2 = Large (Glove-on)
    property int sizeMode: 1
    readonly property real scaleF: sizeMode === 0 ? 0.8 : (sizeMode === 2 ? 1.3 : 1.0)

    width: 650 * scaleF // Scales dynamically
    height: 420 * scaleF
    modal: true
    focus: true

    // --- 1. PREVENT OUTSIDE CLICKS FROM CLOSING KEYBOARD ---
    closePolicy: Popup.NoAutoClose

    // --- THEME TOGGLE STATE ---
    // Start with false for light (Google) mode, true for original dark mode
    property bool isDarkTheme: true

    // --- DYNAMIC THEME PALETTE ---
    readonly property color colBackground: isDarkTheme ? "#1B1B29" : "#ECEFF1"
    readonly property color colSurface: isDarkTheme ? "#252535" : "#FFFFFF"
    readonly property color colAccent: isDarkTheme ? "#40C4FF" : "#1A73E8"
    readonly property color colDisplay: isDarkTheme ? "#0A0A12" : "#F8F9FA"

    readonly property color colTextMain: isDarkTheme ? "#FFFFFF" : "#202124"
    readonly property color colTextSec: isDarkTheme ? "#40C4FF" : "#5F6368"
    readonly property color colBorder: isDarkTheme ? "#353545" : "#D8D8D8"

    readonly property color colCrimson: "#D32F2F"
    readonly property color colForest: "#388E3C"
    readonly property color colSlate: "#546E7A"

    property var targetField: null
    property string targetTitle: "INPUT"

    // 0 = Lowercase, 1 = Uppercase, 2 = Symbols, 3 = Caps Lock
    property int keyboardMode: 0
    property bool hasBeenPositioned: false

    enter: Transition {
        NumberAnimation {
            property: "opacity"
            from: 0
            to: 1
            duration: 150
        }
    }
    exit: Transition {
        NumberAnimation {
            property: "opacity"
            from: 1
            to: 0
            duration: 150
        }
    }

    // Smooth resize animation when changing sizes
    Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }
    Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }

    function openFor(field, title = "ENTER VALUE") {
        targetField = field
        targetTitle = title ? title.toUpperCase() : "INPUT"
        displayInput.text = field.text

        displayInput.cursorPosition = displayInput.text.length
        displayInput.forceActiveFocus()

        keyboardMode = 0

        // --- 2. REMEMBER POSITION LOGIC ---
        if (!hasBeenPositioned && Overlay.overlay) {
            keypadRoot.x = (Overlay.overlay.width - keypadRoot.width) / 2
            keypadRoot.y = (Overlay.overlay.height - keypadRoot.height) / 2
            hasBeenPositioned = true
        }

        keypadRoot.open()
    }

    function handleInput(key, isDoubleClick) {
        if (typeof isDoubleClick === "undefined")
            isDoubleClick = false

        if (key === "SHIFT") {
            if (isDoubleClick) {
                keyboardMode = 3
            } else {
                if (keyboardMode === 0 || keyboardMode === 2) {
                    keyboardMode = 1
                } else if (keyboardMode === 1 || keyboardMode === 3) {
                    keyboardMode = 0
                }
            }
            return
        }

        if (key === "SYM") {
            keyboardMode = (keyboardMode === 2) ? 0 : 2
            return
        }
        if (key === "ABC") {
            keyboardMode = 0
            return
        }

        // --- PROFESSIONAL FIX: Use native remove() to preserve cursor state ---
        if (key === "⌫") {
            let cp = displayInput.cursorPosition
            if (cp > 0) {
                displayInput.remove(cp - 1, cp)
            }
            displayInput.forceActiveFocus()
            return
        }

        if (key === "OK") {
            if (targetField)
                targetField.text = displayInput.text
            keypadRoot.close()
            return
        }

        if (key === "CLR") {
            displayInput.clear() // Professional standard over text = ""
            displayInput.forceActiveFocus()
            return
        }

        // --- PROFESSIONAL FIX: Use native insert() to preserve cursor state ---
        let insertChar = (key === "SPACE") ? " " : key
        let cp = displayInput.cursorPosition
        displayInput.insert(cp, insertChar)

        displayInput.forceActiveFocus() // Ensure focus is kept after every keystroke

        if (keyboardMode === 1)
            keyboardMode = 0
    }

    function getKeyLayout() {
        if (keyboardMode === 2) {
            return [["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], ["+", "-", "*", "/", "=", "_", "€", "$", "£", "%"], ["ABC", "(", ")", "[", "]", "<", ">", "#", "⌫"], ["!", "?", ",", "SPACE", ".", "@"]]
        } else if (keyboardMode === 1 || keyboardMode === 3) {
            return [["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"], ["A", "S", "D", "F", "G", "H", "J", "K", "L"], ["SHIFT", "Z", "X", "C", "V", "B", "N", "M", "⌫"], ["SYM", ",", "SPACE", ".", "!"]]
        } else {
            return [["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"], ["a", "s", "d", "f", "g", "h", "j", "k", "l"], ["SHIFT", "z", "x", "c", "v", "b", "n", "m", "⌫"], ["SYM", ",", "SPACE", ".", "?"]]
        }
    }

    background: Item {
        MouseArea {
            anchors.fill: parent
            preventStealing: true
            hoverEnabled: true
            onPressed: mouse => mouse.accepted = true
        }

        Rectangle {
            id: mainBg
            anchors.fill: parent
            color: colBackground
            radius: 12
            border.color: isDarkTheme ? Qt.lighter(colBackground, 1.5) : colBorder
            border.width: 1
        }
        MultiEffect {
            source: mainBg
            anchors.fill: mainBg
            shadowEnabled: true
            shadowColor: "black"
            shadowBlur: 1.0
            shadowVerticalOffset: 12
            opacity: isDarkTheme ? 0.8 : 0.2
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10 * scaleF
        spacing: 8 * scaleF

        // 1. TITLE BAR & TOGGLES
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 45 * scaleF
            color: isDarkTheme ? colSurface : "#FFFFFF"
            radius: 8
            border.color: isDarkTheme ? "transparent" : colBorder
            border.width: isDarkTheme ? 0 : 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 15 * scaleF
                anchors.rightMargin: 8 * scaleF
                spacing: 8 * scaleF

                // --- DRAG HANDLE AREA ---
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    MouseArea {
                        id: dragArea
                        anchors.fill: parent
                        cursorShape: Qt.SizeAllCursor
                        preventStealing: true

                        property real startX: 0
                        property real startY: 0

                        onPressed: mouse => {
                            startX = mouse.x
                            startY = mouse.y
                            mouse.accepted = true
                        }
                        onPositionChanged: mouse => {
                            if (pressed) {
                                let targetX = keypadRoot.x + (mouse.x - startX)
                                let targetY = keypadRoot.y + (mouse.y - startY)

                                if (Overlay.overlay) {
                                    let maxX = Overlay.overlay.width - keypadRoot.width
                                    let maxY = Overlay.overlay.height - keypadRoot.height
                                    targetX = Math.max(0, Math.min(targetX, maxX))
                                    targetY = Math.max(0, Math.min(targetY, maxY))
                                }

                                keypadRoot.x = targetX
                                keypadRoot.y = targetY
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 10 * scaleF

                        Rectangle {
                            width: 8 * scaleF
                            height: 8 * scaleF
                            radius: 4 * scaleF
                            color: "#00E676"
                            Rectangle {
                                anchors.centerIn: parent
                                width: 12 * scaleF
                                height: 12 * scaleF
                                radius: 6 * scaleF
                                color: "#00E676"
                                opacity: 0.3
                                z: -1
                            }
                        }

                        Text {
                            text: "≡"
                            color: dragArea.pressed ? colAccent : colTextSec
                            font.pixelSize: 22 * scaleF
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            text: targetTitle
                            color: colTextSec
                            font.pixelSize: 12 * scaleF
                            font.bold: true
                            font.letterSpacing: 1.2
                        }

                        Item {
                            Layout.fillWidth: true
                        }
                    }
                }

                Button {
                    Layout.preferredHeight: 32 * scaleF
                    Layout.preferredWidth: 65 * scaleF
                    hoverEnabled: true
                    background: Rectangle {
                        color: parent.hovered ? (isDarkTheme ? "#32324A" : "#F3F4F6") : "transparent"
                        radius: 16 * scaleF
                    }
                    contentItem: Text {
                        text: sizeMode === 0 ? "SMALL" : (sizeMode === 1 ? "MEDIUM" : "LARGE")
                        color: sizeMode === 0 ? "#FFD700" : (sizeMode === 1 ? "#00E676" : "#FF5252")
                        font.pixelSize: 11 * scaleF
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: {
                        sizeMode = (sizeMode + 1) % 3

                        if (Overlay.overlay) {
                            let newWidth = 650 * (sizeMode === 0 ? 0.8 : (sizeMode === 2 ? 1.3 : 1.0))
                            let newHeight = 420 * (sizeMode === 0 ? 0.8 : (sizeMode === 2 ? 1.3 : 1.0))
                            let maxX = Overlay.overlay.width - newWidth
                            let maxY = Overlay.overlay.height - newHeight

                            if (keypadRoot.x > maxX) keypadRoot.x = Math.max(0, maxX)
                            if (keypadRoot.y > maxY) keypadRoot.y = Math.max(0, maxY)
                        }
                    }
                }

                Button {
                    Layout.preferredHeight: 32 * scaleF
                    Layout.preferredWidth: 40 * scaleF
                    hoverEnabled: true
                    background: Rectangle {
                        color: parent.hovered ? (isDarkTheme ? "#32324A" : "#F3F4F6") : "transparent"
                        radius: 16 * scaleF
                    }
                    contentItem: Text {
                        text: isDarkTheme ? "☀️" : "🌙"
                        font.pixelSize: 16 * scaleF
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    onClicked: isDarkTheme = !isDarkTheme
                }

                Button {
                    id: clearBtn
                    Layout.preferredHeight: 32 * scaleF
                    Layout.preferredWidth: 70 * scaleF

                    background: Rectangle {
                        color: clearBtn.pressed ? Qt.darker(colCrimson, 1.2) : colCrimson
                        radius: 4
                        border.color: Qt.darker(colCrimson, 1.5)
                        border.width: 1

                        Rectangle {
                            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                            anchors.margins: 1; height: 2; color: "#40FFFFFF"; radius: 3; visible: !clearBtn.pressed
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                            height: 4; color: Qt.darker(colCrimson, 1.8); radius: 4; visible: !clearBtn.pressed
                        }
                    }

                    contentItem: Text {
                        text: "🗑️ CLEAR"
                        color: "white"
                        font.pixelSize: 11 * scaleF
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        topPadding: clearBtn.pressed ? 2 : 0
                    }
                    onClicked: handleInput("CLR")
                }

                Button {
                    id: applyBtn
                    Layout.preferredHeight: 32 * scaleF
                    Layout.preferredWidth: 70 * scaleF

                    background: Rectangle {
                        color: applyBtn.pressed ? Qt.darker(colForest, 1.2) : colForest
                        radius: 4
                        border.color: Qt.darker(colForest, 1.5)
                        border.width: 1

                        Rectangle {
                            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                            anchors.margins: 1; height: 2; color: "#40FFFFFF"; radius: 3; visible: !applyBtn.pressed
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                            height: 4; color: Qt.darker(colForest, 1.8); radius: 4; visible: !applyBtn.pressed
                        }
                    }

                    contentItem: Text {
                        text: "✅ APPLY"
                        color: "white"
                        font.pixelSize: 11 * scaleF
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        topPadding: applyBtn.pressed ? 2 : 0
                    }
                    onClicked: handleInput("OK")
                }

                Button {
                    id: closeBtn
                    Layout.preferredHeight: 32 * scaleF
                    Layout.preferredWidth: 70 * scaleF

                    background: Rectangle {
                        color: closeBtn.pressed ? Qt.darker(colSlate, 1.2) : colSlate
                        radius: 4
                        border.color: Qt.darker(colSlate, 1.5)
                        border.width: 1

                        Rectangle {
                            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                            anchors.margins: 1; height: 2; color: "#40FFFFFF"; radius: 3; visible: !closeBtn.pressed
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                            height: 4; color: Qt.darker(colSlate, 1.8); radius: 4; visible: !closeBtn.pressed
                        }
                    }

                    contentItem: Text {
                        text: "✖️ CLOSE"
                        color: "white"
                        font.pixelSize: 11 * scaleF
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        topPadding: closeBtn.pressed ? 2 : 0
                    }
                    onClicked: keypadRoot.close()
                }
            }
        }

        // 2. DISPLAY AREA
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 70 * scaleF
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: colDisplay
                radius: isDarkTheme ? 6 : 8
                border.color: isDarkTheme ? "#303040" : colBorder
                border.width: 1

                TextInput {
                    id: displayInput
                    anchors.fill: parent
                    anchors.margins: 15 * scaleF
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignRight
                    color: colTextMain
                    font.pixelSize: 28 * scaleF

                    font.family: "Roboto, Segoe UI, sans-serif"
                    font.weight: Font.Medium

                    text: ""
                    clip: true
                    readOnly: true // Ensure native keyboard doesn't pop up

                    // --- PROFESSIONAL FIX: Advanced Cursor Handling ---
                    cursorVisible: activeFocus
                    cursorDelegate: Rectangle {
                        id: customCursor
                        width: 3
                        color: colAccent

                        Timer {
                            id: blinkTimer
                            interval: 600
                            running: displayInput.activeFocus && keypadRoot.opened
                            repeat: true
                            onTriggered: customCursor.visible = !customCursor.visible
                        }

                        // Keeps the cursor perfectly solid while typing/moving, just like a real OS
                        Connections {
                            target: displayInput
                            function onCursorPositionChanged() {
                                customCursor.visible = true
                                blinkTimer.restart()
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: mouse => {
                            displayInput.cursorPosition = displayInput.positionAt(mouse.x, mouse.y)
                            displayInput.forceActiveFocus()
                        }
                    }
                }
            }
        }

        // 3. KEYBOARD AREA
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 8 * scaleF

                Repeater {
                    model: getKeyLayout()

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 52 * scaleF
                        spacing: 8 * scaleF

                        property var rowKeys: modelData

                        Repeater {
                            model: rowKeys

                            Button {
                                id: keyBtn

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.preferredWidth: modelData === "SPACE" ? 5 : (modelData === "SHIFT" || modelData === "⌫" || modelData === "ABC" || modelData === "SYM") ? 1.5 : 1

                                property bool isAction: (modelData === "SHIFT" || modelData === "⌫" || modelData === "ABC" || modelData === "SYM")
                                property bool isFunctional: isAction || modelData === "SPACE"

                                property bool isActive: (modelData === "SHIFT" && (keyboardMode === 1 || keyboardMode === 3)) || (modelData === "SYM" && keyboardMode === 2)

                                property color baseKeyColor: isActive ? (isDarkTheme ? colSlate : colAccent) : isAction ? (isDarkTheme ? colSurface : "#CFD8DC") : (isDarkTheme ? Qt.darker(colSurface, 0.5) : colSurface)

                                background: Item {

                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: keyBtn.pressed ? -4 : 0
                                        radius: 8
                                        color: "transparent"
                                        border.color: colAccent
                                        border.width: keyBtn.pressed ? 2 : 0
                                        opacity: keyBtn.pressed ? 0.8 : 0.0

                                        Behavior on anchors.margins { NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
                                        Behavior on opacity { NumberAnimation { duration: 100 } }
                                    }

                                    Rectangle {
                                        id: keyBg
                                        anchors.fill: parent

                                        anchors.bottomMargin: (isFunctional && !keyBtn.pressed) ? 4 : 0
                                        radius: 6

                                        color: keyBtn.pressed ? (isDarkTheme ? colAccent : "#E2E8F0") : baseKeyColor

                                        border.color: keyBtn.isActive ? (isDarkTheme ? "white" : colAccent) : (isDarkTheme ? (keyBtn.pressed ? "white" : "#353545") : colBorder)
                                        border.width: isDarkTheme ? 1 : 0

                                        Rectangle {
                                            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                                            anchors.margins: 1; height: 2; color: "#40FFFFFF"; radius: 3; visible: isFunctional && !keyBtn.pressed
                                        }
                                    }

                                    Rectangle {
                                        anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                                        height: 4; radius: 6; color: Qt.darker(baseKeyColor, 1.8)
                                        visible: isFunctional && !keyBtn.pressed
                                    }

                                    Rectangle {
                                        anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                                        height: 2; radius: 6; color: "#B0BEC5"
                                        visible: !isFunctional && !isDarkTheme && !keyBtn.pressed && !keyBtn.isActive
                                    }
                                }

                                contentItem: Text {
                                    text: modelData === "SPACE" ? "" : modelData === "SHIFT" ? (keyboardMode === 3 ? "⇪" : "⇧") : modelData

                                    color: isDarkTheme ? (keyBtn.isActive ? "white" : keyBtn.isAction ? colAccent : "white") : (keyBtn.isActive ? "#FFFFFF" : colTextMain)

                                    font.pixelSize: {
                                        if (modelData === "SHIFT" || modelData === "⌫") return 26 * scaleF
                                        if (keyBtn.isAction) return 16 * scaleF
                                        return 22 * scaleF
                                    }

                                    font.family: "Roboto, Segoe UI, sans-serif"
                                    font.weight: Font.Medium

                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    anchors.verticalCenterOffset: (modelData === "SHIFT" || modelData === "⌫") ? -2 : 0

                                    topPadding: (isFunctional && keyBtn.pressed) ? 3 : 0
                                }

                                onClicked: handleInput(modelData, false)
                                onDoubleClicked: handleInput(modelData, true)
                            }
                        }
                    }
                }
            }
        }
    }
}