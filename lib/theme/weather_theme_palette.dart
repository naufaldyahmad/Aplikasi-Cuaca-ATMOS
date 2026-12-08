import 'package:flutter/material.dart';

/// Atmospheric weather theme palette representing the 3D claymorphic designs:
/// - Sunny / Blue Sky ( Guangzhou style in reference )
/// - Lavender / Storm / Sunset ( Shanghai style in reference )
/// - Mint / Rain / Sage ( Hong Kong style in reference )
/// - Midnight / Starry Night
class WeatherThemePalette {
  final String name;
  final List<Color> backgroundGradient;
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color cardBackground;
  final Color cardShadowColor;
  final Color textPrimaryOnCard;
  final Color textSecondaryOnCard;
  final Color pillActiveBackground;
  final Color pillInactiveBackground;
  final Color iconCircleTint;
  final Color ambientBubbleColor;

  const WeatherThemePalette({
    required this.name,
    required this.backgroundGradient,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.cardBackground,
    required this.cardShadowColor,
    required this.textPrimaryOnCard,
    required this.textSecondaryOnCard,
    required this.pillActiveBackground,
    required this.pillInactiveBackground,
    required this.iconCircleTint,
    required this.ambientBubbleColor,
  });

  /// 1. Sunny / Day / Clear Sky (Sky Blue)
  static const WeatherThemePalette sunnyBlue = WeatherThemePalette(
    name: 'Sunny Blue',
    backgroundGradient: [
      Color(0xFF50A2F5),
      Color(0xFF73B8F8),
      Color(0xFFB4DAFD),
      Color(0xFFE9F4FE),
    ],
    primaryAccent: Color(0xFF2C85F2),
    secondaryAccent: Color(0xFF67B0F8),
    cardBackground: Colors.white,
    cardShadowColor: Color(0x181A5BA8),
    textPrimaryOnCard: Color(0xFF23314A),
    textSecondaryOnCard: Color(0xFF7E8EA6),
    pillActiveBackground: Color(0xFF338DF5),
    pillInactiveBackground: Color(0xFFF1F6FB),
    iconCircleTint: Color(0xFFE5F1FD),
    ambientBubbleColor: Color(0x28FFFFFF),
  );

  /// 2. Thunderstorm / Dusk / Overcast (Lavender / Soft Purple)
  static const WeatherThemePalette lavenderStorm = WeatherThemePalette(
    name: 'Lavender Storm',
    backgroundGradient: [
      Color(0xFF8886F6),
      Color(0xFFA5A4FA),
      Color(0xFFCECDF9),
      Color(0xFFF1F0FD),
    ],
    primaryAccent: Color(0xFF7370F5),
    secondaryAccent: Color(0xFF9998F8),
    cardBackground: Colors.white,
    cardShadowColor: Color(0x18372C9E),
    textPrimaryOnCard: Color(0xFF2A284D),
    textSecondaryOnCard: Color(0xFF8380A5),
    pillActiveBackground: Color(0xFF7370F5),
    pillInactiveBackground: Color(0xFFF4F3FD),
    iconCircleTint: Color(0xFFEDEAFE),
    ambientBubbleColor: Color(0x28FFFFFF),
  );

  /// 3. Rainy / Shower / Drizzle (Mint / Sage Green)
  static const WeatherThemePalette mintRain = WeatherThemePalette(
    name: 'Mint Rain',
    backgroundGradient: [
      Color(0xFF4DB69A),
      Color(0xFF71C9B3),
      Color(0xFFAEE2D4),
      Color(0xFFE4F7F1),
    ],
    primaryAccent: Color(0xFF33A889),
    secondaryAccent: Color(0xFF67CBB3),
    cardBackground: Colors.white,
    cardShadowColor: Color(0x18146750),
    textPrimaryOnCard: Color(0xFF1E3C34),
    textSecondaryOnCard: Color(0xFF739B90),
    pillActiveBackground: Color(0xFF3AA88B),
    pillInactiveBackground: Color(0xFFEEF9F5),
    iconCircleTint: Color(0xFFE2F6F0),
    ambientBubbleColor: Color(0x28FFFFFF),
  );

  /// 4. Night / Clear Starry Sky (Deep Indigo)
  static const WeatherThemePalette nightStarry = WeatherThemePalette(
    name: 'Night Starry',
    backgroundGradient: [
      Color(0xFF21284E),
      Color(0xFF303A6A),
      Color(0xFF4A558E),
      Color(0xFF828FBA),
    ],
    primaryAccent: Color(0xFF7C8CF7),
    secondaryAccent: Color(0xFF9CA9FB),
    cardBackground: Colors.white,
    cardShadowColor: Color(0x200D122B),
    textPrimaryOnCard: Color(0xFF1F253F),
    textSecondaryOnCard: Color(0xFF78819D),
    pillActiveBackground: Color(0xFF5564B8),
    pillInactiveBackground: Color(0xFFEDEFF8),
    iconCircleTint: Color(0xFFE6EAFB),
    ambientBubbleColor: Color(0x20FFFFFF),
  );

  /// Determine the appropriate theme based on weather WMO code & day/night
  static WeatherThemePalette fromWeatherCode(int code, {bool isDay = true}) {
    if (!isDay && (code == 0 || code == 1)) {
      return nightStarry;
    }

    // Thunderstorm codes (95, 96, 99)
    if (code >= 95) {
      return lavenderStorm;
    }

    // Rain / Drizzle / Snow codes (51-82)
    if (code >= 51 && code <= 82) {
      return mintRain;
    }

    // Fog / Overcast (3, 45, 48)
    if (code == 3 || code == 45 || code == 48) {
      return lavenderStorm;
    }

    // Clear / Mostly Clear / Partly Cloudy (0, 1, 2)
    return sunnyBlue;
  }
}
