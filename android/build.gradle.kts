allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory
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

plugins {
    id("com.google.gms.google-services") version "4.4.2" apply false
}

// ✅ यह कोड पहले से लोड हो चुके और बाकी बचे सभी प्लगइन्स को सुरक्षित रूप से SDK 36 पर सेट कर देगा
fun applyAndroidSdkOverride(project: Project) {
    project.extensions
        .findByType(com.android.build.gradle.BaseExtension::class.java)
        ?.apply {
            compileSdkVersion(36)
            defaultConfig {
                targetSdkVersion(36)
            }
        }
}

subprojects {
    if (state.executed) {
        applyAndroidSdkOverride(this)
    } else {
        afterEvaluate { 
            applyAndroidSdkOverride(this) 
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
