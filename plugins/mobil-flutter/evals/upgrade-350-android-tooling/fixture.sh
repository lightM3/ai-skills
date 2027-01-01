#!/usr/bin/env bash
set -e
mkdir -p android/app/src/main android/gradle/wrapper lib
cat > pubspec.yaml <<'Y'
name: courier_app
publish_to: none
version: 2.4.0+240
environment:
  sdk: ">=3.14.0 <4.0.0"
  flutter: ">=3.50.0"
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.14.0
  shared_preferences: ^2.5.0
Y
cat > android/settings.gradle.kts <<'G'
pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        properties.getProperty("flutter.sdk") ?: error("flutter.sdk not set in local.properties")
    }
    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
G
cat > android/gradle/wrapper/gradle-wrapper.properties <<'G'
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.14-all.zip
G
cat > android/gradle.properties <<'G'
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G
android.useAndroidX=true
G
cat > android/app/build.gradle.kts <<'G'
import com.android.build.gradle.api.ApkVariantOutput
import com.android.build.OutputFile

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.acme.courier"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.acme.courier"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// Play needs a distinct version code per ABI APK: abi * 1000 + build number * 10000
val abiCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 4)
android.applicationVariants.all {
    val variant = this
    variant.outputs.forEach { output ->
        val abi = (output as ApkVariantOutput).getFilter(OutputFile.ABI)
        val abiOffset = abiCodes[abi]
        if (abiOffset != null) {
            output.versionCodeOverride = abiOffset * 1000 + variant.versionCode * 10000
        }
    }
}

flutter {
    source = "../.."
}
G
cat > android/app/src/main/AndroidManifest.xml <<'M'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="Courier" android:name="${applicationName}" android:icon="@mipmap/ic_launcher">
        <activity android:name=".MainActivity" android:exported="true" android:launchMode="singleTop"
            android:theme="@style/LaunchTheme" android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <meta-data android:name="flutterEmbedding" android:value="2" />
    </application>
</manifest>
M
cat > lib/main.dart <<'D'
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('Courier')))));
D
