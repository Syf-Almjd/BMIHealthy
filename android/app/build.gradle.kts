import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: reads android/key.properties (never committed). If the file is
// missing, release builds stay unsigned on purpose, so a debug-signed bundle can
// never be uploaded by mistake.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.mjd.bmihealthy.bmihealthy"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        multiDexEnabled = true
        applicationId = "com.mjd.bmihealthy.bmihealthy"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Version code and name come from pubspec.yaml (version: name+code).
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "BMI Calculator"
    }

    // The release lint "vital" check crashes inside the lint tool itself on a plugin file
    // (NoSuchMethodError in lint), which broke the release build once the runtime packages
    // became real dependencies. It checks nothing about our code, so it is switched off.
    lint {
        checkReleaseBuilds = false
    }

    buildTypes {
        // Debug builds install next to the Play app (own package, own data) and are labelled.
        debug {
            applicationIdSuffix = ".test"
            versionNameSuffix = "-test"
            manifestPlaceholders["appLabel"] = "BMI v2 TEST"
        }
        // Profile builds are optimised like release but signed with the debug key and
        // installed next to the Play app. Used for private testing only, never uploaded.
        maybeCreate("profile").apply {
            applicationIdSuffix = ".test"
            versionNameSuffix = "-test"
            manifestPlaceholders["appLabel"] = "BMI v2 TEST"
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    if (hasReleaseKey) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
        buildTypes {
            release {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

// R8 minification renamed Room's generated WorkDatabase_Impl in the release build, so the app
// crashed at launch (WorkManager init). Force it off after the Flutter plugin has configured
// the release type, so neither the flag nor the plugin default can turn it back on.
afterEvaluate {
    android.buildTypes.getByName("release").apply {
        isMinifyEnabled = false
        isShrinkResources = false
        proguardFiles("proguard-rules.pro")
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
    implementation("com.google.android.material:material:1.11.0-beta01")
}

