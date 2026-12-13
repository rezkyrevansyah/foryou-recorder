import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kunci rilis dibaca dari variabel lingkungan (CI) atau dari key.properties di luar repo.
// Tanpa keduanya (misalnya kontributor baru), build rilis memakai kunci debug agar tetap dapat dijalankan.
val kunciRilis = Properties().apply {
    val berkas = File(System.getProperty("user.home"), ".foryou-keystore/key.properties")
    if (berkas.isFile) berkas.inputStream().use { load(it) }
    System.getenv("FORYOU_KEYSTORE_FILE")?.let { setProperty("storeFile", it) }
    System.getenv("FORYOU_KEYSTORE_PASSWORD")?.let { setProperty("storePassword", it) }
    System.getenv("FORYOU_KEY_ALIAS")?.let { setProperty("keyAlias", it) }
    System.getenv("FORYOU_KEY_PASSWORD")?.let { setProperty("keyPassword", it) }
}
val adaKunciRilis = listOf("storeFile", "storePassword", "keyAlias", "keyPassword").all { kunciRilis.getProperty(it) != null }

android {
    namespace = "com.foryou.recorder"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.foryou.recorder"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (adaKunciRilis) {
            create("rilis") {
                storeFile = file(kunciRilis.getProperty("storeFile"))
                storePassword = kunciRilis.getProperty("storePassword")
                keyAlias = kunciRilis.getProperty("keyAlias")
                keyPassword = kunciRilis.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (adaKunciRilis) "rilis" else "debug")
        }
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
