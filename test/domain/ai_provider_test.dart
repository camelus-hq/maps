import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/domain/entities/ai_provider.dart';

/// The user-configured, OpenAI-compatible provider value — hostile-input safe
/// and fully round-tripping, with no hardcoded provider anywhere.
void main() {
  group('resolveChatCompletionsUri', () {
    test('appends the chat path to an API root', () {
      expect(
        resolveChatCompletionsUri('https://api.example.com/v1')?.toString(),
        'https://api.example.com/v1/chat/completions',
      );
    });

    test('tolerates a trailing slash', () {
      expect(
        resolveChatCompletionsUri('https://api.example.com/v1/')?.toString(),
        'https://api.example.com/v1/chat/completions',
      );
    });

    test('passes an explicit endpoint through unchanged', () {
      expect(
        resolveChatCompletionsUri('https://api.example.com/v1/chat/completions')
            ?.toString(),
        'https://api.example.com/v1/chat/completions',
      );
    });

    test('accepts a bare host and a self-hosted port', () {
      expect(
        resolveChatCompletionsUri('http://127.0.0.1:11434/v1')?.toString(),
        'http://127.0.0.1:11434/v1/chat/completions',
      );
      expect(
        resolveChatCompletionsUri('https://openrouter.ai/api/v1')?.toString(),
        'https://openrouter.ai/api/v1/chat/completions',
      );
    });

    test('rejects empty, non-http and hostless values', () {
      expect(resolveChatCompletionsUri(''), isNull);
      expect(resolveChatCompletionsUri('   '), isNull);
      expect(resolveChatCompletionsUri('ftp://example.com'), isNull);
      expect(resolveChatCompletionsUri('not a url'), isNull);
      expect(resolveChatCompletionsUri('https://'), isNull);
    });
  });

  group('AiProviderConfig', () {
    test('is configured only with a usable URL and a model', () {
      const AiProviderConfig none = AiProviderConfig();
      expect(none.isConfigured, isFalse);

      expect(
        const AiProviderConfig(baseUrl: 'https://api.example.com/v1')
            .isConfigured,
        isFalse,
        reason: 'a model id is required too',
      );
      expect(
        const AiProviderConfig(baseUrl: 'nonsense', model: 'm').isConfigured,
        isFalse,
        reason: 'a bad URL is not configured',
      );
      expect(
        const AiProviderConfig(
          baseUrl: 'https://api.example.com/v1',
          model: 'm',
        ).isConfigured,
        isTrue,
      );
    });

    test('survives a full JSON round-trip', () {
      const AiProviderConfig provider = AiProviderConfig(
        baseUrl: 'https://api.example.com/v1',
        apiKey: 'secret',
        model: 'gpt-4o-mini',
        systemPrompt: 'Be brief.',
      );
      final AiProviderConfig restored = AiProviderConfig.fromJson(
        provider.toJson(),
      );
      expect(restored, provider);
    });

    test('parses hostile input into "not configured" instead of throwing', () {
      expect(AiProviderConfig.fromJson(null), const AiProviderConfig());
      expect(AiProviderConfig.fromJson('nope'), const AiProviderConfig());
      expect(
        AiProviderConfig.fromJson(<Object?>[1, 2]),
        const AiProviderConfig(),
      );
      expect(
        AiProviderConfig.fromJson(<String, Object?>{
          'baseUrl': 42,
          'model': <String>['x'],
          'apiKey': null,
        }),
        const AiProviderConfig(),
      );
    });

    test('caps oversized fields and trims whitespace', () {
      final AiProviderConfig provider = AiProviderConfig(
        baseUrl: '  https://api.example.com/v1  ',
        model: 'x' * 1000,
      ).sanitized();
      expect(provider.baseUrl, 'https://api.example.com/v1');
      expect(provider.model.length, AiProviderConfig.maxModelLength);
    });

    test('falls back to the default system prompt when none is set', () {
      expect(
        const AiProviderConfig().effectiveSystemPrompt,
        AiProviderConfig.defaultSystemPrompt,
      );
      expect(
        const AiProviderConfig(systemPrompt: 'Custom').effectiveSystemPrompt,
        'Custom',
      );
    });

    test('displayHost shows the host, never the key', () {
      const AiProviderConfig provider = AiProviderConfig(
        baseUrl: 'https://api.example.com/v1',
        apiKey: 'super-secret',
      );
      expect(provider.displayHost, 'api.example.com');
      expect(provider.toString(), isNot(contains('super-secret')));
    });
  });
}
