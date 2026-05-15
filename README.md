# Texsonics Robot Studio (HMI / Teach Pendants)

![C++17](https://img.shields.io/badge/Standard-C%2B%2B17-blue.svg)
![QML](https://img.shields.io/badge/UI-QML%20%2F%20QtQuick-41CD52.svg)
![Platform](https://img.shields.io/badge/Target-Android%20%7C%20Windows-green.svg)
![License](https://img.shields.io/badge/License-Proprietary-red.svg)

---

## Overview

**Texsonics Robot Studio** is the official Human-Machine Interface (HMI) and Teach Pendant application for Texsonics 6-axis industrial robots. Designed primarily for Android tablets, it delivers a highly responsive, touch-optimized interface for controlling, programming, and monitoring robotic systems.

A key feature of the application is its real-time **3D Digital Twin**, enabling operators to visualize robot kinematics, trajectory execution, and safety boundaries before issuing commands to physical hardware.

---

## System Architecture

* **Frontend Layer:**
  Built using Qt Quick (QML) and JavaScript, following a custom industrial-grade dark UI design system optimized for touch interaction.

* **3D Rendering Engine:**
  Powered by Qt Quick 3D with GPU-accelerated rendering. Implements efficient batch processing of coordinate geometry (e.g., `LineGeometry`) streamed from the C++ backend directly to the GPU.

* **Backend Layer:**
  C++17-based processing layer responsible for:

  * WebSocket communication
  * High-frequency telemetry handling
  * Memory and resource management

  This separation ensures that the QML UI thread remains non-blocking under real-time data loads.

---

## Technology Stack

* **Languages:** C++17, QML, JavaScript
* **Framework:** Qt 6.8
  *(Modules: Quick, Quick3D, QuickEffects, Network, WebSockets, Charts)*
* **Target Platforms:**

  * Android (Primary Teach Pendant)
  * Windows/Linux (Simulation and debugging)
* **Build System:** CMake (≥ 3.16)
* **Communication Protocol:** WebSocket (`ws://`) over local WLAN

---

## Core Capabilities

### 1. Interactive 3D Digital Twin

* Real-time visualization of 6-axis robot kinematics (`link0.mesh` to `link5.mesh`)
* Precise synchronization with live hardware telemetry
* Dual trajectory rendering:

  * Planned path (input trajectory)
  * Executed path (output trajectory)

---

### 2. Industrial Program Editor

* Graphical logic builder for robot programming
* Supports:

  * Flow control (loops, wait conditions, if/else)
  * I/O operations
  * Cartesian and joint motion commands

---

### 3. Jogging & Motion Control

* Virtual D-Pad and axis-level control interface
* Supports:

  * Cartesian and joint jogging
  * Variable speed scaling
  * Incremental motion constraints for precision control

---

### 4. Persistent Configuration

* Uses `QtCore.Settings` for:

  * Network configuration (IP address)
  * User preferences
  * Calibration parameters
* Ensures state persistence across application restarts and power cycles

---

## Security & Authentication (Client-Side)

The application enforces **device-bound authentication** to ensure secure access:

* **Android Device Identification:**
  The C++ backend retrieves the device’s immutable `ANDROID_ID` via JNI (Java Native Interface)

* **Authentication Workflow:**

  * The ID is transformed using a corporate prefix (`TX-XXXXXXXX`)
  * The identifier is transmitted to the robot server during connection
  * Access is granted only if the device is pre-authorized

* Unauthorized devices are denied access at the connection level

---

## Build & Deployment

### Prerequisites

* Qt Creator with Qt 6.8 installed
* Android SDK, NDK, and Java JDK configured in Qt Creator
* Proper Android manifest configuration (`AndroidManifest.xml`):

  * Network permissions
  * Screen orientation constraints

---

### Build Instructions (Android)

1. Open the `CMakeLists.txt` project in Qt Creator
2. Select the appropriate Android kit
   *(e.g., `Android Qt 6.8.0 Clang arm64-v8a`)*
3. Set the build configuration to **Release**
4. Build the project to generate `.apk` or `.aab`
5. Deploy to the target device via ADB

---

## Networking Considerations

* Ensure the client device is connected to the same isolated subnet as the Robot Control Server

* The server IP address is:

  * Retrieved from persistent storage, or
  * Manually configured via the login interface

* For optimal performance:

  * Use a dedicated WLAN network
  * Minimize interference and packet loss

---
