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

## The native side (the remaining piece)

Everything above is Dart and tested. What is **not** in the repo yet is the
Android binding: build parakeet.cpp for the app's ABIs and implement the channels
`PlatformSpeechEngine` and `PlatformSpeechToTextService` expect.

| Channel | Method | Result |
|---|---|---|
| `openmaps/speech` | `runtime` | `"available"` / `"unavailable"` — is the runtime present? |
| `openmaps/speech` | `microphonePermission` | `"granted"` / `"denied"` — query only, no prompt |
| `openmaps/speech` | `freeBytes` | `int` — free space on the model's volume |
| `openmaps/speech` | `start` `{modelPath, language}` | request the microphone and begin streaming audio |
| `openmaps/speech` | `stop` | end the utterance and release the microphone |
| `openmaps/speech/transcripts` (event) | — | `{ "text": String, "isFinal": bool }` |

A refused microphone permission must be reported as
`PlatformException(code: "permission")`, and a missing model/runtime as
`PlatformException(code: "unavailable")`; both are already mapped to typed app
failures. The Dart side hands over the absolute `modelPath` it downloaded, so the
native code only has to load it.

Until that lands, `runtime` fails to answer, the preflight reports the engine as
**Unavailable**, and the model can still be downloaded so it is ready the moment
the engine ships. The app does not yet declare `RECORD_AUDIO`, so it asks for
nothing it cannot use.
