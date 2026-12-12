import '../core/errors/app_exception.dart';
import '../state/commands/command.dart';

/// A failed command described for the control surface: a stable machine-readable
/// [code] and a human-readable [message].
class CommandFailure {
  const CommandFailure(this.code, this.message);

  /// A short, stable identifier (e.g. `not_found`, `bad_params`, `internal`).
  final String code;

  /// What went wrong, safe to show to a caller.
  final String message;
}

/// Describes why a command failed, so the control channel and the MCP endpoint
/// report *what* actually happened instead of a generic "Command failed".
///
/// Command handlers throw typed failures: [CommandException] for input problems
/// they detect themselves, and the [AppException] family ([NotFoundException],
/// [NetworkException], …) for domain/data failures. Anything else is unexpected
/// and keeps its own [Object.toString] so an unclassified bug still names itself.
///
/// This is the one place the two control surfaces (the JSON-lines server and the
/// in-app MCP client) share the mapping, so an error looks the same over both.
CommandFailure describeCommandFailure(Object error) {
  if (error is CommandException) {
    return CommandFailure(error.code, error.message);
  }
  if (error is AppException) {
    return CommandFailure(_codeFor(error), error.message);
  }
  return CommandFailure('internal', error.toString());
}

String _codeFor(AppException error) => switch (error) {
  // OfflineException is a subtype of NetworkException, so it is matched first.
  OfflineException() => 'offline',
  NetworkException() => 'network',
  RequestTimeoutException() => 'timeout',
  NotFoundException() => 'not_found',
  ValidationException() => 'bad_params',
  UnsupportedException() => 'unsupported',
  UnknownException() => 'internal',
};
