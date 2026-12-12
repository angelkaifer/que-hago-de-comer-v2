import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clave de firma de release: en local, android/key.properties (fuera de Git);
// en la CI, variables de entorno alimentadas por los secretos del repositorio.
// Sin ninguna de las dos, la release se firma con la clave de depuración.
val propiedadesFirma = Properties().apply {
    val fichero = rootProject.file("key.properties")
    if (fichero.exists()) fichero.inputStream().use { load(it) }
}

fun datoFirma(propiedad: String, variable: String): String? =
    propiedadesFirma.getProperty(propiedad) ?: System.getenv(variable)?.takeIf { it.isNotBlank() }

val almacenFirma = datoFirma("storeFile", "ANDROID_KEYSTORE_PATH")

android {
    namespace = "io.github.angelkaifer.que_hago_de_comer"
    // flutter_local_notifications y androidx.core 1.19 exigen compilar contra la API 37.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Necesario para flutter_local_notifications (java.time en Android antiguo).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "io.github.angelkaifer.que_hago_de_comer"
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

    lint {
        // El lint de la compilación release analiza también los plugins y
        // falla en image_picker_android con el JDK 17 de la CI (usa
        // List.removeLast de Java 21). El lint completo sigue disponible con
        // `./gradlew lint`.
        checkReleaseBuilds = false
    }

    signingConfigs {
        if (almacenFirma != null) {
            create("release") {
                storeFile = file(almacenFirma)
                storePassword = datoFirma("storePassword", "ANDROID_KEYSTORE_PASSWORD")
                keyAlias = datoFirma("keyAlias", "ANDROID_KEY_ALIAS")
                keyPassword = datoFirma("keyPassword", "ANDROID_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Clave fija si está configurada: cada versión se instala encima de
            // la anterior. Si no, clave de depuración (solo pruebas locales).
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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
