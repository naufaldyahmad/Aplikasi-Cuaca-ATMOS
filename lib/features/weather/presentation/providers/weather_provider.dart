import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/weather_local_datasource.dart';
import '../../data/datasources/weather_remote_datasource.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/weather_location.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../domain/usecases/generate_weather_insights.dart';
import 'weather_state.dart';

// -------------------------------------------------------------
// Core Dependency Providers
// -------------------------------------------------------------

/// sharedPreferencesProvider is overridden at app startup in main.dart.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be initialized before app startup');
});

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final weatherRemoteDataSourceProvider = Provider<WeatherRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return WeatherRemoteDataSourceImpl(client: dioClient);
});

final weatherLocalDataSourceProvider = Provider<WeatherLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return WeatherLocalDataSourceImpl(sharedPreferences: prefs);
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final remote = ref.watch(weatherRemoteDataSourceProvider);
  final local = ref.watch(weatherLocalDataSourceProvider);
  return WeatherRepositoryImpl(remoteDataSource: remote, localDataSource: local);
});

final weatherInsightsUseCaseProvider = Provider<GenerateWeatherInsights>((ref) {
  return GenerateWeatherInsights();
});
// settingsProvider is declared in settings_provider.dart

// -------------------------------------------------------------
// Weather Notifier (Notifier & NotifierProvider)
// -------------------------------------------------------------

final weatherNotifierProvider =
    NotifierProvider<WeatherNotifier, WeatherState>(WeatherNotifier.new);

class WeatherNotifier extends Notifier<WeatherState> {
  WeatherRepository get repository => ref.read(weatherRepositoryProvider);

  @override
  WeatherState build() {
    return const WeatherState(
      status: WeatherStatus.initial,
      selectedLocation: WeatherLocation(
        id: 1636722,
        name: ApiConstants.defaultCityName,
        latitude: ApiConstants.defaultLatitude,
        longitude: ApiConstants.defaultLongitude,
        country: ApiConstants.defaultCountry,
        admin1: ApiConstants.defaultAdmin,
      ),
    );
  }

  Future<void> loadWeather({
    WeatherLocation? location,
    bool forceRefresh = false,
  }) async {
    final targetLocation = location ?? state.selectedLocation;

    if (forceRefresh && state.weatherData != null) {
      state = state.copyWith(status: WeatherStatus.refreshing);
    } else {
      state = state.copyWith(
        status: WeatherStatus.loading,
        selectedLocation: targetLocation,
      );
    }

    try {
      final isFav = await repository.isLocationFavorite(targetLocation);
      final weatherData = await repository.getWeatherData(
        location: targetLocation,
        forceRefresh: forceRefresh,
      );

      state = state.copyWith(
        status: WeatherStatus.success,
        selectedLocation: targetLocation,
        weatherData: weatherData,
        errorMessage: null,
        isFavorite: isFav,
      );
    } catch (e) {
      state = state.copyWith(
        status: WeatherStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> toggleFavorite() async {
    final isFav = state.isFavorite;
    if (isFav) {
      await repository.removeFavoriteLocation(state.selectedLocation);
      state = state.copyWith(isFavorite: false);
    } else {
      await repository.addFavoriteLocation(state.selectedLocation);
      state = state.copyWith(isFavorite: true);
    }
  }

  Future<void> useDeviceLocation() async {
    state = state.copyWith(status: WeatherStatus.loading);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(
          status: WeatherStatus.error,
          errorMessage: 'Layanan GPS/Lokasi perangkat nonaktif. Aktifkan GPS Anda.',
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state = state.copyWith(
            status: WeatherStatus.error,
            errorMessage: 'Izin lokasi ditolak oleh pengguna.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          status: WeatherStatus.error,
          errorMessage: 'Izin lokasi ditolak secara permanen di pengaturan sistem.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
      );

      final currentLocation = WeatherLocation(
        id: DateTime.now().millisecondsSinceEpoch,
        name: 'Lokasi Anda',
        latitude: position.latitude,
        longitude: position.longitude,
        country: 'GPS Device',
        isCurrentLocation: true,
      );

      await loadWeather(location: currentLocation, forceRefresh: true);
    } catch (e) {
      state = state.copyWith(
        status: WeatherStatus.error,
        errorMessage: 'Gagal mendapatkan koordinat perangkat: ${e.toString()}',
      );
    }
  }
}

// -------------------------------------------------------------
// Favorites Notifier (Notifier & NotifierProvider)
// -------------------------------------------------------------

final favoritesNotifierProvider =
    NotifierProvider<FavoritesNotifier, List<WeatherLocation>>(FavoritesNotifier.new);

class FavoritesNotifier extends Notifier<List<WeatherLocation>> {
  WeatherRepository get repository => ref.read(weatherRepositoryProvider);

  @override
  List<WeatherLocation> build() {
    // Initial fetch of favorites
    loadFavorites();
    return [];
  }

  Future<void> loadFavorites() async {
    final list = await repository.getFavoriteLocations();
    state = list;
  }

  Future<void> removeFavorite(WeatherLocation location) async {
    await repository.removeFavoriteLocation(location);
    state = state.where((item) =>
        (item.latitude - location.latitude).abs() >= 0.01 ||
        (item.longitude - location.longitude).abs() >= 0.01).toList();
  }
}
