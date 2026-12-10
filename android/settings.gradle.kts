pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

include(":app")

// NEXORA AI: force every Android project (app and plugins) to compileSdk
// 36. file_picker 8.3.7 hardcodes compileSdk 34 in its own build.gradle,
// but flutter_plugin_android_lifecycle 2.0.35 requires consumers to
// compile against API 36+, which fails the release build with
// ':file_picker:checkReleaseAarMetadata' otherwise. Registered here in
// settings (before any project is evaluated) because registering
// afterEvaluate from the root build script is too late — the Flutter
// plugin loader evaluates plugin projects during :app evaluation.
gradle.beforeProject {
    afterEvaluate {
        val androidExt = extensions.findByName("android")
        if (androidExt != null) {
            try {
                val setter =
                    androidExt.javaClass.getMethod(
                        "setCompileSdk",
                        Int::class.javaPrimitiveType,
                    )
                setter.invoke(androidExt, 36)
            } catch (e: Exception) {
                logger.warn(
                    "Could not force compileSdk 36 on ${project.name}: ${e.message}",
                )
            }
        }
    }
}
