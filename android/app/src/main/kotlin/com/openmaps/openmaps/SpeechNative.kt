package app.camelus.maps

import android.util.Log

/**
 * The JNI binding to the on-device recogniser (parakeet.cpp's flat C API; see
 * `android/app/src/main/jni/speech_jni.cpp`).
 *
 * The library is loaded once and answers [available] only when it also answers
 * the ABI query. Every entry point swallows a failure — a build that fell back to
 * the stub, a missing symbol, a damaged model — and reports it instead of
 * throwing, so callers only ever see "the engine is unavailable" plus a reason.
 *
 * The model lives in a process-global context: it is loaded once and reused
 * across utterances (loading it means reading a few hundred megabytes), and freed
 * with [unloadModel] when the activity goes away.
 */
internal object SpeechNative {
    private const val TAG = "OpenMapsSpeech"
    private const val LIBRARY = "openmaps_speech"

    /** The C-API ABI the loaded library answers, or `0` when it is not there. */
    val abiVersion: Int

    /** Whether the recogniser is present in this build. */
    val available: Boolean

    init {
        var version = 0
        try {
            System.loadLibrary(LIBRARY)
            version = nativeAbiVersion()
        } catch (t: Throwable) {
            Log.w(TAG, "On-device speech engine is not available: $t")
        }
        abiVersion = version
        available = version > 0
    }

    /** Loads the GGUF model at [path] if none is loaded. `false` means [lastError]. */
    fun loadModel(path: String): Boolean = try {
        nativeLoad(path)
    } catch (t: Throwable) {
        Log.w(TAG, "Could not load the speech model", t)
        false
    }

    fun unloadModel() {
        try {
            nativeUnload()
        } catch (_: Throwable) {
            // Nothing to release.
        }
    }

    fun isModelLoaded(): Boolean = try {
        nativeIsLoaded()
    } catch (_: Throwable) {
        false
    }

    /** Transcribes mono float PCM at [sampleRate]; null on failure. */
    fun transcribe(samples: FloatArray, sampleRate: Int): String? = try {
        nativeTranscribe(samples, samples.size, sampleRate)
    } catch (t: Throwable) {
        Log.w(TAG, "Transcription failed", t)
        null
    }

    /** The reason the last failure happened, for the user and the logs. */
    fun lastError(): String = try {
        nativeLastError()
    } catch (_: Throwable) {
        "the on-device speech engine is unavailable in this build"
    }

    private external fun nativeAbiVersion(): Int
    private external fun nativeLoad(path: String): Boolean
    private external fun nativeUnload()
    private external fun nativeIsLoaded(): Boolean
    private external fun nativeTranscribe(
        samples: FloatArray,
        nSamples: Int,
        sampleRate: Int,
    ): String?
    private external fun nativeLastError(): String
}
