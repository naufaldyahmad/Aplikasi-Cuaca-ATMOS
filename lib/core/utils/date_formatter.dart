import 'package:intl/intl.dart';

/// Date and time formatting helpers supporting Indonesian locale format
class DateFormatter {
  DateFormatter._();

  static String getGreeting(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour >= 4 && hour < 11) {
      return 'Selamat pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat sore';
    } else {
      return 'Selamat malam';
    }
  }

  static String formatFullDate(DateTime dateTime) {
    // e.g., Senin, 12 Oktober 2026
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final dayName = days[dateTime.weekday - 1];
    final monthName = months[dateTime.month - 1];
    return '$dayName, ${dateTime.day} $monthName';
  }

  static String formatShortDay(DateTime dateTime) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[dateTime.weekday - 1];
  }

  static String formatHour(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static String formatIsoHour(String isoTime) {
    try {
      final parsed = DateTime.parse(isoTime);
      return DateFormat('HH:mm').format(parsed);
    } catch (_) {
      return isoTime;
    }
  }
}
