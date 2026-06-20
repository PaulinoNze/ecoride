class AppConstants {
  AppConstants._();

  // ── API ────────────────────────────────────────────────────────────────
  /// Android emulator  → 192.168.11.120
  /// iOS simulator     → localhost
  /// Physical device   → your LAN IP, e.g. 192.168.1.X
  static const String baseUrl = 'http://192.168.11.120:8080/api';

  static const String tokenKey    = 'ecoride_token';
  static const String userKey     = 'ecoride_user';
  static const Duration timeout   = Duration(seconds: 15);

  // ── Map ────────────────────────────────────────────────────────────────
  // Casablanca center
  static const double defaultLat  = 33.5731;
  static const double defaultLng  = -7.5898;
  static const double defaultZoom = 14.0;
  static const double nearbyRadiusKm = 2.0;

  // ── Pricing ────────────────────────────────────────────────────────────
  static const double pricePerMin = 0.15;
  static const double unlockFee   = 1.00;

  // ── App ────────────────────────────────────────────────────────────────
  static const String appName     = 'EcoRide';
  static const String tagline     = 'Move green. Move free.';
}
