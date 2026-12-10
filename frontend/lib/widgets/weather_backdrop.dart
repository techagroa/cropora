import 'package:flutter/material.dart';

import '../core/services/weather_service.dart';

class WeatherBackdrop extends StatelessWidget {
  const WeatherBackdrop({super.key, required this.type, required this.child});

  final WeatherBackdropType type;
  final Widget child;

  List<Color> get _gradientColors {
    switch (type) {
      case WeatherBackdropType.clearDay:
        return const [Color(0xFF1D70B8), Color(0xFF38A3E8), Color(0xFF7CC6FE)];
      case WeatherBackdropType.partlyCloudy:
        return const [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)];
      case WeatherBackdropType.cloudy:
        return const [Color(0xFF475569), Color(0xFF64748B), Color(0xFF94A3B8)];
      case WeatherBackdropType.rainy:
        return const [Color(0xFF1E3A5F), Color(0xFF2B5876), Color(0xFF4E6E81)];
      case WeatherBackdropType.stormy:
        return const [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF475569)];
      case WeatherBackdropType.night:
        return const [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNightOrStorm =
        type == WeatherBackdropType.night || type == WeatherBackdropType.stormy;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -28,
              right: -20,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isNightOrStorm
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.amberAccent.withValues(alpha: 0.24),
                ),
              ),
            ),
            Positioned(
              bottom: -36,
              left: 30,
              child: Container(
                width: 150,
                height: 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(80),
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      ),
    );
  }
}
