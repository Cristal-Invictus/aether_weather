import 'dart:async';

import 'package:aether_weather/controllers/weather_controller.dart';
import 'package:aether_weather/models/weather_model.dart';
import 'package:aether_weather/services/location_service.dart';
import 'package:aether_weather/services/weather_service.dart';
import 'package:aether_weather/views/weather_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'fakes/fake_location_service.dart';
import 'fakes/fake_weather_service.dart';
import 'fakes/weather_fixture.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  Future<void> showWeatherView(
    WidgetTester tester,
    WeatherService service, {
    LocationService? locationService,
  }) async {
    addTearDown(service.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WeatherController(
          weatherService: service,
          locationService: locationService,
        ),
        child: const MaterialApp(home: WeatherView()),
      ),
    );
  }

  Future<void> searchFor(WidgetTester tester, String city) async {
    await tester.enterText(find.byType(TextFormField), city);
    await tester.tap(find.text('Obtenir la météo'));
    await tester.pump();
  }

  testWidgets('invite à saisir une ville et valide le champ vide', (
    tester,
  ) async {
    final service = FakeWeatherService(weather: testWeather);
    await showWeatherView(tester, service);

    expect(find.text('Aether Weather'), findsOneWidget);
    expect(find.text('Recherchez une ville'), findsOneWidget);

    await tester.tap(find.text('Obtenir la météo'));
    await tester.pumpAndSettle();

    expect(find.text('Saisissez un nom de ville.'), findsOneWidget);
    expect(service.requestedCities, isEmpty);
  });

  testWidgets(
    'affiche le chargement, puis la météo et la ville dans l’historique',
    (tester) async {
      final response = Completer<WeatherModel>();
      final service = FakeWeatherService(onCity: (_) => response.future);
      await showWeatherView(tester, service);
      await searchFor(tester, '  Cotonou  ');

      expect(find.text('Chargement de la météo…'), findsOneWidget);
      expect(service.requestedCities, ['Cotonou']);

      response.complete(testWeather);
      await tester.pumpAndSettle();
      expect(find.text('Cotonou, BJ'), findsOneWidget);
      expect(find.text('31 °C'), findsOneWidget);
      expect(find.text('Partiellement nuageux'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Cotonou'), findsOneWidget);

      await tester.ensureVisible(find.text('Coucher du soleil'));
      await tester.pumpAndSettle();
      expect(find.text('10 km'), findsOneWidget);
      expect(find.text('Coucher du soleil'), findsOneWidget);
    },
  );

  testWidgets('affiche une erreur météo et relance la même ville', (
    tester,
  ) async {
    var attempts = 0;
    final service = FakeWeatherService(
      onCity: (_) async {
        if (attempts++ == 0) {
          throw const WeatherException('Service indisponible.');
        }
        return testWeather;
      },
    );
    await showWeatherView(tester, service);
    await searchFor(tester, 'Cotonou');
    await tester.pumpAndSettle();

    expect(find.text('Service indisponible.'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(service.requestedCities, ['Cotonou', 'Cotonou']);
    expect(find.text('Cotonou, BJ'), findsOneWidget);
  });

  testWidgets('affiche la météo de la position à la demande', (tester) async {
    final position = Position(
      longitude: 2.39,
      latitude: 6.37,
      timestamp: DateTime.utc(2026, 12, 28),
      accuracy: 5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
    await showWeatherView(
      tester,
      FakeWeatherService(weather: testWeather),
      locationService: FakeLocationService(position: position),
    );

    await tester.tap(find.byTooltip('Utiliser ma position'));
    await tester.pumpAndSettle();

    expect(find.text('Cotonou, BJ'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('affiche l’erreur de localisation', (tester) async {
    await showWeatherView(
      tester,
      FakeWeatherService(weather: testWeather),
      locationService: FakeLocationService(
        error: Exception('GPS indisponible'),
      ),
    );

    await tester.tap(find.byTooltip('Utiliser ma position'));
    await tester.pumpAndSettle();

    expect(find.text('GPS indisponible'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
