import 'package:flutter/material.dart';

enum InsightType { warning, recommendation, info }

/// Domain Entity for Smart Weather Insights
class WeatherInsight {
  final String title;
  final String message;
  final IconData icon;
  final InsightType type;

  const WeatherInsight({
    required this.title,
    required this.message,
    required this.icon,
    required this.type,
  });
}
