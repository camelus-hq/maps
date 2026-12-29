import 'assistant_service.dart';

/// The tools the assistant may call — the app's own MCP server, reached
/// in-process (see `lib/control/assistant_tools.dart`).
///
/// The assistant never touches the map, the search service or a notifier
/// directly: it calls a tool, and the tool dispatches an app command — the exact
/// path a tap takes. That keeps the voice assistant on the same drivable surface
/// an external agent uses.
abstract interface class AssistantTools {
  /// The tools advertised to the model (name, description, JSON Schema).
  Future<List<AssistantToolSpec>> list();

  /// Runs [name] with [arguments]; the returned string is the tool's result
  /// (passed back to the model verbatim). Implementations must not throw on a
  /// tool-level failure — they return the error text so the model can recover.
  Future<String> call(String name, Map<String, Object?> arguments);
}
