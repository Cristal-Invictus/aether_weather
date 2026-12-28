import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:aether_weather/services/weather_service.dart';

void main() {
  group('WeatherService', () {
    final validResponse = {
      'name': 'Cotonou',
      'main': {
        'temp': 30.5,
        'feels_like': 34.2,
        'temp_min': 28.0,
        'temp_max': 32.0,
        'humidity': 75,
        'pressure': 1010,
      },
      'weather': [
        {
          'description': 'partiellement nuageux',
          'main': 'Clouds',
          'icon': '03d',
        },
      ],
      'wind': {'speed': 5.4},
    };

    WeatherService createService(http.Client client) {
      return WeatherService(client: client, apiKey: 'test_api_key');
    }

    test('récupère correctement la météo avec une réponse 200', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['appid'], 'test_api_key');
        expect(request.url.queryParameters['units'], 'metric');
        expect(request.url.queryParameters['lang'], 'fr');
        expect(request.url.queryParameters['q'], 'Cotonou');

        return http.Response(jsonEncode(validResponse), 200);
      });

      final service = createService(client);

      try {
        final weather = await service.getWeatherByCity('Cotonou');

        expect(weather.cityName, 'Cotonou');
        expect(weather.temperature, 30.5);
        expect(weather.humidity, 75);
        expect(weather.description, 'partiellement nuageux');
      } finally {
        service.dispose();
      }
    });

    test('recherche météo par coordonnées GPS', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['lat'], '6.37');
        expect(request.url.queryParameters['lon'], '2.39');

        return http.Response(jsonEncode(validResponse), 200);
      });

      final service = createService(client);

      try {
        final weather = await service.getWeatherByCoordinates(
          latitude: 6.37,
          longitude: 2.39,
        );

        expect(weather.cityName, 'Cotonou');
      } finally {
        service.dispose();
      }
    });

    test('gère une erreur 401', () async {
      final service = createService(
        MockClient((request) async => http.Response('{}', 401)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(predicate((e) => e.toString().contains('Clé API invalide'))),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une erreur 404', () async {
      final service = createService(
        MockClient((request) async => http.Response('{}', 404)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('VilleInexistante'),
          throwsA(predicate((e) => e.toString().contains('Ville introuvable'))),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une erreur 429', () async {
      final service = createService(
        MockClient((request) async => http.Response('{}', 429)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(
            predicate((e) => e.toString().contains('Limite de requêtes')),
          ),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une erreur serveur 500', () async {
      final service = createService(
        MockClient((request) async => http.Response('{}', 500)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(predicate((e) => e.toString().contains('Service météo'))),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une réponse JSON invalide', () async {
      final service = createService(
        MockClient((request) async => http.Response('réponse invalide', 200)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(isA<Exception>()),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une absence de connexion Internet', () async {
      final service = createService(
        MockClient((request) async {
          throw const SocketException('Pas de connexion Internet');
        }),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(
            predicate(
              (error) => error.toString().contains(
                'Vérifiez votre connexion Internet',
              ),
            ),
          ),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère un délai de réponse dépassé', () async {
      final service = createService(
        MockClient((request) async {
          throw TimeoutException('Délai dépassé');
        }),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(
            predicate(
              (error) =>
                  error.toString().contains('Le serveur met trop de temps'),
            ),
          ),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une erreur serveur 502', () async {
      final service = createService(
        MockClient((request) async => http.Response('{}', 502)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(
            predicate((error) => error.toString().contains('Service météo')),
          ),
        );
      } finally {
        service.dispose();
      }
    });

    test('gère une erreur serveur 503', () async {
      final service = createService(
        MockClient((request) async => http.Response('{}', 503)),
      );

      try {
        await expectLater(
          service.getWeatherByCity('Cotonou'),
          throwsA(
            predicate((error) => error.toString().contains('Service météo')),
          ),
        );
      } finally {
        service.dispose();
      }
    });
  });
}
