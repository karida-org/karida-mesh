import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The upload key for Google Play is optional. android/key.properties (never committed) says where
// it is, and tool/build_android_release.sh passes the password. Without them a release build is
// signed with the debug key: it can be installed, but Google Play does not accept it.
val keyFile = rootProject.file("key.properties")
val keyProperties = Properties().apply { if (keyFile.exists()) keyFile.inputStream().use { load(it) } }
val uploadPassword: String? = System.getenv("KARIDA_MESH_UPLOAD_PASSWORD")?.ifEmpty { null }

fun keyProperty(name: String): String =
    keyProperties.getProperty(name) ?: error("android/key.properties has no '$name'")

android {
    namespace = "jp.karida.mesh"
    // The notification package needs 37. This does not change targetSdk.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Google Play never lets an app change it.
        applicationId = "jp.karida.mesh"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyFile.exists() && uploadPassword != null) {
            create("upload") {
                storeFile = file(keyProperty("storeFile"))
                storePassword = uploadPassword
                keyAlias = keyProperty("keyAlias")
                keyPassword = uploadPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
