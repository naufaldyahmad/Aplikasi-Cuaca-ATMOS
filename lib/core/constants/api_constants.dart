/// Open-Meteo API Endpoints and query configuration constants
class ApiConstants {
  ApiConstants._();

  static const String weatherBaseUrl = 'https://api.open-meteo.com/v1';
  static const String geocodingBaseUrl = 'https://geocoding-api.open-meteo.com/v1';

  static const String forecastEndpoint = '/forecast';
  static const String searchEndpoint = '/search';

  // Default coordinate: Makassar, South Sulawesi, Indonesia
  static const double defaultLatitude = -5.1477;
  static const double defaultLongitude = 119.4327;
  static const String defaultCityName = 'Makassar';
  static const String defaultCountry = 'Indonesia';
  static const String defaultAdmin = 'Sulawesi Selatan';

  // Request timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  // Cache duration (15 minutes)
  static const Duration cacheValidityDuration = Duration(minutes: 15);
}
