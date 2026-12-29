import org.gradle.authentication.http.BasicAuthentication
import java.net.URI
import java.util.Properties
import java.util.zip.ZipInputStream
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase reads android/app/google-services.json. The file is gitignored (the
// repo is public), so apply the plugin only when it is present — a clone without
// keys still builds, it just cannot receive FCM until the file is added.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}


val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// --- On-device speech engine (parakeet.cpp + ggml, both MIT) ----------------
//
// The Fluid Speech Mini runtime (see docs/speech.md) is C++, so it is compiled
// for the target ABIs by `src/main/jni/CMakeLists.txt` — with the JNI bridge
// `speech_jni.cpp` that SpeechNative.kt calls. Its sources are fetched at pinned
// revisions into build/native-deps instead of being vendored, so this repository
// carries no third-party C++ tree.
//
// The fetch degrades gracefully: if it cannot run (no network on a first build),
// the build carries on and the CMake stub keeps the app building, with voice
// input reported as unavailable. Nothing here touches release signing or keys.
val parakeetRevision = "01abde80dd018570f7590bf59fcb46a495e8c0c2"
val ggmlRevision = "e705c5fed490514458bdd2eaddc43bd098fcce9b"
val speechEngineDir = layout.buildDirectory.dir("native-deps")

val fetchSpeechEngine = tasks.register("fetchSpeechEngine") {
    description = "Downloads the pinned parakeet.cpp + ggml sources (speech engine)."
    group = "speech"

    val outputDir = speechEngineDir.get().asFile
    val parakeetDir = File(outputDir, "parakeet.cpp")
    val stampFile = File(outputDir, ".sources")

    outputs.dir(parakeetDir)
    outputs.upToDateWhen {
        stampFile.isFile &&
            stampFile.readText().trim() == "$parakeetRevision $ggmlRevision"
    }

    doLast {
        fun unzip(archive: File, into: File) {
            into.mkdirs()
            ZipInputStream(archive.inputStream().buffered()).use { zip ->
                var entry = zip.nextEntry
                while (entry != null) {
                    // A GitHub zipball wraps everything in "<repo>-<revision>/".
                    val name = entry.name.substringAfter('/', "")
                    if (name.isNotEmpty()) {
                        val target = File(into, name)
                        if (entry.isDirectory) {
                            target.mkdirs()
                        } else {
                            target.parentFile?.mkdirs()
                            target.outputStream().use { zip.copyTo(it) }
                        }
                    }
                    zip.closeEntry()
                    entry = zip.nextEntry
                }
            }
        }

        fun fetchArchive(repo: String, revision: String, intoFile: File) {
            intoFile.parentFile?.mkdirs()
            URI.create("https://codeload.github.com/$repo/zip/$revision")
                .toURL()
                .openStream()
                .use { input -> intoFile.outputStream().use { input.copyTo(it) } }
        }

        try {
            // A clean slate keeps a half-finished fetch from poisoning the build.
            parakeetDir.deleteRecursively()
            val archiveDir = File(outputDir, "archives").apply { mkdirs() }

            val parakeetArchive = File(archiveDir, "parakeet.cpp.zip")
            fetchArchive("mudler/parakeet.cpp", parakeetRevision, parakeetArchive)
            unzip(parakeetArchive, parakeetDir)

            // parakeet.cpp expects ggml as its third_party/ggml submodule.
            val ggmlArchive = File(archiveDir, "ggml.zip")
            fetchArchive("ggml-org/ggml", ggmlRevision, ggmlArchive)
            val ggmlTarget = File(parakeetDir, "third_party/ggml")
            ggmlTarget.deleteRecursively()
            unzip(ggmlArchive, ggmlTarget)

            archiveDir.deleteRecursively()
            stampFile.writeText("$parakeetRevision $ggmlRevision\n")
            logger.lifecycle("Speech-engine sources fetched into $parakeetDir")
        } catch (error: Exception) {
            // Never fail the build over the engine: the CMake stub covers us.
            stampFile.delete()
            parakeetDir.deleteRecursively()
            logger.warn(
                "Could not fetch the speech-engine sources ($error). " +
                    "Building without on-device speech; voice input will report " +
                    "itself unavailable.",
            )
        }
    }
}

// `--split-per-abi` makes AGP own ABI filtering: Flutter enables the ABI splits
// and fills them from the target platforms, and NDK `abiFilters` may not be set
// at the same time ("Conflicting configuration … ndk abiFilters cannot be
// present when splits abi filters are set"). The filters below stand down then,
// and the native build simply follows the splits.
val splitPerAbi: Boolean =
    (project.findProperty("split-per-abi") as String?)?.toBoolean() ?: false

// Flutter scopes a build to the ABIs it packages (`-Ptarget-platform=…`), so the
// engine is only compiled for those.
val flutterAbis: List<String> =
    (project.findProperty("target-platform") as String?)
        ?.split(",")
        ?.mapNotNull {
            when (it.trim()) {
                "android-arm" -> "armeabi-v7a"
                "android-arm64" -> "arm64-v8a"
                "android-x64" -> "x86_64"
                "android-x86" -> "x86"
                else -> null
            }
        }
        ?.distinct()
        ?: emptyList()


// The Mapbox Android SDK is hosted on Mapbox's Maven repository and needs a
// secret downloads token (Mapbox account → tokens → Downloads:Read). Never
// commit the token: set MAPBOX_DOWNLOADS_TOKEN in ~/.gradle/gradle.properties
// or android/gradle.properties (gitignored).
repositories {
    maven {
        url = uri("https://api.mapbox.com/downloads/v2/releases/maven")
        authentication { create<BasicAuthentication>("basic") }
        credentials {
            username = "mapbox"
            password = providers.gradleProperty("MAPBOX_DOWNLOADS_TOKEN").orNull ?: ""
        }
    }
}

android {
    namespace = "app.camelus.maps"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.camelus.maps"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        multiDexEnabled = true
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // The speech engine (and its JNI bridge) for this build's ABIs.
        externalNativeBuild {
            cmake {
                arguments += "-DPARAKEET_ROOT=${File(speechEngineDir.get().asFile, "parakeet.cpp").absolutePath}"
            }
        }
        if (flutterAbis.isNotEmpty() && !splitPerAbi) {
            ndk {
                abiFilters.clear()
                abiFilters.addAll(flutterAbis)
            }
        }
    }

    externalNativeBuild {
        cmake {
            path = file("src/main/jni/CMakeLists.txt")
        }
    }

    // app signing


    flavorDimensions += "distribution"


    signingConfigs {
        create("upload") {
            keyAlias = keystoreProperties["uploadKeyAlias"] as String
            keyPassword = keystoreProperties["uploadKeyPassword"] as String
            storeFile = file(keystoreProperties["uploadStoreFile"] as String)
            storePassword = keystoreProperties["uploadStorePassword"] as String
        }
        create("appKey") {
            keyAlias = keystoreProperties["appKeyAlias"] as String
            keyPassword = keystoreProperties["appKeyPassword"] as String
            storeFile = file(keystoreProperties["appStoreFile"] as String)
            storePassword = keystoreProperties["appStorePassword"] as String
        }
    }


    productFlavors {
        create("play") {
            dimension = "distribution"
            signingConfig = signingConfigs.getByName("upload")
        }
        create("direct") {
            dimension = "distribution"
            signingConfig = signingConfigs.getByName("appKey")
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            //  signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// The CMake configure/build needs the fetched sources on disk first.
tasks.matching { it.name.startsWith("configureCMake") || it.name.startsWith("buildCMake") }
    .configureEach { dependsOn(fetchSpeechEngine) }

flutter {
    source = "../.."
}

dependencies {
    // FileProvider, used to hand the downloaded self-update APK to the system
    // package installer (see MainActivity.installApk).
    // 1.17.0 adds NotificationCompat's Android 16 Live Update APIs
    // (`setRequestPromotedOngoing`, `setShortCriticalText`) used for the
    // status-bar chip (see MainActivity.showNavigationNotification).
    implementation("androidx.core:core-ktx:1.17.0")
}
