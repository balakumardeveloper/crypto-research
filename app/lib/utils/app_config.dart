class AppConfig {
  /// Backend base URL.
  /// - Android emulator: `http://10.0.2.2:3000` (default)
  /// - iOS simulator:    `http://localhost:3000`
  /// - Real device:      `http://<laptop-ip>:3000`
  ///
  /// Override at run time without editing code:
  /// flutter run --dart-define=API_BASE_URL=http://192.168.1.5:3000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
}
