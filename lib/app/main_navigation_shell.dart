import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/weather_theme_palette.dart';
import '../features/weather/presentation/providers/weather_provider.dart';
import '../features/weather/presentation/screens/forecast_analytics_screen.dart';
import '../features/weather/presentation/screens/home_screen.dart';
import '../features/weather/presentation/screens/location_search_screen.dart';
import '../features/weather/presentation/screens/saved_locations_screen.dart';
import '../features/weather/presentation/widgets/clay_navigation_menu.dart';

/// Root navigation shell with full-screen gradient background shared across all tabs.
/// The gradient dynamically changes based on weather conditions, ensuring all tabs
/// visually match the home screen's claymorphic aesthetic.
class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell({super.key});

  @override
  ConsumerState<MainNavigationShell> createState() =>
      _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(weatherNotifierProvider.notifier).loadWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    final weatherState = ref.watch(weatherNotifierProvider);
    final currentCode = weatherState.weatherData?.current.weatherCode ?? 0;
    final isDay = weatherState.weatherData?.current.isDay ?? true;
    final palette =
        WeatherThemePalette.fromWeatherCode(currentCode, isDay: isDay);


    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: palette.backgroundGradient,
            stops: const [0.0, 0.35, 0.70, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Ambient clay bubbles — shared across all tabs
            _buildAmbientBubbles(palette),


            // Full-height column with safe area + shared top bar + content + nav
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // ── Shared Top Bar (identical across all tabs) ──
                  _buildSharedTopBar(context, ref, weatherState, palette),

                  // ── Main Content (tab screens) ──
                  Expanded(
                    child: IndexedStack(
                      index: _currentIndex,
                      children: const [
                        HomeScreen(),
                        ForecastAnalyticsScreen(),
                        SavedLocationsScreen(),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Floating Bottom Navigation Bar ──
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomNavBar(palette),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Shared Top Bar (mirrors ClayCurrentWeatherHero's top row)
  // ─────────────────────────────────────────────
  Widget _buildSharedTopBar(
    BuildContext context,
    WidgetRef ref,
    dynamic weatherState,
    WeatherThemePalette palette,
  ) {
    final locationName = weatherState.selectedLocation.name;
    final isFavorite = weatherState.isFavorite;

    // Only show the top bar for sub-tabs (Prakiraan & Tersimpan)
    // The HomeScreen draws its own top-bar inside ClayCurrentWeatherHero
    // — so we return empty for tab 0
    if (_currentIndex == 0) return const SizedBox.shrink();

    final tabTitle = _currentIndex == 1 ? 'Analitik & Prakiraan' : 'Lokasi Tersimpan';

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              // ── Location pill (same as home) ──
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const LocationSearchScreen()),
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Favorite star
                      GestureDetector(
                        onTap: () {
                          ref
                              .read(weatherNotifierProvider.notifier)
                              .toggleFavorite();
                        },
                        child: Icon(
                          isFavorite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: isFavorite
                              ? const Color(0xFFFFD54F)
                              : Colors.white.withValues(alpha: 0.85),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              locationName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.1,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              tabTitle,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.75),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withValues(alpha: 0.7),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Hamburger menu button ──
              GestureDetector(
                onTap: () {
                  ClayNavigationMenu.show(context, palette, () {
                    ref
                        .read(weatherNotifierProvider.notifier)
                        .loadWeather(forceRefresh: true);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.menu_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Ambient background circles
  // ─────────────────────────────────────────────
  Widget _buildAmbientBubbles(WeatherThemePalette palette) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -60,
              left: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.ambientBubbleColor,
                ),
              ),
            ),
            Positioned(
              bottom: 80,
              right: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.ambientBubbleColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Floating Bottom Navigation Bar
  // ─────────────────────────────────────────────
  Widget _buildBottomNavBar(WeatherThemePalette palette) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadowColor,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(
                    index: 0,
                    icon: Icons.wb_sunny_outlined,
                    activeIcon: Icons.wb_sunny_rounded,
                    label: 'Cuaca',
                    palette: palette,
                  ),
                  _buildNavItem(
                    index: 1,
                    icon: Icons.insights_outlined,
                    activeIcon: Icons.insights_rounded,
                    label: 'Prakiraan',
                    palette: palette,
                  ),
                  _buildNavItem(
                    index: 2,
                    icon: Icons.bookmarks_outlined,
                    activeIcon: Icons.bookmarks_rounded,
                    label: 'Tersimpan',
                    palette: palette,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required WeatherThemePalette palette,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _currentIndex = index;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? palette.pillActiveBackground
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? activeIcon : icon,
                    color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                    size: 20,
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
