/// Build-time configuration.
///
/// Override the server address when running, e.g.:
///   flutter run --dart-define=API_BASE_URL=http://192.168.0.10:8000
///
/// The default `10.0.2.2` is how the Android emulator reaches `localhost`
/// of the computer it runs on (where `php artisan serve` is listening).
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const requestTimeout = Duration(seconds: 15);
}
