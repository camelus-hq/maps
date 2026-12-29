import 'package:flutter/services.dart';

import '../../domain/entities/speech_model.dart';
import '../../domain/ports/speech_engine.dart';

/// [SpeechEngine] over the native `openmaps/speech` channel.
///
/// The channel is the same one [PlatformSpeechToTextService] recognises with;
/// this adapter only *queries* it, so preflight can report each precondition on
/// its own. Where the handler is absent (desktop/web, or an Android build
/// without the parakeet.cpp binding) the runtime is reported `unavailable`, the
/// microphone and free space as `unknown` — never an exception.
class PlatformSpeechEngine implements SpeechEngine {
  PlatformSpeechEngine({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(controlChannel);

  /// The channel both this probe and the recogniser share.
  static const String controlChannel = 'openmaps/speech';

  final MethodChannel _channel;

  @override
  Future<SpeechRuntimeState> runtime() async {
    try {
      final String? answer = await _channel.invokeMethod<String>('runtime');
      return switch (answer) {
        'available' => SpeechRuntimeState.available,
        'unavailable' => SpeechRuntimeState.unavailable,
        _ => SpeechRuntimeState.unknown,
      };
    } on MissingPluginException {
      return SpeechRuntimeState.unavailable;
    } on PlatformException {
      return SpeechRuntimeState.unknown;
    }
  }

  @override
  Future<SpeechPermissionState> microphone() async {
    try {
      final String? answer = await _channel.invokeMethod<String>(
        'microphonePermission',
      );
      return switch (answer) {
        'granted' => SpeechPermissionState.granted,
        'denied' => SpeechPermissionState.denied,
        _ => SpeechPermissionState.unknown,
      };
    } on MissingPluginException {
      return SpeechPermissionState.unknown;
    } on PlatformException {
      return SpeechPermissionState.unknown;
    }
  }

  @override
  Future<int?> freeBytes() async {
    try {
      final int? answer = await _channel.invokeMethod<int>('freeBytes');
      return answer != null && answer > 0 ? answer : null;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
