import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openmaps/app/di.dart';
import 'package:openmaps/control/assistant_tools.dart';
import 'package:openmaps/core/config/app_config.dart';
import 'package:openmaps/data/ai/http_speech_model_store.dart';
import 'package:openmaps/data/ai/openai_compatible_assistant_service.dart';
import 'package:openmaps/data/ai/platform_speech_engine.dart';
import 'package:openmaps/data/ai/platform_speech_to_text_service.dart';
import 'package:openmaps/state/ports.dart';

/// The DI assistant wiring: the real app talks to the user's OpenAI-compatible
/// endpoint and drives the map through its own in-process MCP server.
void main() {
  test('the app wires the OpenAI-compatible service and the MCP tools', () {
    final ProviderContainer container = ProviderContainer(
      overrides: buildAppOverrides(AppConfig.empty),
    );
    addTearDown(container.dispose);

    expect(
      container.read(assistantServiceProvider),
      isA<OpenAiCompatibleAssistantService>(),
    );
    expect(container.read(assistantToolsProvider), isA<McpAssistantTools>());
    expect(
      container.read(speechToTextProvider),
      isA<PlatformSpeechToTextService>(),
    );
    expect(container.read(speechEngineProvider), isA<PlatformSpeechEngine>());
    expect(
      container.read(speechModelStoreProvider),
      isA<HttpSpeechModelStore>(),
    );
  });
}
