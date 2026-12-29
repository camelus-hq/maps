package app.camelus.maps

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.net.URL
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import kotlin.concurrent.thread

/**
 * The `openmaps/speech` surface: the on-device recogniser for the voice
 * assistant (see `docs/speech.md`).
 *
 * `MethodChannel('openmaps/speech')`
 *  - `runtime`              → "available" | "unavailable"
 *  - `microphonePermission` → "granted" | "denied"
 *  - `freeBytes`            → the free space on the model's volume
 *  - `start {modelPath, audioFile?}` → loads the model (once, reused), asks for
 *    the microphone if needed, and begins streaming audio
 *  - `stop`                 → ends the utterance and releases the microphone
 *
 * `EventChannel('openmaps/speech/transcripts')` emits `{text, isFinal}`: partial
 * transcripts as the user speaks, then one final transcript when the utterance
 * ends (a pause, the [MAX_UTTERANCE_MS] cap, or the end of an [audioFile]).
 *
 * Recognition is **buffered**: the growing audio is re-transcribed every
 * [PARTIAL_STEP_SECONDS] of new speech and once more at the end. Fluid Speech
 * Mini is not a streaming model, so this is how partials are produced; the final
 * transcript is the accurate one.
 *
 * Decoding runs on its own thread and the audio loop on another, so neither
 * blocks the UI; the model load (hundreds of megabytes) happens before the first
 * decode. `audioFile` is a debug/testing input source: a 16 kHz mono
 * 16-bit WAV fed at realtime pace through the same pipeline.
 */
class SpeechChannel(private val activity: Activity) :
    MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val main = Handler(Looper.getMainLooper())
    private val lock = Any()

    private var events: EventChannel.EventSink? = null
    private var pendingResult: MethodChannel.Result? = null
    private var pendingModelPath: String? = null
    private var pendingAudioFile: String? = null

    private var recorder: AudioRecord? = null
    private var recordThread: Thread? = null
    private var decodeThread: Thread? = null
    private val running = AtomicBoolean(false)

    /**
     * Bumped whenever an utterance ends. Starting one captures the value after
     * its own cleanup, so a start that was cancelled while the model loaded (the
     * plane closed, the permission was refused) does not then open the
     * microphone and strand it.
     */
    private val session = AtomicInteger(0)

    /** Recorded mono float PCM, grown as audio arrives. */
    private var samples = FloatArray(SAMPLE_RATE * 4)
    private var sampleCount = 0
    private var lastText = ""
    private var lastVoiceAtMs = 0L
    private var useMicrophone = true

    fun register(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, CONTROL_CHANNEL)
            .setMethodCallHandler(this)
        EventChannel(engine.dartExecutor.binaryMessenger, TRANSCRIPT_CHANNEL)
            .setStreamHandler(this)
    }

    /** Stops everything and releases the model (the activity is going away). */
    fun dispose() {
        stopInternal()
        SpeechNative.unloadModel()
    }

    // --- MethodChannel --------------------------------------------------------

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "runtime" -> result.success(
                if (SpeechNative.available) "available" else "unavailable",
            )
            "microphonePermission" -> result.success(
                if (hasMicrophone()) "granted" else "denied",
            )
            "freeBytes" -> result.success(freeBytes())
            "start" -> handleStart(call, result)
            "stop" -> handleStop(result)
            else -> result.notImplemented()
        }
    }

    private fun handleStart(call: MethodCall, result: MethodChannel.Result) {
        val modelPath = call.argument<String>("modelPath")
        if (modelPath.isNullOrBlank()) {
            result.error("unavailable", "No speech model is installed.", null)
            return
        }
        val audioFile = call.argument<String>("audioFile")
        if (hasMicrophone() || !audioFile.isNullOrBlank()) {
            begin(modelPath, audioFile, result)
            return
        }
        // Ask once; the answer arrives in onRequestPermissionsResult.
        pendingResult = result
        pendingModelPath = modelPath
        pendingAudioFile = audioFile
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(Manifest.permission.RECORD_AUDIO),
            REQUEST_MICROPHONE,
        )
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != REQUEST_MICROPHONE) {
            return
        }
        val result = pendingResult
        val modelPath = pendingModelPath
        val audioFile = pendingAudioFile
        pendingResult = null
        pendingModelPath = null
        pendingAudioFile = null
        if (result == null || modelPath == null) {
            return
        }
        if (hasMicrophone()) {
            begin(modelPath, audioFile, result)
        } else {
            result.error(
                "permission",
                "Microphone permission is required for voice input.",
                null,
            )
        }
    }

    private fun handleStop(result: MethodChannel.Result) {
        // Finishing an utterance decodes the tail, which can take a moment, so it
        // never happens on the platform thread.
        thread(name = "openmaps-speech-stop") {
            stopInternal()
            main.post { result.success(null) }
        }
    }

    // --- EventChannel ---------------------------------------------------------

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        this.events = events
    }

    override fun onCancel(arguments: Any?) {
        events = null
        // The Dart side drops the subscription as soon as it has the final
        // transcript; make sure the microphone is not left open either way.
        thread(name = "openmaps-speech-cancel") { stopInternal() }
    }

    // --- One utterance --------------------------------------------------------

    private fun begin(
        modelPath: String,
        audioFile: String?,
        result: MethodChannel.Result,
    ) {
        useMicrophone = audioFile.isNullOrBlank()
        // Everything heavy — finishing a previous utterance, loading the model
        // (hundreds of megabytes), reading the audio file — happens off the
        // platform thread, so the UI is never blocked.
        thread(name = "openmaps-speech-start") {
            try {
                stopInternal()
                val id = session.get()
                if (!SpeechNative.isModelLoaded() &&
                    !SpeechNative.loadModel(modelPath)
                ) {
                    fail(result, "unavailable", SpeechNative.lastError())
                    return@thread
                }
                val fileAudio = if (useMicrophone) {
                    null
                } else {
                    readWav(resolveAudioFile(audioFile!!))
                }
                if (session.get() != id) {
                    // Cancelled while the model loaded: do not open anything.
                    return@thread
                }
                synchronized(lock) {
                    sampleCount = 0
                    lastText = ""
                }
                lastVoiceAtMs = System.currentTimeMillis()
                running.set(true)
                if (fileAudio == null) {
                    startMicrophone()
                } else {
                    startFile(fileAudio)
                }
                decodeThread = thread(name = "openmaps-speech-decode") { decodeLoop() }
                main.post { result.success(null) }
            } catch (t: Throwable) {
                running.set(false)
                fail(result, "unavailable", t.message ?: "Voice input could not start.")
            }
        }
    }

    private fun fail(result: MethodChannel.Result, code: String, message: String) {
        val text = message.ifBlank { "Voice input could not start." }
        Log.w(TAG, "$code: $text")
        main.post { result.error(code, text, null) }
    }

    private fun startMicrophone() {
        val minBuffer = AudioRecord.getMinBufferSize(
            SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        val bufferSize = maxOf(minBuffer, SAMPLE_RATE / 2) // ~0.5 s
        val record = AudioRecord(
            // VOICE_RECOGNITION: no AGC and no noise suppression, which is what
            // an ASR front end wants.
            MediaRecorder.AudioSource.VOICE_RECOGNITION,
            SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            bufferSize * 2,
        )
        if (record.state != AudioRecord.STATE_INITIALIZED) {
            record.release()
            throw IllegalStateException(
                "The microphone is busy or unavailable on this device.",
            )
        }
        recorder = record
        record.startRecording()
        recordThread = thread(name = "openmaps-speech-record") {
            val chunk = ShortArray(bufferSize / 2)
            try {
                while (running.get()) {
                    val read = record.read(chunk, 0, chunk.size)
                    if (read > 0) {
                        append(chunk, read)
                    }
                }
            } catch (t: Throwable) {
                Log.w(TAG, "Recording stopped: $t")
            }
        }
    }

    /** Feeds a WAV file through the same pipeline at realtime pace (debug). */
    private fun startFile(audio: FloatArray) {
        recordThread = thread(name = "openmaps-speech-file") {
            try {
                var offset = 0
                val step = SAMPLE_RATE / 10 // 100 ms
                while (running.get() && offset < audio.size) {
                    val count = minOf(step, audio.size - offset)
                    append(audio, offset, count)
                    offset += count
                    Thread.sleep(100)
                }
                if (running.get()) {
                    finalizeUtterance()
                }
            } catch (t: Throwable) {
                Log.w(TAG, "Audio file playback failed: $t")
                running.set(false)
            }
        }
    }

    private fun decodeLoop() {
        var lastDecoded = 0
        while (running.get()) {
            val total = synchronized(lock) { sampleCount }
            if (total < MIN_AUDIO_SAMPLES) {
                Thread.sleep(120)
                continue
            }
            val silent = System.currentTimeMillis() - lastVoiceAtMs >= SILENCE_MS
            if (silent || total >= MAX_UTTERANCE_SAMPLES) {
                finalizeUtterance()
                return
            }
            if (total - lastDecoded >= PARTIAL_STEP_SAMPLES) {
                lastDecoded = total
                decodePartial()
            } else {
                Thread.sleep(120)
            }
        }
    }

    /** Re-transcribes everything captured so far and reports it as a partial. */
    private fun decodePartial() {
        val snapshot = snapshot()
        if (snapshot.isEmpty()) {
            return
        }
        val text = SpeechNative.transcribe(snapshot, SAMPLE_RATE)
        if (text == null) {
            Log.w(TAG, "Partial decode failed: ${SpeechNative.lastError()}")
            return
        }
        if (text.isNotBlank() && text != lastText) {
            lastText = text
            emit(text, isFinal = false)
        }
    }

    /** Ends the utterance: decode the tail, emit the final, release the mic. */
    private fun finalizeUtterance() {
        if (!running.getAndSet(false)) {
            return
        }
        stopAudio()
        val snapshot = snapshot()
        val text = if (snapshot.isEmpty()) "" else {
            SpeechNative.transcribe(snapshot, SAMPLE_RATE) ?: lastText
        }
        lastText = ""
        synchronized(lock) { sampleCount = 0 }
        emit(text, isFinal = true)
    }

    private fun stopInternal() {
        // Invalidate any start still in flight before touching the hardware.
        session.incrementAndGet()
        if (running.getAndSet(false)) {
            // A stop without a final: the Dart side cancels the subscription
            // first, so there is nothing to report — just release the hardware.
            stopAudio()
        }
        recordThread?.let { runCatching { it.join(1_500) } }
        decodeThread?.let { runCatching { it.join(5_000) } }
        recordThread = null
        decodeThread = null
    }

    private fun stopAudio() {
        val record = recorder ?: return
        recorder = null
        runCatching {
            if (record.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
                record.stop()
            }
        }
        runCatching { record.release() }
    }

    // --- Audio buffer ---------------------------------------------------------

    private fun append(chunk: ShortArray, count: Int) {
        var energy = 0.0
        synchronized(lock) {
            ensureCapacity(count)
            for (i in 0 until count) {
                val value = chunk[i] / 32_768f
                samples[sampleCount + i] = value
                energy += (value * value).toDouble()
            }
            sampleCount += count
        }
        energy /= count
        if (energy > VOICE_RMS || !useMicrophone) {
            lastVoiceAtMs = System.currentTimeMillis()
        }
    }

    private fun append(source: FloatArray, offset: Int, count: Int) {
        synchronized(lock) {
            ensureCapacity(count)
            System.arraycopy(source, offset, samples, sampleCount, count)
            sampleCount += count
        }
        lastVoiceAtMs = System.currentTimeMillis()
    }

    /** Caller must hold [lock]. */
    private fun ensureCapacity(additional: Int) {
        if (sampleCount + additional <= samples.size) {
            return
        }
        var size = samples.size
        while (size < sampleCount + additional) {
            size *= 2
        }
        samples = samples.copyOf(size)
    }

    private fun snapshot(): FloatArray = synchronized(lock) {
        if (sampleCount == 0) FloatArray(0) else samples.copyOf(sampleCount)
    }

    private fun emit(text: String, isFinal: Boolean) {
        val payload = mapOf("text" to text, "isFinal" to isFinal)
        main.post { events?.success(payload) }
    }

    private fun hasMicrophone(): Boolean =
        ContextCompat.checkSelfPermission(activity, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED

    private fun freeBytes(): Long = runCatching {
        StatFs(activity.filesDir.path).availableBytes
    }.getOrDefault(0L)

    /**
     * Resolves the debug audio source: an http(s) URL is fetched, an absolute
     * path is used when it is readable, and otherwise the same file name is
     * looked for in the app's own directory (which the app can always read,
     * unlike an arbitrary `/sdcard` path without a storage grant).
     */
    private fun resolveAudioFile(path: String): File {
        if (path.startsWith("http://") || path.startsWith("https://")) {
            val target = File(activity.cacheDir, "openmaps-speech-audio.wav")
            URL(path).openStream().use { input ->
                target.outputStream().use { output -> input.copyTo(output) }
            }
            return target
        }
        val direct = File(path)
        if (direct.canRead()) {
            return direct
        }
        val fallback = File(activity.filesDir, direct.name)
        if (fallback.canRead()) {
            return fallback
        }
        throw IllegalArgumentException("The audio file cannot be read: $path")
    }

    /**
     * Reads a 16 kHz mono 16-bit PCM WAV. Anything else is refused with a
     * message rather than guessed at.
     */
    private fun readWav(file: File): FloatArray {
        val bytes = file.readBytes()
        require(bytes.size > 44) { "The audio file is empty." }
        require(
            bytes[0] == 'R'.code.toByte() && bytes[1] == 'I'.code.toByte() &&
                bytes[2] == 'F'.code.toByte() && bytes[3] == 'F'.code.toByte(),
        ) { "The audio file is not a WAV." }
        var offset = 12
        var format = 0
        var channels = 0
        var rate = 0
        var bits = 0
        var dataOffset = -1
        var dataLength = 0
        while (offset + 8 <= bytes.size) {
            val id = String(bytes, offset, 4, Charsets.US_ASCII)
            val size = readIntLe(bytes, offset + 4)
            val body = offset + 8
            when (id) {
                "fmt " -> {
                    format = readShortLe(bytes, body)
                    channels = readShortLe(bytes, body + 2)
                    rate = readIntLe(bytes, body + 4)
                    bits = readShortLe(bytes, body + 14)
                }
                "data" -> {
                    dataOffset = body
                    dataLength = minOf(size, bytes.size - body)
                }
            }
            if (size <= 0) {
                break
            }
            offset = body + size + (size and 1)
        }
        require(format == 1 && channels == 1 && bits == 16) {
            "The audio file must be 16-bit mono PCM " +
                "(found format $format, $channels channel(s), $bits-bit)."
        }
        require(dataOffset >= 0 && dataLength > 0) { "The audio file has no samples." }
        val count = dataLength / 2
        val out = FloatArray(count)
        for (i in 0 until count) {
            out[i] = readShortLe(bytes, dataOffset + i * 2) / 32_768f
        }
        if (rate != SAMPLE_RATE) {
            Log.w(TAG, "The audio file is $rate Hz; the engine resamples it.")
        }
        return out
    }

    private fun readIntLe(bytes: ByteArray, at: Int): Int =
        (bytes[at].toInt() and 0xFF) or
            ((bytes[at + 1].toInt() and 0xFF) shl 8) or
            ((bytes[at + 2].toInt() and 0xFF) shl 16) or
            ((bytes[at + 3].toInt() and 0xFF) shl 24)

    private fun readShortLe(bytes: ByteArray, at: Int): Int =
        ((bytes[at].toInt() and 0xFF) or ((bytes[at + 1].toInt() and 0xFF) shl 8))
            .let { if (it > 32_767) it - 65_536 else it }

    private companion object {
        const val TAG = "OpenMapsSpeech"
        const val CONTROL_CHANNEL = "openmaps/speech"
        const val TRANSCRIPT_CHANNEL = "openmaps/speech/transcripts"
        const val REQUEST_MICROPHONE = 7103

        const val SAMPLE_RATE = 16_000

        /** Audio buffered before the first decode. */
        const val MIN_AUDIO_SAMPLES = SAMPLE_RATE * 6 / 5 // 1.2 s

        /** New audio that triggers the next partial decode. */
        const val PARTIAL_STEP_SAMPLES = SAMPLE_RATE * 6 / 5 // 1.2 s

        /** A pause this long ends the utterance. */
        const val SILENCE_MS = 1_100L

        /** Hard cap, so a monologue cannot grow the buffer without bound. */
        const val MAX_UTTERANCE_SAMPLES = SAMPLE_RATE * 30

        /** Mean-square energy above which a block counts as speech. */
        const val VOICE_RMS = 3.0e-4
    }
}
