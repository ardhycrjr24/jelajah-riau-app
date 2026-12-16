import java.io.File
import java.io.FileInputStream
import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeystoreProperties = keystorePropertiesFile.isFile
if (hasKeystoreProperties) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

fun resolveKeystoreFile(rawPath: String): File? {
    if (rawPath.isBlank()) return null
    val appRelative = file(rawPath)
    if (appRelative.isFile) return appRelative
    val rootRelative = rootProject.file(rawPath)
    if (rootRelative.isFile) return rootRelative
    return appRelative
}

val releaseStoreFilePath = keystoreProperties.getProperty("storeFile")?.trim().orEmpty()
val releaseStoreFile = resolveKeystoreFile(releaseStoreFilePath)
val releaseKeyAlias = keystoreProperties.getProperty("keyAlias")?.trim().orEmpty()
val releaseStorePassword = keystoreProperties.getProperty("storePassword")?.trim().orEmpty()
val releaseKeyPassword = keystoreProperties.getProperty("keyPassword")?.trim().orEmpty()

val isReleaseSigningConfigured =
    hasKeystoreProperties &&
        releaseStoreFile != null &&
        releaseStoreFile.isFile &&
        releaseKeyAlias.isNotEmpty() &&
        releaseStorePassword.isNotEmpty() &&
        releaseKeyPassword.isNotEmpty()

android {
    namespace = "id.ac.jelajahriau.jelajah_riau"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "id.ac.jelajahriau.jelajah_riau"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (isReleaseSigningConfigured) {
                storeFile = releaseStoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Release build wajib menggunakan keystore produksi dari android/key.properties
            // dan tidak pernah fallback ke Android Debug keystore.
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

gradle.taskGraph.whenReady {
    val isReleaseTaskRequested = allTasks.any { task ->
        task.name.contains("Release", ignoreCase = true)
    }
    if (isReleaseTaskRequested && !isReleaseSigningConfigured) {
        val reason = when {
            !hasKeystoreProperties ->
                "Berkas android/key.properties tidak ditemukan."
            releaseStoreFilePath.isEmpty() || releaseStoreFile == null || !releaseStoreFile.isFile ->
                "Berkas keystore release tidak ditemukan (periksa properti storeFile pada android/key.properties; lokasi standar: android/app/upload-keystore.jks)."
            releaseKeyAlias.isEmpty() || releaseStorePassword.isEmpty() || releaseKeyPassword.isEmpty() ->
                "Properti wajib (storePassword, keyPassword, keyAlias, storeFile) pada android/key.properties belum lengkap."
            else ->
                "Konfigurasi release signing tidak valid."
        }
        throw GradleException(
            "Build release Android dibatalkan: $reason " +
                "Release build Jelajah Riau melarang fallback ke debug signing key. " +
                "Buat keystore dan android/key.properties secara lokal sesuai panduan di docs/ANDROID_RELEASE_SIGNING.md."
        )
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
