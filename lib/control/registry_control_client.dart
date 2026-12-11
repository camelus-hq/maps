import '../state/commands/command_registry.dart';
import 'mcp/control_client.dart';

/// [ControlClient] that dispatches straight into the app's command registry —
/// the in-app backend for the MCP endpoint, with no socket hop.
class RegistryControlClient implements ControlClient {
  RegistryControlClient(this.registry);

  final CommandRegistry registry;

  @override
  Future<Object?> call(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => registry.dispatch(method, params);

  @override
  Future<void> close() async {}
}
