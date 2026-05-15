import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Shapes 1.15

Button {
    id: control

    // --- PUBLIC PROPERTIES (UNCHANGED) ---
    property string pathData: ""
    property color baseColor: "#555"
    property string label: ""
    property real iconSize: 0
    property real fontSize: 0
    property real iconVerticalOffset: -2

    // Tactile Property: Height of the 3D shadow lip
    property int lipHeight: 4

    Layout.fillWidth: true
    Layout.fillHeight: true

    // ADD THIS: Allows the grid to safely squish the button on 9-inch screens
    Layout.minimumHeight: 35

    // KEEP THIS: Acts as a maximum/ideal target
    Layout.preferredHeight: 50

    // Simulate physical click by pushing content down
    topPadding: control.pressed ? lipHeight : 0

    // ==========================================
    // BACKGROUND: STABLE 3D INDUSTRIAL STYLE
    // ==========================================
    background: Item {
        id: bgContainer

        // 1. THE BOTTOM SHADOW (The "Lip")
        Rectangle {
            anchors.fill: parent
            radius: 2
            color: Qt.darker(control.baseColor, 1.8)
            visible: !control.pressed
        }

        // 2. THE TOP SURFACE (The moving part)
        Rectangle {
            id: bgRect
            anchors.fill: parent

            // Moves the surface down to cover the lip when pressed
            anchors.bottomMargin: control.pressed ? 0 : control.lipHeight

            radius: 2

            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: control.pressed ? Qt.darker(control.baseColor, 1.2) : Qt.lighter(control.baseColor, 1.2)
                }
                GradientStop {
                    position: 1.0
                    color: control.pressed ? Qt.darker(control.baseColor, 1.4) : control.baseColor
                }
            }

            // --- HOVER REMOVED: Border remains constant and professional ---
            border.color: Qt.lighter(control.baseColor, 1.4)
            border.width: 1

            // 3. TOP REFLECTION GLARE
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 2
                radius: 2
                color: "#FFFFFF"
                opacity: control.pressed ? 0.0 : 0.2
            }
        }
    }

    // ==========================================
    // CONTENT: ICON + BOLD TEXT (STABLE POSITIONING)
    // ==========================================
    contentItem: Item {
        id: contentContainer

        readonly property bool hasLabel: control.label !== ""
        readonly property bool hasIcon: control.pathData !== ""

        property real autoIconHeight: parent.height * 0.40 // <-- REDUCED from 0.48
        property real calcIconSize: Math.min(autoIconHeight, 24) // <-- REDUCED max from 28
        property real finalIconSize: control.iconSize > 0 ? control.iconSize : calcIconSize

        property real autoFontSize: parent.height * 0.30 // <-- REDUCED from 0.35
        property real calcFontSize: Math.min(autoFontSize, 14) // <-- REDUCED max from 16
        property real finalFontSize: control.fontSize > 0 ? control.fontSize : calcFontSize

        Row {
            anchors.centerIn: parent
            spacing: control.hasLabel && control.hasIcon ? 10 : 0

            // --- THE ICON ---
            Shape {
                id: iconShape
                visible: contentContainer.hasIcon
                width: contentContainer.finalIconSize
                height: contentContainer.finalIconSize
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: control.iconVerticalOffset
                scale: width / 24
                transformOrigin: Item.Center
                vendorExtensionsEnabled: true
                asynchronous: true

                ShapePath {
                    strokeWidth: 0
                    fillColor: "#FFFFFF"
                    PathSvg {
                        path: control.pathData
                    }
                }
            }

            // --- THE LABEL ---
            Text {
                visible: contentContainer.hasLabel
                text: control.label
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: contentContainer.finalFontSize
                font.bold: true
                font.capitalization: Font.AllUppercase
                font.family: "Segoe UI"
                font.letterSpacing: 1.0
                color: "#FFFFFF"
                style: Text.Outline
                styleColor: "#40000000"
                renderType: Text.NativeRendering
            }
        }
    }
}
