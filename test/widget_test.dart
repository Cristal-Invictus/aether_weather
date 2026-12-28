import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import 'package:aether_weather/models/weather_model.dart';
import 'package:aether_weather/screens/home_screen.dart';
import 'package:aether_weather/services/location_service.dart';

import 'fakes/fake_location_service.dart';
import 'fakes/fake_weather_service.dart';

void main() {
  final testWeather = WeatherModel(
    cityName: 'Cotonou',
    temperature: 30.5,
    feelsLike: 34.2,
    tempMin: 28.0,
    tempMax: 32.0,
    humidity: 75,
    pressure: 1010,
    windSpeed: 5.4,
    description: 'partiellement nuageux',
    mainCondition: 'Clouds',
    icon: '03d',
  );

  final testPosition = Position(
    longitude: 2.39,
    latitude: 6.37,
    timestamp: DateTime.now(),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  group('HomeScreen', () {
    testWidgets('affiche correctement le titre', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            locationService: FakeLocationService(position: testPosition),
            weatherService: FakeWeatherService(weather: testWeather),
          ),
        ),
      );

      expect(find.text('AETHER WEATHER'), findsOneWidget);
      expect(find.text('Votre météo, en temps réel.'), findsOneWidget);

      await tester.pumpAndSettle();
    });

    testWidgets('affiche les données météo après un chargement réussi', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            locationService: FakeLocationService(position: testPosition),
            weatherService: FakeWeatherService(weather: testWeather),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Cotonou'), findsOneWidget);
      expect(find.text('31°'), findsOneWidget);
      expect(find.text('partiellement nuageux'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('Conditions actuelles'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Powered by OpenWeather'), 300);

      expect(find.text('Powered by OpenWeather'), findsOneWidget);
    });

    testWidgets('affiche une erreur lorsque le GPS échoue', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            locationService: FakeLocationService(
              error: Exception('GPS indisponible'),
            ),
            weatherService: FakeWeatherService(weather: testWeather),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Impossible de récupérer la météo'), findsOneWidget);

      expect(find.text('GPS indisponible'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('affiche une erreur lorsque le service météo échoue', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            locationService: FakeLocationService(position: testPosition),
            weatherService: FakeWeatherService(
              error: Exception('Serveur météo indisponible'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Impossible de récupérer la météo'), findsOneWidget);

      expect(find.text('Serveur météo indisponible'), findsOneWidget);
    });

    testWidgets('permet de réessayer après une erreur GPS', (
      WidgetTester tester,
    ) async {
      final retryLocation = _RetryLocationService(testPosition);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            locationService: retryLocation,
            weatherService: FakeWeatherService(weather: testWeather),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Impossible de récupérer la météo'), findsOneWidget);

      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();

      expect(retryLocation.calls, 2);
      expect(find.text('Cotonou'), findsOneWidget);
      expect(find.text('31°'), findsOneWidget);
    });
  });
}

class _RetryLocationService extends LocationService {
  final Position position;
  int calls = 0;

  _RetryLocationService(this.position);

  @override
  Future<Position> getCurrentPosition() async {
    calls++;

    if (calls == 1) {
      throw Exception('GPS temporairement indisponible');
    }

    return position;
  }
}
