enum TemperatureUnit { celsius, fahrenheit }

enum WindSpeedUnit { kmh, mph }

/// Temperature and wind speed converter utility
class UnitConverter {
  UnitConverter._();

  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }

  static double fahrenheitToCelsius(double fahrenheit) {
    return (fahrenheit - 32) * 5 / 9;
  }

  static String formatTemperature(double tempC, TemperatureUnit unit) {
    if (unit == TemperatureUnit.fahrenheit) {
      final f = celsiusToFahrenheit(tempC);
      return '${f.round()}°';
    }
    return '${tempC.round()}°';
  }

  static double kmhToMph(double kmh) {
    return kmh * 0.621371;
  }

  static String formatWindSpeed(double speedKmh, WindSpeedUnit unit) {
    if (unit == WindSpeedUnit.mph) {
      final mph = kmhToMph(speedKmh);
      return '${mph.toStringAsFixed(1)} mph';
    }
    return '${speedKmh.toStringAsFixed(1)} km/h';
  }
}
