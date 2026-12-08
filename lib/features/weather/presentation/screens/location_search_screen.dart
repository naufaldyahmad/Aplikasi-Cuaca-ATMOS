import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../domain/entities/weather_location.dart';
import '../providers/weather_provider.dart';

/// Location search screen with 400ms debounced search, GPS device location trigger,
/// and clear empty/loading/error state management.
class LocationSearchScreen extends ConsumerStatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  ConsumerState<LocationSearchScreen> createState() => _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  late final TextEditingController _searchController;
  Timer? _debounceTimer;
  bool _isLoading = false;
  String? _error;
  List<WeatherLocation> _results = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _results = [];
          _isLoading = false;
          _error = null;
        });
      }
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _executeSearch(query);
    });
  }

  Future<void> _executeSearch(String query) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repository = ref.read(weatherRepositoryProvider);
      final searchResults = await repository.searchLocations(query);

      if (!mounted) return;
      setState(() {
        _results = searchResults;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Gagal mencari lokasi: $e';
      });
    }
  }

  void _selectLocation(WeatherLocation location) {
    ref.read(weatherNotifierProvider.notifier).loadWeather(
          location: location,
          forceRefresh: true,
        );
    Navigator.of(context).pop();
  }

  Future<void> _handleUseCurrentLocation() async {
    Navigator.of(context).pop();
    await ref.read(weatherNotifierProvider.notifier).useDeviceLocation();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText;
    final secondaryTextColor = isDark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText;
    final surfaceColor = isDark ? AppColors.darkPrimarySurface : AppColors.lightPrimarySurface;
    final elevatedColor = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pilih Lokasi',
          style: AppTypography.sectionHeading(primaryTextColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search text field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: elevatedColor, width: 1),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  autofocus: true,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 15,
                    color: primaryTextColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari kota (cth: Makassar, Jakarta, Tokyo)',
                    hintStyle: AppTypography.body(secondaryTextColor),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.accent, size: 22),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            // Use GPS Location action button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: InkWell(
                onTap: _handleUseCurrentLocation,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.my_location_rounded, color: AppColors.accent, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Gunakan Lokasi Saat Ini (GPS)',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Results List / Loading / Empty
            Expanded(
              child: _buildBody(surfaceColor, elevatedColor, primaryTextColor, secondaryTextColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    Color surfaceColor,
    Color elevatedColor,
    Color primaryTextColor,
    Color secondaryTextColor,
  ) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }

    if (_error != null) {
      return ErrorStateWidget(
        message: _error!,
        onRetry: () => _executeSearch(_searchController.text),
      );
    }

    if (_searchController.text.isNotEmpty && _results.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.location_off_rounded,
        title: 'Kota Tidak Ditemukan',
        description: 'Coba periksa ejaan nama kota atau gunakan nama kota lain.',
      );
    }

    if (_searchController.text.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.travel_explore_rounded,
        title: 'Cari Kota Dunia & Indonesia',
        description: 'Ketik nama kota untuk melihat prakiraan cuaca akurat.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: _results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _results[index];

        return Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: elevatedColor, width: 1),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: elevatedColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.location_city_rounded, size: 20, color: AppColors.accent),
            ),
            title: Text(
              item.name,
              style: AppTypography.cardHeading(primaryTextColor),
            ),
            subtitle: Text(
              [item.admin1, item.country].where((s) => s.isNotEmpty).join(', '),
              style: AppTypography.caption(secondaryTextColor),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.darkMutedText),
            onTap: () => _selectLocation(item),
          ),
        );
      },
    );
  }
}
