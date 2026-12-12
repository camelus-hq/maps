import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/control/command_error.dart';
import 'package:openmaps/core/errors/app_exception.dart';
import 'package:openmaps/state/commands/command.dart';

void main() {
  test('a CommandException keeps its own code and message', () {
    final CommandFailure failure = describeCommandFailure(
      const CommandException('bad_params', '"id" is required'),
    );
    expect(failure.code, 'bad_params');
    expect(failure.message, '"id" is required');
  });

  test(
    'typed app failures map to a descriptive code and keep their message',
    () {
      const NotFoundException notFound = NotFoundException(
        'Place not found: node/1',
      );
      expect(describeCommandFailure(notFound).code, 'not_found');
      expect(
        describeCommandFailure(notFound).message,
        'Place not found: node/1',
      );

      expect(
        describeCommandFailure(const ValidationException('bad')).code,
        'bad_params',
      );
      expect(
        describeCommandFailure(const OfflineException('no network')).code,
        'offline',
      );
      expect(
        describeCommandFailure(const NetworkException('network')).code,
        'network',
      );
      expect(
        describeCommandFailure(const RequestTimeoutException('slow')).code,
        'timeout',
      );
      expect(
        describeCommandFailure(const UnsupportedException('nope')).code,
        'unsupported',
      );
      expect(
        describeCommandFailure(const UnknownException('huh')).code,
        'internal',
      );
    },
  );

  test(
    'an unexpected error still names itself instead of "Command failed"',
    () {
      final CommandFailure failure = describeCommandFailure(
        StateError('kaboom'),
      );
      expect(failure.code, 'internal');
      expect(failure.message, contains('kaboom'));
      expect(failure.message, isNot('Command failed'));
    },
  );
}
