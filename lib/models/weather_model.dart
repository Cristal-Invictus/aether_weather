
class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final String description;
  final String mainCondition;
  final String icon;

  const WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.description,
    required this.mainCondition,
    required this.icon,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = _requiredMap(json, 'main');
    final wind = _requiredMap(json, 'wind');
    final weatherList = json['weather'];

    if (weatherList is! List || weatherList.isEmpty) {
      throw const FormatException(
        'Les informations météorologiques sont absentes.',
      );
    }

    final weather = weatherList.first;

    if (weather is! Map<String, dynamic>) {
      throw const FormatException(
        'Format des données météorologiques invalide.',
      );
    }

    return WeatherModel(
      cityName: _requiredString(json, 'name'),
      temperature: _requiredDouble(main, 'temp'),
      feelsLike: _requiredDouble(main, 'feels_like'),
      tempMin: _requiredDouble(main, 'temp_min'),
      tempMax: _requiredDouble(main, 'temp_max'),
      humidity: _requiredInt(main, 'humidity'),
      pressure: _requiredInt(main, 'pressure'),
      windSpeed: _requiredDouble(wind, 'speed'),
      description: _requiredString(weather, 'description'),
      mainCondition: _requiredString(weather, 'main'),
      icon: _requiredString(weather, 'icon'),
    );
  }

  static Map<String, dynamic> _requiredMap(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is! Map<String, dynamic>) {
      throw FormatException(
        'Donnée manquante ou invalide : $key',
      );
    }

    return value;
  }

  static String _requiredString(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Texte manquant ou invalide : $key',
      );
    }

    return value;
  }

  static double _requiredDouble(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is! num || !value.isFinite) {
      throw FormatException(
        'Valeur numérique invalide : $key',
      );
    }

    return value.toDouble();
  }

  static int _requiredInt(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is! num || !value.isFinite) {
      throw FormatException(
        'Valeur numérique invalide : $key',
      );
    }

    return value.toInt();
  }

  String get iconUrl =>
      'https://openweathermap.org/img/wn/$icon@2x.png';
}
