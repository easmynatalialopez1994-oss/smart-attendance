plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.smart_attendance"
    compileSdk = 36

    // 🔥 FIX FOR NDK ERROR
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.smart_attendance"

        // ✅ FIXED: mobile_scanner needs minSdk 23
        minSdk = 23

        // ✅ Updated
        targetSdk = 36

        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // 🔥 REQUIRED FOR FIREBASE (MULTIDEX)
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // 🔥 MULTIDEX SUPPORT
    implementation("androidx.multidex:multidex:2.0.1")
}

flutter {
    source = "../.."
}
