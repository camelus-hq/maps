import '../state/commands/command_registry.dart';
import 'command_error.dart';
import 'mcp/control_client.dart';

/// [ControlClient] that dispatches straight into the app's command registry —
/// the in-app backend for the MCP endpoint, with no socket hop.
///
/// A handler failure normally crosses the command boundary as a typed
/// [AppException] (e.g. `NotFoundException`) or a `CommandException`; this
/// translates it to a [ControlException] with the same code/message the bridge
/// reports, so an MCP client sees one error shape regardless of transport and
/// never the generic "internal" without a reason.
class RegistryControlClient implements ControlClient {
  RegistryControlClient(this.registry);

  final CommandRegistry registry;

  @override
  Future<Object?> call(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    try {
      return await registry.dispatch(method, params);
    } catch (error) {
      final CommandFailure failure = describeCommandFailure(error);
      throw ControlException(failure.code, failure.message);
    }
  }

  @override
  Future<void> close() async {}
}
