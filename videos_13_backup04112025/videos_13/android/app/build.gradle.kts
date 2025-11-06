plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// این خط را اضافه کنید — مهم!
configurations.all {
    resolutionStrategy.dependencySubstitution {
        // جلوگیری از تداخل پلاگین
        all { dependency ->
            if (dependency.requested.group == "dev.flutter" && dependency.requested.name == "flutter-gradle-plugin") {
                useTarget("dev.flutter:flutter-gradle-plugin:1.0.0+") // یا نسخه مناسب
            }
        }
    }
}

android {
    namespace = "com.example.videos_13"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.example.videos_13"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}