import 'dart:io';

import 'package:openmaps/control/mcp/screenshot_source.dart';

/// Captures the emulator/device screen with adb, which (unlike the in-app
/// `ui.screenshot`) includes the Mapbox platform view when run over USB.
class AdbScreenshotSource implements ScreenshotSource {
  AdbScreenshotSource({this.serial});

  /// Optional adb device serial (`-s <serial>`) when several are attached.
  final String? serial;

  @override
  Future<List<int>?> capture() async {
    try {
      final ProcessResult result = await Process.run('adb', <String>[
        if (serial != null) ...<String>['-s', serial!],
        'exec-out',
        'screencap',
        '-p',
      ], stdoutEncoding: null).timeout(const Duration(seconds: 20));
      if (result.exitCode != 0) {
        return null;
      }
      final Object? out = result.stdout;
      return out is List<int> ? out : null;
    } catch (_) {
      return null;
    }
  }
}
