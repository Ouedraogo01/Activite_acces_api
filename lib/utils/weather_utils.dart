import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  WeatherUtils._();

  static List<Color> getGradientColors(String iconCode) {
    if (iconCode.endsWith('n')) return const [Color(0xFF0B1026), Color(0xFF1F2A55)];
    final colors = switch (iconCode.substring(0, 2)) {
      '01' || '02' => const [Color(0xFF2F6FC4), Color(0xFF64A8EE)],
      '03' || '04' || '50' => const [Color(0xFF52667A), Color(0xFF8A9BAC)],
      '09' || '10' || '11' => const [Color(0xFF1C3458), Color(0xFF3E5F8A)],
      '13' => const [Color(0xFF5D7E9E), Color(0xFF9DBBD3)],
      _ => const [Color(0xFF2F6FC4), Color(0xFF64A8EE)],
    };
    return colors;
  }

  static String getWeatherEmoji(String iconCode) => switch (iconCode.substring(0, 2)) {
        '01' => iconCode.endsWith('n') ? '🌙' : '☀️',
        '02' => '⛅',
        '03' || '04' => '☁️',
        '09' => '🌧️',
        '10' => '🌦️',
        '11' => '⛈️',
        '13' => '❄️',
        '50' => '🌫️',
        _ => '🌍',
      };

  static String formatTemp(double temp) => '${temp.round()}°C';
  static String formatTime(DateTime dt) => DateFormat('HH:mm').format(dt);
  static String formatDate(DateTime dt) =>
      capitalize(DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(dt));
  static String capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  static String windDirection(int deg) =>
      const ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'][((deg + 22.5) ~/ 45) % 8];
}
