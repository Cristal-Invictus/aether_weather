import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  WeatherUtils._();

  static List<Color> getGradientColors(String iconCode) {
    if (iconCode.endsWith('n')) {
      return const [Color(0xFF101C38), Color(0xFF253D65)];
    }

    return switch (_condition(iconCode)) {
      '01' => const [Color(0xFF103E68), Color(0xFF207097)],
      '02' || '03' || '04' => const [Color(0xFF24394F), Color(0xFF48657A)],
      '09' || '10' || '11' => const [Color(0xFF132B48), Color(0xFF304C76)],
      '13' || '50' => const [Color(0xFF2D4259), Color(0xFF52747D)],
      _ => const [Color(0xFF172D48), Color(0xFF335976)],
    };
  }

  static String getWeatherEmoji(String iconCode) =>
      switch (_condition(iconCode)) {
        '01' => iconCode.endsWith('n') ? '🌙' : '☀️',
        '02' => '🌤️',
        '03' || '04' => '☁️',
        '09' || '10' => '🌧️',
        '11' => '⛈️',
        '13' => '❄️',
        '50' => '🌫️',
        _ => '🌡️',
      };

  static String formatTemp(double temp) => '${temp.round()} °C';

  static String formatTime(DateTime dt) => DateFormat.Hm('fr_FR').format(dt);

  static String formatDate(DateTime dt) =>
      DateFormat.yMMMMEEEEd('fr_FR').format(dt);

  static String capitalize(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

  static String formatWindDirection(int degrees) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return directions[(degrees / 45).round() % directions.length];
  }

  static String _condition(String iconCode) =>
      iconCode.length < 2 ? iconCode : iconCode.substring(0, 2);
}
