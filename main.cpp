#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QString>

// --- 1. ADD YOUR HEADER HERE ---
#include "LineGeometry.h"
#include "ClientBackend.h"
#include "WaypointGeometry.h"

// --- THE FIX IS HERE: Use QCoreApplication instead of QNativeInterface ---
#ifdef Q_OS_ANDROID
#include <QJniObject>
#include <QCoreApplication>
#endif

// Helper function to fetch the permanent Hardware ID (UPDATED for Qt6)
QString getHardwareId() {
#ifdef Q_OS_ANDROID
    // The Safe Qt 6 method for getting the Android Context
    QJniObject context = QNativeInterface::QAndroidApplication::context();
    if (!context.isValid()) return "TX-UNKNOWN-DEVICE";

    // Ask the Android OS for the Secure ANDROID_ID
    QJniObject contentResolver = context.callObjectMethod("getContentResolver", "()Landroid/content/ContentResolver;");

    QJniObject androidIdKey = QJniObject::fromString("android_id");
    QJniObject androidId = QJniObject::callStaticObjectMethod(
        "android/provider/Settings$Secure",
        "getString",
        "(Landroid/content/ContentResolver;Ljava/lang/String;)Ljava/lang/String;",
        contentResolver.object(),
        androidIdKey.object()
        );

    // Format it with your company prefix, e.g., "TX-A1B2C3D4E5F6"
    return "TX-" + androidId.toString().toUpper();
#else
    // Safe fallback when running on your desktop PC for testing
    return "TX-DESKTOP-DEBUG";
#endif
}

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    app.setOrganizationName("Texsonics");
    app.setOrganizationDomain("texsonics.com");
    app.setApplicationName("RobotController");

    QQmlApplicationEngine engine;

    // --- REGISTER C++ CLASSES TO QML ---
    qmlRegisterType<LineGeometry>("sampleUI", 1, 0, "LineGeometry");
    qmlRegisterType<ClientBackend>("sampleUI", 1, 0, "ClientBackend");
    qmlRegisterType<WaypointGeometry>("sampleUI", 1, 0, "WaypointGeometry");

    engine.rootContext()->setContextProperty("HardwareId", getHardwareId());

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); },
                     Qt::QueuedConnection);

    engine.loadFromModule("sampleUI", "Main");

    return app.exec();
}