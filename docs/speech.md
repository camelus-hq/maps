# Speech-to-text (voice assistant)

The voice assistant transcribes what you say **on device** and then sends the
text to the inference provider you configured. This document records the
architecture and the one piece that is not in the Dart code.

## What runs today

- **The port.** `SpeechToTextService` (`lib/domain/ports/speech_to_text.dart`)
  streams `SpeechTranscript` updates (`text`, `isFinal`) for one utterance.
- **The wiring.** `AssistantController` starts the recogniser when a session
  opens or the microphone is tapped, paints partial transcripts into the plane as
  they arrive, and sends the turn on a final transcript (or when you stop
  listening). A recogniser failure (for example a refused microphone permission)
  becomes an explicit error state; it never crashes the session.
- **The graceful default.** Where a recogniser is not available the session still
  opens and the plane says so — you type instead. Keyless/test runs use
  `FakeSpeechToTextService`, which reports unavailable unless a test opts in.
- **The adapter contract.** `PlatformSpeechToTextService`
  (`lib/data/ai/platform_speech_to_text_service.dart`) is wired by
  `lib/app/di.dart` and drives the native side through two channels.

## The model

**Fluid Speech Mini** (GGUF) by FluidVoice — 347 MB, CC BY 4.0, built on NVIDIA
Parakeet TDT 0.6B v3 and Moondream Parakeet Ultra (both CC BY 4.0). It is
English-only. Because of its size it is a download, not a bundled asset:
`PlatformSpeechToTextService.modelUrl` / `modelFileName` name it, and the native
side is expected to fetch it into app storage once and load it from there.

It runs under [parakeet.cpp](https://github.com/mudler/parakeet.cpp) — the stock
runtime the GGUF build targets.

## The native side (the remaining piece)

The Dart contract is complete and unit-tested; the Android binding is not in the
repo yet, so on a device `isAvailable` answers `false` and the plane invites
typing. Implementing it means, under `android/`:

1. **Build parakeet.cpp** for the app's ABIs (CMake + NDK) and add the model
   download/load, then
2. **Implement the channels** `PlatformSpeechToTextService` expects:

   | Channel | Method | Result |
   |---|---|---|
   | `openmaps/speech` | `isAvailable` | `bool` — model file present and runtime loaded |
   | `openmaps/speech` | `start` `{modelUrl, modelFile, language}` | request the microphone and begin streaming |
   | `openmaps/speech` | `stop` | end the utterance and release the microphone |
   | `openmaps/speech/transcripts` (event) | — | `{ "text": String, "isFinal": bool }` |

   A refused microphone permission must be reported as
   `PlatformException(code: "permission")`, and a missing model/runtime as
   `PlatformException(code: "unavailable")` — both are mapped to typed app
   failures the UI already handles.

The `RECORD_AUDIO` permission is not requested until this lands, so the app asks
for nothing it cannot use.
