import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Node {
    id: envRoot

    // --- 1. NEW SPECIFIC VISIBILITY PROPERTIES ---
    property bool showFloor: true
    property bool showBackWall: true
    property bool showLeftWall: true
    property bool showGridLines: true
    property bool showLabels: true

    // --- CONFIGURATION ---
    property int xRange: 4000
    property int yRange: 4000
    property int zRange: 3000

    property int xStep: 100
    property int yStep: 100
    property int zStep: 100

    // Calculated Offsets
    property int minX: -xRange / 2
    property int maxX: xRange / 2
    property int minY: -yRange / 2
    property int maxY: yRange / 2
    property int minZ: 0
    property int maxZ: zRange

    // --- COLORS ---
    property color floorColor: "#f2f8f4"
    property color backColor:  "#eef4fb"
    property color sideColor:  "#fff6e5"

    // --- MATERIALS ---
    DefaultMaterial {
        id: gridMat
        diffuseColor: "#aaaaaa"
        lighting: DefaultMaterial.NoLighting
        lineWidth: 1.0
    }

    DefaultMaterial {
        id: floorFillMat; diffuseColor: floorColor;
        lighting: DefaultMaterial.NoLighting; opacity: 0.8; cullMode: DefaultMaterial.NoCulling
    }
    DefaultMaterial {
        id: backFillMat; diffuseColor: backColor;
        lighting: DefaultMaterial.NoLighting; opacity: 0.8; cullMode: DefaultMaterial.NoCulling
    }
    DefaultMaterial {
        id: sideFillMat; diffuseColor: sideColor;
        lighting: DefaultMaterial.NoLighting; opacity: 0.8; cullMode: DefaultMaterial.NoCulling
    }

    // =========================================================
    // 1. THE THREE PLANES
    // =========================================================

    // FLOOR PLANE
    Model {
        visible: envRoot.showFloor // <--- Control Floor Visibility
        geometry: PlaneGeometry {
            width: envRoot.yRange
            height: envRoot.xRange
        }
        materials: [floorFillMat]
        eulerRotation.x: -90
        position: Qt.vector3d(0, 0, 0)

        // Grid Lines on Floor
        Model {
            visible: envRoot.showGridLines // <--- Control Grid Lines
            geometry: GridGeometry {
                horizontalLines: (envRoot.xRange / envRoot.xStep) + 1
                verticalLines: (envRoot.yRange / envRoot.yStep) + 1
                horizontalStep: envRoot.xStep
                verticalStep: envRoot.yStep
            }
            materials: [gridMat]
            position: Qt.vector3d(0, 0, 0.5)
        }
    }

    // BACK PLANE
    Model {
        visible: envRoot.showBackWall // <--- Control Back Wall Visibility
        geometry: PlaneGeometry {
            width: envRoot.yRange
            height: envRoot.zRange
        }
        materials: [backFillMat]
        position: Qt.vector3d(0, envRoot.zRange / 2, envRoot.minX)

        // Grid Lines on Back Wall
        Model {
            visible: envRoot.showGridLines // <--- Control Grid Lines
            geometry: GridGeometry {
                horizontalLines: (envRoot.zRange / envRoot.zStep) + 1
                verticalLines: (envRoot.yRange / envRoot.yStep) + 1
                horizontalStep: envRoot.zStep
                verticalStep: envRoot.yStep
            }
            materials: [gridMat]
            position: Qt.vector3d(0, 0, 0.5)
        }
    }

    // SIDE (LEFT) PLANE
    Model {
        visible: envRoot.showLeftWall // <--- Control Left Wall Visibility
        geometry: PlaneGeometry {
            width: envRoot.xRange
            height: envRoot.zRange
        }
        materials: [sideFillMat]
        eulerRotation.y: 90
        position: Qt.vector3d(envRoot.minY, envRoot.zRange / 2, 0)

        // Grid Lines on Side Wall
        Model {
            visible: envRoot.showGridLines // <--- Control Grid Lines
            geometry: GridGeometry {
                horizontalLines: (envRoot.zRange / envRoot.zStep) + 1
                verticalLines: (envRoot.xRange / envRoot.xStep) + 1
                horizontalStep: envRoot.zStep
                verticalStep: envRoot.xStep
            }
            materials: [gridMat]
            position: Qt.vector3d(0, 0, 0.5)
        }
    }

    // =========================================================
    // 2. TEXT LABEL DELEGATE
    // =========================================================

    Component {
        id: labelDelegate
        Node {
            property alias text: txt.text
            property alias textColor: txt.color
            property alias fontSize: txt.font.pixelSize

            Model {
                source: "#Rectangle"
                scale: Qt.vector3d(0.8, 0.4, 1)
                materials: [
                    DefaultMaterial {
                        diffuseMap: Texture {
                            sourceItem: Item {
                                width: 256; height: 128
                                Text {
                                    id: txt
                                    anchors.centerIn: parent
                                    font.pixelSize: 80
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                ]
            }
        }
    }

    // =========================================================
    // 3. AXIS LABELS (Bound to showLabels)
    // =========================================================

    Node {
        visible: envRoot.showLabels // <--- Control All Labels

        // --- LOGICAL Y AXIS LABELS ---
        Repeater3D {
            model: (envRoot.yRange / envRoot.yStep) + 1
            delegate: Loader3D {
                readonly property int val: envRoot.minY + (index * envRoot.yStep)
                position: Qt.vector3d(val, 50, envRoot.maxX + 50)
                eulerRotation: Qt.vector3d(0, 0, 0)
                sourceComponent: labelDelegate
                onLoaded: {
                    item.text = val;
                    item.textColor = "#008800"
                }
            }
        }

        // --- LOGICAL X AXIS LABELS ---
        Repeater3D {
            model: (envRoot.xRange / envRoot.xStep) + 1
            delegate: Loader3D {
                readonly property int val: envRoot.minX + (index * envRoot.xStep)
                position: Qt.vector3d(envRoot.maxY + 80, 50, val)
                eulerRotation: Qt.vector3d(0, 0, 0)
                sourceComponent: labelDelegate
                onLoaded: {
                    item.text = val;
                    item.textColor = "#cc0000"
                }
            }
        }

        // --- Z AXIS LABELS ---
        Repeater3D {
            model: (envRoot.zRange / envRoot.zStep) + 1
            delegate: Loader3D {
                readonly property int val: index * envRoot.zStep
                position: Qt.vector3d(envRoot.maxY + 80, val, envRoot.minX)
                eulerRotation: Qt.vector3d(0, 0, 0)
                sourceComponent: labelDelegate
                visible: val >= 0
                onLoaded: {
                    item.text = val;
                    item.textColor = "#0000cc"
                }
            }
        }

        // =========================================================
        // 4. AXIS MARKERS
        // =========================================================

        Loader3D {
            position: Qt.vector3d(envRoot.maxY + 200, envRoot.zRange / 2, envRoot.minX)
            eulerRotation: Qt.vector3d(0, 0, 0)
            sourceComponent: labelDelegate
            onLoaded: { item.text = "Z"; item.textColor = "#0000cc"; item.fontSize = 200 }
        }

        Loader3D {
            position: Qt.vector3d(0, 150, envRoot.maxX + 200)
            eulerRotation: Qt.vector3d(0, 0, 0)
            sourceComponent: labelDelegate
            onLoaded: { item.text = "Y"; item.textColor = "#008800"; item.fontSize = 200 }
        }

        Loader3D {
            position: Qt.vector3d(envRoot.maxY + 200, 150, 0)
            eulerRotation: Qt.vector3d(0, 0, 0)
            sourceComponent: labelDelegate
            onLoaded: { item.text = "X"; item.textColor = "#cc0000"; item.fontSize = 200 }
        }
    }

    // =========================================================
        // 5. PROFESSIONAL TEXSONICS BRANDING (BACK WALL WATERMARK)
        // =========================================================
        Model {
            visible: envRoot.showBackWall // <--- Now bound to the back wall
            source: "#Rectangle"

            // X = 0 (Centered horizontally)
            // Y = envRoot.zRange * 0.6 (Placed slightly above the vertical center so the robot doesn't block it)
            // Z = envRoot.minX + 2 (Pushed all the way to the back wall, +2mm forward to prevent grid overlap)
            position: Qt.vector3d(0, envRoot.zRange * 0.6, envRoot.minX + 2)

            // No rotation needed! Defaults to facing forward perfectly parallel to the back wall.
            eulerRotation: Qt.vector3d(0, 0, 0)

            // Scales the 100x100 #Rectangle to 2500x700 in the 3D world
            scale: Qt.vector3d(25, 7, 1)

            materials: [
                DefaultMaterial {
                    lighting: DefaultMaterial.NoLighting
                    cullMode: DefaultMaterial.NoCulling
                    diffuseMap: Texture {
                        sourceItem: Rectangle {
                            width: 1500
                            height: 400
                            color: "transparent"

                            Column {
                                anchors.centerIn: parent
                                spacing: -10

                                Text {
                                    text: "TEXSONICS"
                                    font.pixelSize: 180
                                    font.bold: true
                                    font.family: "Arial"
                                    font.letterSpacing: 45 // Wide tracking for a cinematic/industrial feel
                                    color: "#455A64"       // Strong, professional dark slate gray
                                    opacity: 0.85          // High visibility
                                    horizontalAlignment: Text.AlignHCenter
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                                Text {
                                    text: "R O B O T I C S"
                                    font.pixelSize: 45
                                    font.bold: true
                                    font.family: "Arial"
                                    font.letterSpacing: 60
                                    color: "#607D8B"
                                    opacity: 0.85
                                    horizontalAlignment: Text.AlignHCenter
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }
                        }
                    }
                }
            ]
        }

}
