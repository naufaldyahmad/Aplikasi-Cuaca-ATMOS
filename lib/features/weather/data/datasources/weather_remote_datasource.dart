import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../domain/entities/weather_data.dart';
import '../../domain/entities/weather_location.dart';
import '../models/current_weather_model.dart';
import '../models/daily_forecast_model.dart';
import '../models/hourly_forecast_model.dart';
import '../models/weather_location_model.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherData> fetchWeather({
    required WeatherLocation location,
    CancelToken? cancelToken,
  });

  Future<List<WeatherLocation>> searchLocations({
    required String query,
    CancelToken? cancelToken,
  });
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final DioClient client;

  WeatherRemoteDataSourceImpl({required this.client});

  @override
  Future<WeatherData> fetchWeather({
    required WeatherLocation location,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await client.dio.get(
        '${ApiConstants.weatherBaseUrl}${ApiConstants.forecastEndpoint}',
        queryParameters: {
          'latitude': location.latitude,
          'longitude': location.longitude,
          'current': [
            'temperature_2m',
            'relative_humidity_2m',
            'apparent_temperature',
            'is_day',
            'precipitation',
            'rain',
            'weather_code',
            'cloud_cover',
            'wind_speed_10m',
            'wind_direction_10m',
          ].join(','),
          'hourly': [
            'temperature_2m',
            'relative_humidity_2m',
            'precipitation_probability',
            'precipitation',
            'weather_code',
            'apparent_temperature',
            'wind_speed_10m',
            'uv_index',
          ].join(','),
          'daily': [
            'weather_code',
            'temperature_2m_max',
            'temperature_2m_min',
            'sunrise',
            'sunset',
            'precipitation_probability_max',
            'precipitation_sum',
            'uv_index_max',
          ].join(','),
          'timezone': 'auto',
          'forecast_days': 7,
        },
        cancelToken: cancelToken,
      );

      final data = response.data as Map<String, dynamic>;
      final currentMap = (data['current'] as Map<String, dynamic>?) ?? {};
      final hourlyMap = (data['hourly'] as Map<String, dynamic>?) ?? {};
      final dailyMap = (data['daily'] as Map<String, dynamic>?) ?? {};

      final current = CurrentWeatherModel.fromOpenMeteoJson(currentMap);
      final hourly = HourlyForecastModel.fromOpenMeteoJson(hourlyMap);
      final daily = DailyForecastModel.fromOpenMeteoJson(dailyMap);

      return WeatherData(
        location: location,
        current: current,
        hourly: hourly,
        daily: daily,
        updatedAt: DateTime.now(),
        isFromCache: false,
      );
    } on DioException catch (e) {
      throw NetworkExceptionMapper.map(e);
    } catch (e) {
      throw NetworkExceptionMapper.map(
        DioException(
          requestOptions: RequestOptions(path: ApiConstants.forecastEndpoint),
          error: e.toString(),
        ),
      );
    }
  }

  @override
  Future<List<WeatherLocation>> searchLocations({
    required String query,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await client.dio.get(
        '${ApiConstants.geocodingBaseUrl}${ApiConstants.searchEndpoint}',
        queryParameters: {
          'name': query,
          'count': 10,
          'language': 'id',
          'format': 'json',
        },
        cancelToken: cancelToken,
      );

      final data = response.data as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>?;
      if (results == null || results.isEmpty) {
        return [];
      }

      return results
          .map((item) => WeatherLocationModel.fromGeocodingJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw NetworkExceptionMapper.map(e);
    } catch (e) {
      return [];
    }
  }
}
