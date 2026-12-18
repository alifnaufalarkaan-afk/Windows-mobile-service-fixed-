pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "WindowsMobileServices"
include(":android:wms-core", ":android:wms-services")
project(":android:wms-core").projectDir = file("android/wms-core")
project(":android:wms-services").projectDir = file("android/wms-services")
