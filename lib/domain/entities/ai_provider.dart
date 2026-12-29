/// A user-configured, **OpenAI-compatible** inference provider.
///
/// Nothing about the provider is hardcoded: the user enters the base URL, the
/// model id and (optionally) an API key in settings, and the app talks to the
/// `/chat/completions` endpoint those describe. Any service that speaks the
/// OpenAI chat-completions wire format — a hosted API, a self-hosted gateway,
/// llama.cpp/Ollama's OpenAI shim — works without a code change.
///
/// The value is pure data (no Flutter, no HTTP) so it can live in `domain/` and
/// be persisted by the settings repository. All parsing is hostile-input safe:
/// unknown fields are ignored, every field is null-checked and length-capped,
/// and a malformed base URL simply resolves to `null` (the provider is then
/// reported as not configured) rather than throwing.
class AiProviderConfig {
  const AiProviderConfig({
    this.baseUrl = '',
    this.apiKey = '',
    this.model = '',
    this.systemPrompt = '',
  });

  /// The API base URL, e.g. `https://api.example.com/v1` (the `/chat/completions`
  /// path is appended by [resolveChatCompletionsUri]). A URL that already ends
  /// in `/chat/completions` is used verbatim.
  final String baseUrl;

  /// Bearer token sent as `Authorization: Bearer <apiKey>`; empty sends none.
  final String apiKey;

  /// The model id sent in the request body (e.g. `gpt-4o-mini`, `qwen2.5:7b`).
  final String model;

  /// Extra instructions prepended to every conversation. Empty uses
  /// [defaultSystemPrompt].
  final String systemPrompt;

  /// Bounds, so a hand-edited store or a pasted blob can never produce an
  /// unbounded value that then goes on the wire.
  static const int maxBaseUrlLength = 400;
  static const int maxApiKeyLength = 512;
  static const int maxModelLength = 200;
  static const int maxSystemPromptLength = 4000;

  /// The instructions the assistant runs under when the user set none.
  ///
  /// It describes the app's own tool surface (the MCP server's tools), so the
  /// model knows it can drive the map by calling `camelusmaps_execute` with a
  /// command id from `camelusmaps_list_commands`.
  static const String defaultSystemPrompt =
      'You are the OpenMaps voice assistant. You drive the OpenMaps map app '
      'through its tools. Call camelusmaps_list_commands to learn the available '
      'commands, then camelusmaps_execute to run one (for example search.query '
      'with {"text":"coffee"}). Prefer acting over asking: the user wants the '
      'map changed, not an explanation. Keep spoken replies short (one or two '
      'sentences) and confirm what you did.';

  /// Whether enough is configured to attempt a request (a URL and a model).
  bool get isConfigured =>
      resolveChatCompletionsUri(baseUrl) != null && model.trim().isNotEmpty;

  /// The `POST …/chat/completions` endpoint, or `null` when [baseUrl] is not a
  /// usable http(s) URL.
  Uri? get endpoint => resolveChatCompletionsUri(baseUrl);

  /// The system prompt actually used (the user's, else the default).
  String get effectiveSystemPrompt =>
      systemPrompt.trim().isEmpty ? defaultSystemPrompt : systemPrompt.trim();

  /// The host part of [baseUrl] for display, or the raw value when it is not a
  /// URL yet. Never the key.
  String get displayHost {
    final Uri? uri = Uri.tryParse(baseUrl.trim());
    if (uri != null && uri.host.isNotEmpty) {
      return uri.host;
    }
    return baseUrl.trim();
  }

  AiProviderConfig copyWith({
    String? baseUrl,
    String? apiKey,
    String? model,
    String? systemPrompt,
  }) => AiProviderConfig(
    baseUrl: baseUrl ?? this.baseUrl,
    apiKey: apiKey ?? this.apiKey,
    model: model ?? this.model,
    systemPrompt: systemPrompt ?? this.systemPrompt,
  );

  /// A normalised copy: fields trimmed and capped, so what is stored is what is
  /// sent.
  AiProviderConfig sanitized() => AiProviderConfig(
    baseUrl: _cap(baseUrl.trim(), maxBaseUrlLength),
    apiKey: _cap(apiKey.trim(), maxApiKeyLength),
    model: _cap(model.trim(), maxModelLength),
    systemPrompt: _cap(systemPrompt.trim(), maxSystemPromptLength),
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'baseUrl': baseUrl,
    'apiKey': apiKey,
    'model': model,
    'systemPrompt': systemPrompt,
  };

  /// Parses a stored value, tolerating anything: a non-map, missing or wrongly
  /// typed fields all fall back to empty (the provider is then unconfigured).
  factory AiProviderConfig.fromJson(Object? value) {
    if (value is! Map<Object?, Object?>) {
      return const AiProviderConfig();
    }
    return AiProviderConfig(
      baseUrl: _string(value['baseUrl'], maxBaseUrlLength),
      apiKey: _string(value['apiKey'], maxApiKeyLength),
      model: _string(value['model'], maxModelLength),
      systemPrompt: _string(value['systemPrompt'], maxSystemPromptLength),
    );
  }

  static String _string(Object? value, int maxLength) =>
      value is String ? _cap(value.trim(), maxLength) : '';

  static String _cap(String value, int maxLength) =>
      value.length <= maxLength ? value : value.substring(0, maxLength);

  @override
  bool operator ==(Object other) =>
      other is AiProviderConfig &&
      other.baseUrl == baseUrl &&
      other.apiKey == apiKey &&
      other.model == model &&
      other.systemPrompt == systemPrompt;

  @override
  int get hashCode => Object.hash(baseUrl, apiKey, model, systemPrompt);

  /// A debug string that never leaks the key.
  @override
  String toString() =>
      'AiProviderConfig(baseUrl: $baseUrl, model: $model, '
      'apiKey: ${apiKey.isEmpty ? '<none>' : '<set>'})';
}

/// Resolves the `POST …/chat/completions` URI for an OpenAI-compatible [baseUrl].
///
/// Returns `null` for an empty or non-http(s) URL, so a bad value is reported as
/// "not configured" rather than producing a broken request. A URL that already
/// names the endpoint is passed through unchanged; otherwise `/chat/completions`
/// is appended to the (trailing-slash-stripped) path, so the user may enter
/// either `https://host/v1` or `https://host/v1/chat/completions`.
Uri? resolveChatCompletionsUri(String baseUrl) {
  final String trimmed = baseUrl.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final Uri? uri = Uri.tryParse(trimmed);
  if (uri == null || uri.host.isEmpty) {
    return null;
  }
  if (uri.scheme != 'http' && uri.scheme != 'https') {
    return null;
  }
  final String path = uri.path.replaceAll(RegExp(r'/+$'), '');
  if (path.endsWith('/chat/completions')) {
    return uri;
  }
  return uri.replace(path: '$path/chat/completions');
}
