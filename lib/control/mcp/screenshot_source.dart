/// Captures a PNG of the running app for `camelusmaps_screenshot`.
abstract interface class ScreenshotSource {
  /// Raw PNG bytes, or `null` when this source cannot capture (the caller falls
  /// back to the control channel's `ui.screenshot`).
  Future<List<int>?> capture();
}

/// A [ScreenshotSource] backed by an app callback (the in-app screenshot
/// capture, which composites the live map). A failure yields `null` so the tool
/// falls back to `ui.screenshot` instead of erroring.
class CallbackScreenshotSource implements ScreenshotSource {
  CallbackScreenshotSource(this._capture);

  final Future<List<int>?> Function() _capture;

  @override
  Future<List<int>?> capture() async {
    try {
      return await _capture();
    } catch (_) {
      return null;
    }
  }
}

/// A source that never captures — used in tests and when no capture exists.
class NoScreenshotSource implements ScreenshotSource {
  const NoScreenshotSource();

  @override
  Future<List<int>?> capture() async => null;
}
