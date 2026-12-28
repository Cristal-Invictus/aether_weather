import 'package:flutter_test/flutter_test.dart';
import 'package:aether_weather/models/weather_model.dart';

void main() {
  group('WeatherModel', () {
    final validJson = {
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
      expect(weather.icon, '03d');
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
