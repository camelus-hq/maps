/// A failure reported by the OpenMaps control surface.
///
/// Shared by the in-app MCP endpoint and the host bridge, so an error from a
/// command surfaces identically in both.
class ControlException implements Exception {
  ControlException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'ControlException($code): $message';
}

/// Dispatches a command to the app and returns its serialisable result.
///
/// Implemented by the in-app `RegistryControlClient` (calls the command
/// registry directly) and by the bridge's TCP client (`tool/openmaps_cli`). The
/// MCP tool surface is identical either way.
abstract interface class ControlClient {
  /// Dispatch a command and return its serialisable result.
  Future<Object?> call(String method, [Map<String, Object?> params]);

  Future<void> close();
}
