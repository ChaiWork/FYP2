/// Application configuration using compile-time `--dart-define` values.
///
/// Example:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000`
/// (On Android Emulator, `10.0.2.2` maps to host machine `localhost`.)
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const bool useDemoRepository = bool.fromEnvironment(
    'USE_DEMO_DATA',
    defaultValue: true,
  );

  /// True only when an explicit backend URL has been provided via `--dart-define`.
  static bool get hasLiveBackend => apiBaseUrl.trim().isNotEmpty;

  /// Human-readable mode label shown honestly in settings and diagnostics.
  static String get dataSourceLabel =>
      hasLiveBackend ? 'Live Backend ($apiBaseUrl)' : 'Local Demo Repository (No Backend URL Set)';
}
