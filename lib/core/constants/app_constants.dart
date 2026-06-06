/// Application-wide constants for spacing, sizing, and API configuration.
abstract class AppConstants {
  AppConstants._();

  // ── API ────────────────────────────────────────────────────────────────────
  static const String baseUrl = 'https://www.arbeitnow.com';
  static const String jobsEndpoint = '/api/job-board-api';

  // ── Timeouts (milliseconds) ────────────────────────────────────────────────
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 20000;
  static const int sendTimeout = 10000;

  // ── Spacing ────────────────────────────────────────────────────────────────
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;

  // ── Border Radii ───────────────────────────────────────────────────────────
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
  static const double radiusCircle = 100.0;

  // ── Card Elevation ─────────────────────────────────────────────────────────
  static const double cardElevation = 2.0;

  // ── Storage Keys ──────────────────────────────────────────────────────────
  static const String bookmarksKey = 'hirehub_bookmarks';
}
