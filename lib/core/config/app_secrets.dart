/// API keys loaded at build time via --dart-define.
///
/// To run locally:
///   flutter run --dart-define=WORDNIK_KEY=your_key_here
///
/// To build for web:
///   flutter build web --dart-define=WORDNIK_KEY=your_key_here
///
/// This file is safe to commit — it contains NO actual keys.
/// The key is injected at compile time and baked into the binary,
/// never appearing in source control.
abstract final class AppSecrets {
  static const String wordnikApiKey = String.fromEnvironment(
    'WORDNIK_KEY',
    defaultValue: '',
  );

  /// Anthropic API key — injected at build time, never committed to source.
  ///
  /// To run locally:
  ///   flutter run --dart-define=ANTHROPIC_KEY=sk-ant-...
  ///
  /// To build for web:
  ///   flutter build web --dart-define=ANTHROPIC_KEY=sk-ant-...
  static const String anthropicApiKey = String.fromEnvironment(
    'ANTHROPIC_KEY',
    defaultValue: '',
  );

  /// OpenAI API key — used for Whisper speech-to-text transcription.
  ///
  /// To run locally:
  ///   flutter run --dart-define=OPENAI_KEY=sk-...
  ///
  /// To build for release:
  ///   flutter build apk --dart-define=OPENAI_KEY=sk-...
  static const String openAiApiKey = String.fromEnvironment(
    'OPENAI_KEY',
    defaultValue: '',
  );
}
