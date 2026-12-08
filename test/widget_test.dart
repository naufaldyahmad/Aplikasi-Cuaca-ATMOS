import 'package:flutter_test/flutter_test.dart';
import 'package:atmos/core/utils/unit_converter.dart';
import 'package:atmos/core/utils/weather_code_mapper.dart';
import 'package:atmos/features/weather/domain/entities/current_weather.dart';
import 'package:atmos/features/weather/domain/usecases/generate_weather_insights.dart';

void main() {
  group('UnitConverter Tests', () {
    test('celsius to fahrenheit conversion correctly calculates', () {
      expect(UnitConverter.celsiusToFahrenheit(0), 32.0);
      expect(UnitConverter.celsiusToFahrenheit(100), 212.0);
      expect(UnitConverter.celsiusToFahrenheit(25), 77.0);
    });

    test('formatTemperature returns rounded values with degree symbol', () {
      expect(UnitConverter.formatTemperature(28.4, TemperatureUnit.celsius), '28°');
      expect(UnitConverter.formatTemperature(28.4, TemperatureUnit.fahrenheit), '83°');
    });

    test('kmh to mph conversion correctly calculates', () {
      final mph = UnitConverter.kmhToMph(10);
      expect(mph, closeTo(6.21, 0.05));
    });
  });

  group('WeatherCodeMapper Tests', () {
    test('maps WMO code 0 to Cerah', () {
      final dayCondition = WeatherCodeMapper.getCondition(0, isDay: true);
      expect(dayCondition.label, 'Cerah');

      final nightCondition = WeatherCodeMapper.getCondition(0, isDay: false);
      expect(nightCondition.label, 'Cerah Berbintang');
    });

    test('maps WMO code 63 to Hujan Sedang', () {
      final condition = WeatherCodeMapper.getCondition(63);
      expect(condition.label, 'Hujan Sedang');
    });

    test('maps WMO code 95 to Badai Petir', () {
      final condition = WeatherCodeMapper.getCondition(95);
      expect(condition.label, 'Badai Petir');
    });
  });

  group('GenerateWeatherInsights UseCase Tests', () {
    final useCase = GenerateWeatherInsights();

    test('recommends umbrella when weather code is rain', () {
      final current = CurrentWeather(
        temperature: 24,
        apparentTemperature: 25,
        relativeHumidity: 90,
        isDay: true,
        precipitation: 4.5,
        rain: 4.5,
        weatherCode: 61, // rain
        cloudCover: 90,
        windSpeed: 10,
        windDirection: 180,
        time: DateTime.now(),
      );

      final insights = useCase.execute(current: current, nextHours: []);
      expect(insights.isNotEmpty, true);
      expect(insights.any((i) => i.title.contains('Hujan')), true);
    });

    test('alerts high wind when wind speed exceeds 25 km/h', () {
      final current = CurrentWeather(
        temperature: 28,
        apparentTemperature: 29,
        relativeHumidity: 65,
        isDay: true,
        precipitation: 0,
        rain: 0,
        weatherCode: 0,
        cloudCover: 10,
        windSpeed: 30.0,
        windDirection: 200,
        time: DateTime.now(),
      );

      final insights = useCase.execute(current: current, nextHours: []);
      expect(insights.any((i) => i.title.contains('Angin Cukup Kencang')), true);
    });
  });
}
