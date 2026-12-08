import 'package:flutter/material.dart';
import '../../../../theme/weather_theme_palette.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../screens/forecast_analytics_screen.dart';
import '../screens/location_search_screen.dart';
import '../screens/saved_locations_screen.dart';

/// Modal bottom sheet menu opened by the hamburger button in top right
class ClayNavigationMenu extends StatelessWidget {
  final WeatherThemePalette palette;
  final VoidCallback onRefresh;

  const ClayNavigationMenu({
    super.key,
    required this.palette,
    required this.onRefresh,
  });

  static void show(BuildContext context, WeatherThemePalette palette, VoidCallback onRefresh) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ClayNavigationMenu(palette: palette, onRefresh: onRefresh),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag indicator handle
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDEE5EE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: palette.iconCircleTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.wb_sunny_rounded, color: palette.primaryAccent, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Menu ATMOS Cuaca',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 1. Search Location
            _buildMenuItem(
              context,
              icon: Icons.search_rounded,
              title: 'Cari & Pilih Kota',
              subtitle: 'Temukan cuaca kota di seluruh dunia',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LocationSearchScreen()),
                );
              },
            ),

            // 2. Saved Locations
            _buildMenuItem(
              context,
              icon: Icons.bookmark_outline_rounded,
              title: 'Kota Tersimpan',
              subtitle: 'Akses cepat kota favorit Anda',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SavedLocationsScreen()),
                );
              },
            ),

            // 3. Analytics & Charts
            _buildMenuItem(
              context,
              icon: Icons.insights_rounded,
              title: 'Analitik & Grafik Tren',
              subtitle: 'Grafik suhu dan peluang curah hujan',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ForecastAnalyticsScreen()),
                );
              },
            ),

            // 4. Settings
            _buildMenuItem(
              context,
              icon: Icons.settings_outlined,
              title: 'Pengaturan',
              subtitle: 'Ubah satuan °C/°F, km/h, dan preferensi tema',
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),

            // 5. Refresh
            _buildMenuItem(
              context,
              icon: Icons.refresh_rounded,
              title: 'Perbarui Data Cuaca',
              subtitle: 'Ambil pembaruan kondisi langsung dari satelit',
              onTap: () {
                Navigator.of(context).pop();
                onRefresh();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: palette.iconCircleTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: palette.primaryAccent, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF94A3B8)),
            ],
          ),
        ),
      ),
    );
  }
}
