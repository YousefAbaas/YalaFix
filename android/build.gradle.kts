allprojects {
    repositories {
        google()
        maven("https://maven-central.storage-download.googleapis.com/maven2/")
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// force-cached-versions: use exact versions present in D:\gradle cache
subprojects {
    buildscript {
        repositories {
            google()
            maven("https://maven-central.storage-download.googleapis.com/maven2/")
            mavenCentral()
            gradlePluginPortal()
        }
        configurations.all {
            resolutionStrategy.eachDependency {
                if (requested.group == "com.android.tools.build" && requested.name == "gradle") {
                    useVersion("9.1.1")
                }
                if (requested.group == "org.jetbrains.kotlin") {
                    if (requested.name == "kotlin-stdlib-jdk8" || requested.name == "kotlin-stdlib-jdk7") {
                        useTarget("org.jetbrains.kotlin:kotlin-stdlib:2.2.21")
                    } else {
                        useVersion("2.2.21")
                    }
                }
            }
        }
    }
}
