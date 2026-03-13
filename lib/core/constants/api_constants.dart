class ApiConstants {
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://43.157.5.90:8080',
  );

  static const String geocodingBaseUrl = 'https://nominatim.openstreetmap.org';
}