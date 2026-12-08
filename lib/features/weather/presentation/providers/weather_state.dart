import '../../domain/entities/weather_data.dart';
import '../../domain/entities/weather_location.dart';

enum WeatherStatus { initial, loading, refreshing, success, error }

class WeatherState {
  final WeatherStatus status;
  final WeatherLocation selectedLocation;
  final WeatherData? weatherData;
  final String? errorMessage;
  final bool isFavorite;

  const WeatherState({
    required this.status,
    required this.selectedLocation,
    this.weatherData,
    this.errorMessage,
    this.isFavorite = false,
  });

  bool get isLoading => status == WeatherStatus.loading;
  bool get isRefreshing => status == WeatherStatus.refreshing;
  bool get isSuccess => status == WeatherStatus.success;
  bool get isError => status == WeatherStatus.error;
  bool get hasData => weatherData != null;

  WeatherState copyWith({
    WeatherStatus? status,
    WeatherLocation? selectedLocation,
    WeatherData? weatherData,
    String? errorMessage,
    bool? isFavorite,
  }) {
    return WeatherState(
      status: status ?? this.status,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      weatherData: weatherData ?? this.weatherData,
      errorMessage: errorMessage,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
