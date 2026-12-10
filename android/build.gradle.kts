allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// NEXORA AI: force every Android subproject (plugins included) to
// compileSdk 36. file_picker 8.3.7 hardcodes compileSdk 34 in its own
// build.gradle, but flutter_plugin_android_lifecycle 2.0.35 requires
// consumers to compile against API 36+, which fails the release build
// with ':file_picker:checkReleaseAarMetadata' otherwise.
subprojects {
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
