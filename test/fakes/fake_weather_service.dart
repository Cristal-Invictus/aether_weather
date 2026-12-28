import 'package:aether_weather/models/weather_model.dart';
import 'package:aether_weather/services/weather_service.dart';

class FakeWeatherService extends WeatherService {
  final WeatherModel? weather;
  final Exception? error;
  final Future<WeatherModel> Function(String city)? onCity;
  final List<String> requestedCities = [];

  FakeWeatherService({this.weather, this.error, this.onCity});

  @override
  Future<WeatherModel> getWeatherByCity(String city) async {
    requestedCities.add(city);
    final handler = onCity;
    return handler == null ? _result() : handler(city);
  }

  @override
  Future<WeatherModel> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async => _result();

  WeatherModel _result() {
    if (error != null) throw error!;
    return weather ??
        (throw const WeatherException('Météo simulée indisponible.'));
  }
}
