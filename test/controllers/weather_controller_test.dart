import 'dart:async';

import 'package:aether_weather/controllers/weather_controller.dart';
import 'package:aether_weather/models/weather_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_weather_service.dart';
import '../fakes/weather_fixture.dart';

void main() {
  test(
    'notifie les états et évite de lancer deux requêtes à la fois',
    () async {
      final response = Completer<WeatherModel>();
      final service = FakeWeatherService(onCity: (_) => response.future);
      final controller = WeatherController(weatherService: service);
      addTearDown(service.dispose);
      addTearDown(controller.dispose);
      final observed = <WeatherStatus>[];
      controller.addListener(() => observed.add(controller.status));

      expect(controller.status, WeatherStatus.initial);
      final firstSearch = controller.fetchWeather('  Cotonou  ');
      await controller.fetchWeather('Paris');
      expect(service.requestedCities, ['Cotonou']);
      response.complete(testWeather);
      await firstSearch;

      expect(observed, [WeatherStatus.loading, WeatherStatus.success]);
      expect(controller.weather, testWeather);
    },
  );

  test('garde cinq villes distinctes et remonte la plus récente', () async {
    final service = FakeWeatherService(weather: testWeather);
    final controller = WeatherController(weatherService: service);
    addTearDown(service.dispose);
    addTearDown(controller.dispose);

    for (final city in [
      'Cotonou',
      'Paris',
      'Lomé',
      'Porto-Novo',
      'Dakar',
      'Lyon',
      'PARIS',
    ]) {
      await controller.fetchWeather(city);
    }
    expect(controller.searchHistory, [
      'PARIS',
      'Lyon',
      'Dakar',
      'Porto-Novo',
      'Lomé',
    ]);
    expect(() => controller.searchHistory.clear(), throwsUnsupportedError);
  });

  test('ignore le résultat après la fermeture du contrôleur', () async {
    final response = Completer<WeatherModel>();
    final service = FakeWeatherService(onCity: (_) => response.future);
    final controller = WeatherController(weatherService: service);
    addTearDown(service.dispose);

    final search = controller.fetchWeather('Cotonou');
    controller.dispose();
    response.complete(testWeather);
    await search;
  });
}
