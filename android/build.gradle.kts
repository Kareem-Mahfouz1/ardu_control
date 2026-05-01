allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// AGP 8+ requires every Android module to define a namespace.
// Some older Flutter plugins (for example flutter_bluetooth_serial 0.4.0)
// still ship without it, so we provide a safe fallback here.
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.api.dsl.LibraryExtension>("android") {
            if (namespace.isNullOrBlank()) {
                val sanitizedProjectName =
                    project.name
                        .replace("-", "_")
                        .replace(" ", "_")
                        .lowercase()
                namespace = "com.roboarm.plugin.$sanitizedProjectName"
            }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
