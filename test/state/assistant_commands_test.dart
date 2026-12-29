import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/data/fakes/fake_assistant_service.dart';
import 'package:openmaps/data/fakes/fake_assistant_tools.dart';
import 'package:openmaps/state/commands/command.dart';
import 'package:openmaps/state/commands/commands_provider.dart';
import 'package:openmaps/state/ports.dart';

/// The assistant is a first-class, agent-drivable surface: every step is a
/// command id that runs the same path the UI does.
void main() {
  // `ai.open`/`ai.close` touch the root navigator key, which needs the binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late FakeAssistantService service;

  setUp(() {
    service = FakeAssistantService();
    container = ProviderContainer(
      overrides: <Override>[
        assistantServiceProvider.overrideWithValue(service),
        assistantToolsProvider.overrideWithValue(FakeAssistantTools()),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<Object?> run(
    String id, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => container.read(commandRegistryProvider).dispatch(id, params);

  Future<Map<String, Object?>> configure() async =>
      await run('ai.provider.set', <String, Object?>{
        'baseUrl': 'https://api.example.com/v1',
        'model': 'test-model',
        'apiKey': 'secret-key',
      }) as Map<String, Object?>;

  test(
    'ai.provider.set stores and ai.provider.get reads it, key hidden',
    () async {
      final Map<String, Object?> saved = await configure();
      expect(saved['baseUrl'], 'https://api.example.com/v1');
      expect(saved['model'], 'test-model');
      expect(saved['configured'], isTrue);
      expect(saved['hasApiKey'], isTrue);
      // The key is a secret and must never be reported.
      expect(saved.containsKey('apiKey'), isFalse);

      final Map<String, Object?> read =
          await run('ai.provider.get') as Map<String, Object?>;
      expect(read['model'], 'test-model');
      expect(read.containsKey('apiKey'), isFalse);
    },
  );

  test('ai.provider.set rejects a non-string field', () async {
    await expectLater(
      run('ai.provider.set', <String, Object?>{'baseUrl': 42}),
      throwsA(isA<CommandException>()),
    );
  });

  test('ai.listen opens the plane and ai.close clears it', () async {
    final Map<String, Object?> opened =
        await run('ai.listen') as Map<String, Object?>;
    expect(opened['open'], isTrue);
    expect(opened['phase'], 'listening');

    final Map<String, Object?> closed =
        await run('ai.close') as Map<String, Object?>;
    expect(closed['open'], isFalse);
    expect(closed['phase'], 'closed');
  });

  test('ai.transcript + ai.ask drive a full turn', () async {
    await configure();
    await run('ai.transcript', <String, Object?>{'text': 'where is coffee'});
    final Map<String, Object?> asked =
        await run('ai.ask') as Map<String, Object?>;
    expect(asked['transcript'], 'where is coffee');
    expect(asked['reply'], 'Echo: where is coffee');
    expect(asked['turns'], 2);
    expect(asked['providerConfigured'], isTrue);
  });

  test('ai.transcript can send in one step', () async {
    await configure();
    final Map<String, Object?> result = await run(
      'ai.transcript',
      <String, Object?>{'text': 'hello', 'send': true},
    ) as Map<String, Object?>;
    expect(result['reply'], 'Echo: hello');
    // The keyless build has no recogniser; the flag resolves even when the turn
    // is driven by a command rather than by opening the plane.
    expect(result['voiceUnavailable'], isTrue);
  });

  test('ai.transcript rejects a missing text', () async {
    await expectLater(
      run('ai.transcript', const <String, Object?>{}),
      throwsA(isA<CommandException>()),
    );
  });

  test('ai.state reports an error when no provider is configured', () async {
    await run('ai.listen');
    final Map<String, Object?> asked = await run('ai.ask', <String, Object?>{
      'text': 'hi',
    }) as Map<String, Object?>;
    expect(asked['phase'], 'error');
    expect(asked['providerConfigured'], isFalse);
    expect(asked['error'], isNotNull);
  });

  test('ai.cancel returns to listening', () async {
    await configure();
    await run('ai.listen');
    final Map<String, Object?> result =
        await run('ai.cancel') as Map<String, Object?>;
    expect(result['phase'], 'listening');
  });
}
