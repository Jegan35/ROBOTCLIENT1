import QtQuick
import QtQuick3D

Node {
    id: root
    property var controller
    property real s: 1000.0

    // --- VISIBILITY SETTINGS ---
    // 1. Master Toggle (Hides everything if false)
    property bool showTriads: true

    // 2. Location Toggles
    property bool showBaseTriad: true
    property bool showTipTriad: true

    // 3. Axis Toggles (Hide specific colored arrows)
    property bool showAxisX: true // Red
    property bool showAxisY: true // Green
    property bool showAxisZ: true // Blue

    // Global scale for your arrows. Adjust this decimal to resize all triads at once.
    property real markerScale: s * 0.02

    eulerRotation.x: -90
    eulerRotation.y: -90

    // ==================================================
    // ROBOT MATERIALS
    // ==================================================
    PrincipledMaterial { id: matL0; baseColor: "#b0b0b0"; metalness: 0.7; roughness: 0.35 }
    PrincipledMaterial { id: matL1; baseColor: "#d32f2f"; metalness: 0.55; roughness: 0.32 }
    PrincipledMaterial { id: matL2; baseColor: "#388e3c"; metalness: 0.55; roughness: 0.32 }
    PrincipledMaterial { id: matL3; baseColor: "#1976d2"; metalness: 0.55; roughness: 0.30 }
    PrincipledMaterial { id: matL4; baseColor: "#fbc02d"; metalness: 0.5; roughness: 0.35 }
    PrincipledMaterial { id: matL5; baseColor: "#7b1fa2"; metalness: 0.55; roughness: 0.32 }

    // ==================================================
    // ARROW MATERIALS (Unlit for high visibility)
    // ==================================================
    DefaultMaterial { id: matX; diffuseColor: "#ff0000"; lighting: DefaultMaterial.NoLighting } // Red
    DefaultMaterial { id: matY; diffuseColor: "#00ff00"; lighting: DefaultMaterial.NoLighting } // Green
    DefaultMaterial { id: matZ; diffuseColor: "#0000ff"; lighting: DefaultMaterial.NoLighting } // Blue

    // --------------------------------------------------
    // CUSTOM TRIAD COMPONENT
    // Combines m0, m1, and m2 into a single coordinate frame
    // --------------------------------------------------
    component CustomTriad : Node {
        // X Axis -> Red
        Model {
            source: "qrc:/meshes/m0.mesh"
            scale: Qt.vector3d(markerScale, markerScale, markerScale)
            materials: [matX]
            visible: root.showAxisX
        }
        // Y Axis -> Green
        Model {
            source: "qrc:/meshes/m1.mesh"
            scale: Qt.vector3d(markerScale, markerScale, markerScale)
            materials: [matY]
            visible: root.showAxisY
        }
        // Z Axis -> Blue
        Model {
            source: "qrc:/meshes/m2.mesh"
            scale: Qt.vector3d(markerScale, markerScale, markerScale)
            materials: [matZ]
            visible: root.showAxisZ
        }
    }

    // ==================================================
    // 1. BOTTOM TRIAD (Base)
    // ==================================================
    CustomTriad {
        id: baseTriad
        // Visible only if Master is ON AND Base is ON
        visible: root.showTriads && root.showBaseTriad
    }

    // --------------------------------------------------
    // LINK 0 (BASE)
    // --------------------------------------------------
    Model {
        source: "qrc:/meshes/link0.mesh"
        materials: [matL0]
        scale: Qt.vector3d(s, s, s)
    }

    // --------------------------------------------------
    // JOINT 1
    // --------------------------------------------------
    Node {
        id: j1Node
        eulerRotation.z: controller ? controller.j1 : 0

        Model {
            source: "qrc:/meshes/link1.mesh"
            materials: [matL1]
            scale: Qt.vector3d(s, s, s)
        }

        // --------------------------------------------------
        // JOINT 2
        // --------------------------------------------------
        Node {
            id: j2Node
            position: Qt.vector3d(0.150 * s, 0, 0.462 * s)
            eulerRotation.y: controller ? controller.j2 : 0

            Model {
                source: "qrc:/meshes/link2.mesh"
                materials: [matL2]
                scale: Qt.vector3d(s, s, s)
                position: Qt.vector3d(-0.150 * s, 0, -0.462 * s)
            }

            // --------------------------------------------------
            // JOINT 3 (ELBOW)
            // --------------------------------------------------
            Node {
                id: j3Node
                position: Qt.vector3d(0, 0, 0.600 * s)
                eulerRotation.y: controller ? controller.j3 : 0

                Model {
                    source: "qrc:/meshes/link3.mesh"
                    materials: [matL3]
                    scale: Qt.vector3d(s, s, s)
                    position: Qt.vector3d(-0.150 * s, 0, -1.062 * s)
                }

                // --------------------------------------------------
                // JOINT 4
                // --------------------------------------------------
                Node {
                    id: j4Node
                    position: Qt.vector3d(0, 0, 0.190 * s)
                    eulerRotation.x: controller ? controller.j4 : 0

                    Model {
                        source: "qrc:/meshes/link4.mesh"
                        materials: [matL4]
                        scale: Qt.vector3d(s, s, s)
                        position: Qt.vector3d(-0.150 * s, 0, -1.252 * s)
                    }

                    // --------------------------------------------------
                    // JOINT 5
                    // --------------------------------------------------
                    Node {
                        id: j5Node
                        position: Qt.vector3d(0.687 * s, 0, 0)
                        eulerRotation.y: controller ? controller.j5 : 0

                        Model {
                            source: "qrc:/meshes/link5.mesh"
                            materials: [matL5]
                            scale: Qt.vector3d(s, s, s)
                            position: Qt.vector3d(-0.837 * s, 0, -1.252 * s)
                        }

                        // --------------------------------------------------
                        // JOINT 6 (TIP)
                        // --------------------------------------------------
                        Node {
                            id: j6Node
                            position: Qt.vector3d(0.101 * s, 0, 0)
                            eulerRotation.x: controller ? controller.j6 : 0

                            // ==================================================
                            // 2. TIP TRIAD (Tool Center Point)
                            // ==================================================
                            CustomTriad {
                                id: tipTriad
                                // Visible only if Master is ON AND Tip is ON
                                visible: root.showTriads && root.showTipTriad
                            }

                            // Optional visible flange (commented out per your original code)
                            /*
                            Model {
                                source: "#Cube"
                                scale: Qt.vector3d(0.02, 0.02, 0.02)
                                materials: [
                                    PrincipledMaterial { baseColor: "#c0392b" }
                                ]
                            }
                            */
                        }
                    }
                }
            }
        }
    }
}