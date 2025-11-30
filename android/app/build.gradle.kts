plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after Android and Kotlin plugins.
    id("dev.flutter.flutter-gradle-plugin")
}
val flutterConfig = project(":flutter_config")
apply(from = "${flutterConfig.projectDir.path}/dotenv.gradle")
// ------------------------

android {
    namespace = "com.example.tu_app" // (O el namespace que tengas)
    // ... resto de la configuración ...
    
    defaultConfig {
        // ...
        // Asegúrate de que esto coincida con lo que tenías
        manifestPlaceholders["applicationName"] = "android.app.Application"
    }
}
android {
    namespace = "com.example.contratos_mobile_prueba1"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.contratos_mobile_prueba1"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib")


    // necesario para flutter_local_notifications
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
}

flutter {
    source = "../.."
}
