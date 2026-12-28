import 'package:flutter_test/flutter_test.dart';
import 'package:aether_weather/models/weather_model.dart';

import '../fakes/weather_fixture.dart';

void main() {
  group('WeatherModel', () {
    final validJson = weatherJson;

    test('convertit correctement les données JSON', () {
      final weather = WeatherModel.fromJson(validJson);

      expect(weather.cityName, 'Cotonou');
      expect(weather.temperature, 30.5);
      expect(weather.feelsLike, 34.2);
      expect(weather.tempMin, 28.0);
      expect(weather.tempMax, 32.0);
      expect(weather.humidity, 75);
      expect(weather.pressure, 1010);
      expect(weather.windSpeed, 5.4);
      expect(weather.description, 'partiellement nuageux');
      expect(weather.mainCondition, 'Clouds');
      expect(weather.iconCode, '03d');
      expect(weather.country, 'BJ');
      expect(weather.visibility, 10000);
      expect(weather.windDegree, 225);
      expect(
        weather.sunrise,
        DateTime.fromMillisecondsSinceEpoch(1798431000000, isUtc: true),
      );
      expect(
        weather.sunset,
        DateTime.fromMillisecondsSinceEpoch(1798473600000, isUtc: true),
      );
      expect(
        weather.updatedAt,
        DateTime.fromMillisecondsSinceEpoch(1798451700000, isUtc: true),
      );
      expect(weather.timezoneOffset, const Duration(hours: 1));
    });

    test('convertit les valeurs numériques entières en double', () {
      final json = {
        ...validJson,
        'main': {...validJson['main'] as Map<String, dynamic>, 'temp': 30},
      };

      final weather = WeatherModel.fromJson(json);

      expect(weather.temperature, 30.0);
      expect(weather.temperature, isA<double>());
    });

    test('génère correctement URL de l’icône météo', () {
      final weather = WeatherModel.fromJson(validJson);

      expect(weather.iconUrl, 'https://openweathermap.org/img/wn/03d@2x.png');
    });

    test('rejette une réponse sans données principales', () {
      final json = Map<String, dynamic>.from(validJson)..remove('main');

      expect(() => WeatherModel.fromJson(json), throwsFormatException);
    });

    test('rejette une liste météo vide', () {
      final json = {...validJson, 'weather': []};

      expect(() => WeatherModel.fromJson(json), throwsFormatException);
    });

    test('rejette une réponse sans informations sur le vent', () {
      final json = Map<String, dynamic>.from(validJson)..remove('wind');

      expect(() => WeatherModel.fromJson(json), throwsFormatException);
    });

    test('rejette une température invalide', () {
      final json = {
        ...validJson,
        'main': {...validJson['main'] as Map<String, dynamic>, 'temp': 'chaud'},
      };

      expect(() => WeatherModel.fromJson(json), throwsFormatException);
    });
  });
}
