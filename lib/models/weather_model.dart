class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final int pressure;
  final double windSpeed;
  final int windDegree;
  final String description;
  final String mainCondition;
  final String iconCode;
  final int visibility;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime updatedAt;
  final Duration timezoneOffset;

  const WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDegree,
    required this.description,
    required this.mainCondition,
    required this.iconCode,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.updatedAt,
    required this.timezoneOffset,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = _requiredMap(json, 'main');
    final wind = _requiredMap(json, 'wind');
    final sys = _requiredMap(json, 'sys');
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
      country: _requiredString(sys, 'country'),
      temperature: _requiredNumber(main, 'temp').toDouble(),
      feelsLike: _requiredNumber(main, 'feels_like').toDouble(),
      tempMin: _requiredNumber(main, 'temp_min').toDouble(),
      tempMax: _requiredNumber(main, 'temp_max').toDouble(),
      humidity: _requiredNumber(main, 'humidity').toInt(),
      pressure: _requiredNumber(main, 'pressure').toInt(),
      windSpeed: _requiredNumber(wind, 'speed').toDouble(),
      windDegree: _requiredNumber(wind, 'deg').toInt(),
      description: _requiredString(weather, 'description'),
      mainCondition: _requiredString(weather, 'main'),
      iconCode: _requiredString(weather, 'icon'),
      visibility: _requiredNumber(json, 'visibility').toInt(),
      sunrise: _timestamp(sys, 'sunrise'),
      sunset: _timestamp(sys, 'sunset'),
      updatedAt: _timestamp(json, 'dt'),
      timezoneOffset: Duration(
        seconds: _requiredNumber(json, 'timezone').toInt(),
      ),
    );
  }

  static Map<String, dynamic> _requiredMap(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value is! Map<String, dynamic>) {
      throw FormatException('Donnée manquante ou invalide : $key');
    }
    return value;
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Texte manquant ou invalide : $key');
    }
    return value;
  }

  static num _requiredNumber(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num || !value.isFinite) {
      throw FormatException('Valeur numérique invalide : $key');
    }
    return value;
  }

  static DateTime _timestamp(Map<String, dynamic> json, String key) =>
      DateTime.fromMillisecondsSinceEpoch(
        _requiredNumber(json, key).toInt() * 1000,
        isUtc: true,
      );

  String get icon => iconCode;

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';
}
