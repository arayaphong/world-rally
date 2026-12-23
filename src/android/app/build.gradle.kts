// Built by scripts/build_android.sh, which supplies the version and signing key.
plugins {
    id("com.android.application") version "9.5.3"
}

val repository = rootDir.resolve("../../..").canonicalFile
val output = repository.resolve("build/android-gradle")
layout.buildDirectory = output.resolve("app")

android {
    namespace = "io.github.arayaphong.worldrally"
    // Keep these versions in step with scripts/setup_android_sdk.sh.
    compileSdk {
        version = release(37) { minorApiLevel = 2 }
    }
    buildToolsVersion = "37.0.0"
    ndkVersion = "30.0.16248370"

    defaultConfig {
        applicationId = "io.github.arayaphong.worldrally"
        minSdk = 29
        targetSdk = 37
        versionCode = providers.gradleProperty("rally.versionCode").get().toInt()
        versionName = providers.gradleProperty("rally.versionName").get()
        ndk { abiFilters += providers.gradleProperty("rally.abi").getOrElse("arm64-v8a") }
        externalNativeBuild {
            cmake { arguments += listOf("-DANDROID_STL=c++_static", "-DANDROID_WEAK_API_DEFS=ON") }
        }
    }
    sourceSets.getByName("main") {
        manifest.srcFile("AndroidManifest.xml")
        java.directories.add("java")
        res.directories.add("res")
        // assets/ and data/ of the prepared game, copied there by scripts/build_android.sh.
        assets.directories.add(output.resolve("game").path)
    }
    externalNativeBuild {
        cmake {
            path = file("CMakeLists.txt")
            version = "3.31.6"
            buildStagingDirectory = output.resolve("native")
        }
    }
    buildFeatures { prefab = true }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    signingConfigs {
        create("rally") {
            storeFile = file(providers.environmentVariable("WRF_KEYSTORE").get())
            storePassword = providers.environmentVariable("WRF_KEYSTORE_PASSWORD").get()
            keyAlias = "rally"
            keyPassword = storePassword
        }
    }
    buildTypes {
        release { signingConfig = signingConfigs.getByName("rally") }
    }
}

dependencies {
    implementation("androidx.games:games-activity:4.4.2")
    implementation("androidx.appcompat:appcompat:1.8.0")
}
