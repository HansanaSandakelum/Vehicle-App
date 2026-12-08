/// App-wide configuration in ONE place.
///
/// The backend URL changes often (Cloudflare tunnel), so:
///  1. Quick way: edit [_defaultBaseUrl] below and hot-restart.
///  2. Better way (no code edit): pass it when running/building:
///       flutter run --dart-define=BASE_URL=https://my-new-url.trycloudflare.com
///       flutter build apk --dart-define=BASE_URL=https://api.adeona.lk
///     A value passed with --dart-define always wins over the default.
class AppConfig {
  AppConfig._(); // Private constructor: this class is only a holder of constants.

  static const String appName = 'Adeona Driver';

  /// Shown on the Profile screen. Keep in sync with "version:" in pubspec.yaml
  /// (or pass --dart-define=APP_VERSION=1.0.1 when building).
  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  // ---------------------------------------------------------------------------
  // BACKEND
  // ---------------------------------------------------------------------------

  /// Production backend (no trailing slash needed).
  /// For a local server on the Android emulator use: http://10.0.2.2:5000
  static const String _defaultBaseUrl = 'https://vms.adeonatech.net';

  /// `String.fromEnvironment` reads the --dart-define=BASE_URL=... value at
  /// compile time. If none was given, the default above is used.
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: _defaultBaseUrl,
  );

  /// Every endpoint lives under this prefix.
  static const String apiPrefix = '/api/v1';

  /// Full base for Dio, e.g. https://xxx.trycloudflare.com/api/v1
  static String get apiBaseUrl {
    final cleaned = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$cleaned$apiPrefix';
  }

  // ---------------------------------------------------------------------------
  // MOCK DATA (built-in sample data, for demos without a server)
  // ---------------------------------------------------------------------------

  /// false = the app talks to the real server at [baseUrl] (default).
  /// true  = the app uses built-in SAMPLE data. No server is needed.
  /// Turn sample data on without editing code:
  ///   flutter run --dart-define=USE_MOCK=true
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: false,
  );

  /// Fake "network" delay for mock calls, so loading spinners are visible.
  static const Duration mockDelay = Duration(milliseconds: 900);

  // ---------------------------------------------------------------------------
  // NETWORK TIMEOUTS (drivers are often on weak mobile data)
  // ---------------------------------------------------------------------------
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Photo uploads can be slow on 3G/4G, so allow more time to send.
  static const Duration sendTimeout = Duration(seconds: 60);

  // ---------------------------------------------------------------------------
  // BUSINESS RULES
  // ---------------------------------------------------------------------------
  static const String currency = 'LKR';

  /// Background GPS interval: 5 minutes.
  /// For quick testing you can shorten it without editing code:
  ///   flutter run --dart-define=GPS_INTERVAL_SECONDS=30
  static const int _gpsIntervalOverride = int.fromEnvironment(
    'GPS_INTERVAL_SECONDS',
    defaultValue: 0,
  );
  static Duration get gpsInterval => _gpsIntervalOverride > 0
      ? Duration(seconds: _gpsIntervalOverride)
      : const Duration(minutes: 5);

  /// "5 min" (or "30 sec" when testing). Used in sentences.
  static String get gpsIntervalText => gpsInterval.inMinutes >= 1
      ? '${gpsInterval.inMinutes} min'
      : '${gpsInterval.inSeconds} sec';

  /// "5-Min" (or "30-Sec" when testing). Used on the GPS badge.
  static String get gpsIntervalLabel => gpsInterval.inMinutes >= 1
      ? '${gpsInterval.inMinutes}-Min'
      : '${gpsInterval.inSeconds}-Sec';
  static const int maxReceiptPhotos = 5;
}
