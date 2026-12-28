import 'package:flutter/foundation.dart';

import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherController extends ChangeNotifier {
  final WeatherService _weatherService;
  final LocationService _locationService;
  final bool _ownsWeatherService;
  final List<String> _searchHistory = [];

  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String? _errorMessage;
  Future<void> Function()? _lastSearch;
  bool _disposed = false;

  WeatherController({
    WeatherService? weatherService,
    LocationService? locationService,
  }) : _weatherService = weatherService ?? WeatherService(),
       _locationService = locationService ?? LocationService(),
       _ownsWeatherService = weatherService == null;

  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String? get errorMessage => _errorMessage;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _status == WeatherStatus.success;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> fetchWeather(String input) async {
    final city = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (_disposed || isLoading || city.isEmpty) return;

    _lastSearch = () => fetchWeather(city);
    await _load(() => _weatherService.getWeatherByCity(city), city: city);
  }

  Future<void> fetchCurrentLocation() async {
    if (_disposed || isLoading) return;

    _lastSearch = fetchCurrentLocation;
    await _load(() async {
      final position = await _locationService.getCurrentPosition();
      if (_disposed) throw const WeatherException('Recherche interrompue.');
      return _weatherService.getWeatherByCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    });
  }

  Future<void> retry() async {
    await _lastSearch?.call();
  }

  Future<void> _load(
    Future<WeatherModel> Function() request, {
    String? city,
  }) async {
    _status = WeatherStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await request();
      if (_disposed) return;

      _weather = result;
      _status = WeatherStatus.success;

      if (city != null) {
        _searchHistory.removeWhere(
          (entry) => entry.toLowerCase() == city.toLowerCase(),
        );
        _searchHistory.insert(0, city);
        if (_searchHistory.length > 5) _searchHistory.removeLast();
      }
    } on Exception catch (error) {
      if (_disposed) return;
      _errorMessage = switch (error) {
        WeatherException(:final message) => message,
        _ => error.toString().replaceFirst('Exception: ', ''),
      };
      _status = WeatherStatus.error;
    }

    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_ownsWeatherService) _weatherService.dispose();
    super.dispose();
  }
}
