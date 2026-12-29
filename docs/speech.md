# Speech-to-text (voice assistant)

The voice assistant transcribes what you say **on device** and sends only the
text to the inference provider you configured. This document records the
architecture, the setup flow, and the one piece that is not in the Dart code.

## What runs today

- **The port.** `SpeechToTextService` (`lib/domain/ports/speech_to_text.dart`)
  streams `SpeechTranscript` updates (`text`, `isFinal`) for one utterance.
- **The wiring.** `AssistantController` starts the recogniser when a session
  opens or the microphone is tapped, paints partial transcripts into the plane as
  they arrive, and sends the turn on a final transcript (or when stopped). A
  recogniser failure (a refused microphone permission, say) becomes an explicit
  error state; it never crashes the session.
- **The graceful default.** Where a recogniser is not available, the round plane
  says so and offers **Set up voice** (or you type instead). Keyless/test runs use
  `FakeSpeechToTextService`, which reports unavailable unless a test opts in.

## Setup: preflight + download

The model is 347 MB, so it is downloaded rather than bundled — and the app checks
the ground first. Both live behind ports, so the whole flow is testable and
runnable without a device binding.

| Piece | Port | Real adapter |
|---|---|---|
| Device preconditions (runtime, microphone, free space) | `SpeechEngine` | `PlatformSpeechEngine` (channel) |
| The model file (probe, resumable download, remove) | `SpeechModelStore` | `HttpSpeechModelStore` (HTTP + app support dir) |
| The recogniser | `SpeechToTextService` | `PlatformSpeechToTextService` |

`SpeechSetupController` (`lib/state/speech_model.dart`) runs the **preflight** and
reports five checks — each independently, so the UI can say exactly what is
missing:

| Check | Pass | Otherwise |
|---|---|---|
| `runtime` — the recogniser is in this build | available | `warn` (unavailable) — still allows a pre-download |
| `microphone` — permission granted | granted | `warn` (denied) / `unknown` |
| `storage` — free space ≥ model + 20 % | enough | `fail` (too little) / `unknown` (not reported) |
| `network` — the source answers | reachable | `fail` |
| `model` — the file is complete | installed | `fail` (absent) |

`canDownload` needs storage and network; `canTranscribe` needs **all** hard
checks plus the model.

The download is **resumable** (`Range: bytes=<have>-` against a `.part` file) and
**atomic** — the partial is renamed into place only after the body arrived and its
length matches what the server promised, so a cancelled or truncated download is
never mistaken for an installed model. `Content-Length`/`Content-Range` are read
defensively, and a server that ignores `Range` is handled by starting over.

**UI:** Settings → **AI assistant → Voice model** shows the state (Not installed ·
347 MB / Downloading · 42 % / Installed) and opens the setup sheet: the model's
name, size and credit, the five checks with their figures (e.g. storage “2.0 GB
free · 416 MB needed”), a progress bar, and the one action that helps (Download /
Resume / Cancel / Remove). The assistant plane links to the same sheet.

**Commands** (agent-drivable, like everything else): `speech.state`,
`speech.preflight`, `speech.download`, `speech.cancel`, `speech.remove`.

## The model

**Fluid Speech Mini** (GGUF) by FluidVoice — 347 MB, CC BY 4.0, built on NVIDIA
Parakeet TDT 0.6B v3 and Moondream Parakeet Ultra (both CC BY 4.0). It is
English-only, and runs under
[parakeet.cpp](https://github.com/mudler/parakeet.cpp) — the stock runtime the
GGUF build targets.

The download URL is `AppConfig.speechModelUrl`
(`--dart-define=SPEECH_MODEL_URL=…`), defaulting to the Hugging Face resolve URL.
It is public, so no secret is involved.

## The native side

The recogniser is **parakeet.cpp + ggml** (both MIT) running
[Fluid Speech Mini](https://huggingface.co/FluidVoice-Labs/fluid-speech-mini-gguf)
on the device. The runtime is C++, so the app compiles it for the target ABIs; the
JNI bridge is `android/app/src/main/jni/speech_jni.cpp` and the Kotlin wrapper is
`SpeechNative.kt`.

The sources are **fetched at pinned revisions** into `android/app/build/native-deps`
by the `:app:fetchSpeechEngine` Gradle task instead of being vendored, so the
repository carries no third-party C++ tree:

| Dependency | Revision |
|---|---|
| `mudler/parakeet.cpp` | `01abde80dd018570f7590bf59fcb46a495e8c0c2` |
| `ggml-org/ggml` (parakeet.cpp's `third_party/ggml`) | `e705c5fed490514458bdd2eaddc43bd098fcce9b` |

`src/main/jni/CMakeLists.txt` configures parakeet.cpp (shared library, CLI/server/
CED/voice-detect off, `GGML_NATIVE`/`GGML_LLAMAFILE` off for a cross build), builds
the JNI bridge against it, and applies parakeet.cpp's in-tree ggml patches — its
own hook looks under `CMAKE_SOURCE_DIR`, which is the wrong place when it is built
as a subproject.

The fetch **degrades gracefully**: with no network on a first build it logs a
warning and the CMake build emits a stub, so the APK still builds and the app
reports the engine as unavailable (the JNI calls fail cleanly and are caught).

### Channel contract

`MethodChannel('openmaps/speech')`

| Method | Result |
|---|---|
| `runtime` | `"available"` / `"unavailable"` — the runtime is in this build |
| `microphonePermission` | `"granted"` / `"denied"` — query only, no prompt |
| `freeBytes` | `int` — free space on the model's volume |
| `start` `{modelPath, language, audioFile?}` | loads the model once (reused across utterances), asks for the microphone if needed, and begins |
| `stop` | ends the utterance and releases the microphone |

`EventChannel('openmaps/speech/transcripts')` emits `{ "text": String, "isFinal":
bool }`. `start` reports a refused microphone as
`PlatformException(code: "permission")` and a missing model/runtime as
`PlatformException(code: "unavailable")`; both are already mapped to typed app
failures by `PlatformSpeechToTextService`.

### How recognition runs

Fluid Speech Mini is not a streaming model, so recognition is **buffered**:
`SpeechChannel` records 16 kHz mono PCM, re-transcribes the growing audio every
1.2 s of new speech (emitting `isFinal: false`), and transcribes once more when the
utterance ends — a 1.1 s pause, the 30 s cap, or the end of the input — emitting
`isFinal: true`, which is the transcript the assistant acts on. Decoding happens on
its own thread and the audio loop on another, so neither blocks the UI, and the
model (a few hundred megabytes) is loaded once per process and released with the
activity.

### Exercising it without a microphone

`start` also takes an optional `audioFile`: a 16 kHz mono 16-bit WAV fed through
the same pipeline at realtime pace. `--dart-define=SPEECH_AUDIO_FILE=/sdcard/…`
sets it for a development build (it is always empty in a product build, like the
automatic-sign-in key). This is how the engine is verified end to end on an
emulator: push a clip, build with the define, and the assistant transcribes it and
acts on the text.
