import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/clay_current_weather_hero.dart';
import '../widgets/clay_daily_forecast_pills.dart';
import '../widgets/clay_detail_cards.dart';
import '../widgets/clay_hourly_forecast_card.dart';
import '../widgets/clay_navigation_menu.dart';
import '../widgets/clay_quick_metrics_card.dart';
import '../widgets/daily_detail_modal.dart';
import '../widgets/weather_insight_card.dart';
import 'location_search_screen.dart';

/// Screen 1: Home Weather Dashboard — transparent scaffold, gradient background
/// is provided by the parent MainNavigationShell.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherNotifierProvider);
    final settingsState = ref.watch(settingsProvider);

    final currentCode = weatherState.weatherData?.current.weatherCode ?? 0;
    final isDay = weatherState.weatherData?.current.isDay ?? true;
    final palette = WeatherThemePalette.fromWeatherCode(currentCode, isDay: isDay);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: RefreshIndicator(
            color: palette.primaryAccent,
            backgroundColor: Colors.white,
            onRefresh: () async {
              await ref.read(weatherNotifierProvider.notifier).loadWeather(forceRefresh: true);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (weatherState.isLoading && !weatherState.hasData)
                  _buildLoadingSkeleton(palette)
                else if (weatherState.isError && !weatherState.hasData)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorStateWidget(
                      message: weatherState.errorMessage ?? 'Gagal memuat cuaca.',
                      onRetry: () {
                        ref.read(weatherNotifierProvider.notifier).loadWeather(forceRefresh: true);
                      },
                    ),
                  )
                else if (weatherState.weatherData != null)
                  ..._buildWeatherContent(context, ref, weatherState, settingsState, palette),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(WeatherThemePalette palette) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          const Center(child: LoadingSkeleton(width: 140, height: 24, borderRadius: 12)),
          const SizedBox(height: 24),
          const Center(child: LoadingSkeleton(width: 180, height: 180, borderRadius: 90)),
          const SizedBox(height: 20),
          const Center(child: LoadingSkeleton(width: 120, height: 60, borderRadius: 16)),
          const SizedBox(height: 32),
          const LoadingSkeleton(width: double.infinity, height: 74, borderRadius: 24),
          const SizedBox(height: 16),
          const LoadingSkeleton(width: double.infinity, height: 110, borderRadius: 24),
          const SizedBox(height: 16),
          const LoadingSkeleton(width: double.infinity, height: 130, borderRadius: 24),
        ]),
      ),
    );
  }

  List<Widget> _buildWeatherContent(
    BuildContext context,
    WidgetRef ref,
    weatherState,
    settingsState,
    WeatherThemePalette palette,
  ) {
    final data = weatherState.weatherData!;
    final todayDaily = data.daily.isNotEmpty ? data.daily.first : null;
    final insightsUseCase = ref.read(weatherInsightsUseCaseProvider);
    final insights = insightsUseCase.execute(
      current: data.current,
      nextHours: data.hourly,
    );

    return [
      // 1. Hero Section — includes its own top bar (star + location + menu)
      SliverToBoxAdapter(
        child: ClayCurrentWeatherHero(
          location: weatherState.selectedLocation,
          current: data.current,
          todayForecast: todayDaily,
          unit: settingsState.temperatureUnit,
          isFromCache: data.isFromCache,
          isFavorite: weatherState.isFavorite,
          onFavoriteTap: () {
            ref.read(weatherNotifierProvider.notifier).toggleFavorite();
          },
          onMenuTap: () {
            ClayNavigationMenu.show(context, palette, () {
              ref.read(weatherNotifierProvider.notifier).loadWeather(forceRefresh: true);
            });
          },
          onLocationTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LocationSearchScreen()),
            );
          },
        ),
      ),

      // 2. Quick Metrics Pill Card
      SliverToBoxAdapter(
        child: ClayQuickMetricsCard(
          current: data.current,
          todayDaily: todayDaily,
          windUnit: settingsState.windSpeedUnit,
          palette: palette,
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 14)),

      // 3. Dual Detail Cards
      SliverToBoxAdapter(
        child: ClayDetailCards(
          current: data.current,
          todayDaily: todayDaily,
          palette: palette,
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 14)),

      // 4. 5-Day Forecast Pills
      SliverToBoxAdapter(
        child: ClayDailyForecastPills(
          dailyList: data.daily,
          palette: palette,
          onDayTap: (day) => DailyDetailModal.show(context, day, settingsState.temperatureUnit),
        ),
      ),

      const SliverToBoxAdapter(child: SizedBox(height: 14)),

      // 5. Hourly Forecast Bar Timeline
      SliverToBoxAdapter(
        child: ClayHourlyForecastCard(
          hourlyList: data.hourly,
          unit: settingsState.temperatureUnit,
          palette: palette,
        ),
      ),

      // 6. Smart Insights Card
      if (insights.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SizedBox(height: 14)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: WeatherInsightCard(insights: insights),
          ),
        ),
      ],

      const SliverToBoxAdapter(child: SizedBox(height: 100)),
    ];}
}
