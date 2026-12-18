plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    sourceSets["main"].java.srcDir("../../app/src/main/java/com/gridline/app/domain")
    sourceSets["test"].java.srcDir("../../app/src/test/java/com/gridline/app/domain")
    namespace = "com.gridline.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.gridline.app"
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

    // Compact sideloads trade a smaller download for native extraction at install.
    // Keep normal APK and Play bundle packaging unchanged.
    if (providers.gradleProperty("compactApk").orNull == "true") {
        packaging.jniLibs.useLegacyPackaging = true
    }

    val uploadStore = System.getenv("GRIDLINE_UPLOAD_STORE")
    if (uploadStore != null) {
        signingConfigs.create("upload") {
            storeFile = file(uploadStore)
            storePassword = System.getenv("GRIDLINE_UPLOAD_PASSWORD")
            keyAlias = "upload"
            keyPassword = storePassword
        }
    }
    buildTypes {
        release {
            signingConfig = when {
                uploadStore != null -> signingConfigs.getByName("upload")
                providers.gradleProperty("compactApk").orNull == "true" -> signingConfigs.getByName("debug")
                else -> null
            }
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
    testImplementation("junit:junit:4.13.2")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5") }
