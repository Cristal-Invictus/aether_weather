import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherException implements Exception {
  final String message;
  final int? statusCode;

  const WeatherException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class WeatherService {
  static const _host = 'api.openweathermap.org';
  static const _path = '/data/2.5/weather';

  final http.Client _client;
  final String? _apiKeyOverride;

  WeatherService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKeyOverride = apiKey;

  String get _apiKey {
    final key =
        (_apiKeyOverride ??
                (dotenv.isInitialized
                    ? dotenv.env['OPENWEATHER_API_KEY']
                    : null))
            ?.trim();

    if (key == null || key.isEmpty) {
      throw const WeatherException(
        'Clé API invalide. Vérifiez votre configuration.',
      );
    }

    return key;
  }

  Future<WeatherModel> getWeatherByCity(String city) =>
      _fetchWeather({'q': city}, city: city);

  Future<WeatherModel> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) => _fetchWeather({'lat': '$latitude', 'lon': '$longitude'});

  Future<WeatherModel> _fetchWeather(
    Map<String, String> location, {
    String? city,
  }) async {
    final uri = Uri.https(_host, _path, {
      ...location,
      'appid': _apiKey,
      'units': 'metric',
      'lang': 'fr',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data is! Map<String, dynamic>) {
            throw const FormatException('Un objet JSON est attendu.');
          }
          return WeatherModel.fromJson(data);
        case 401:
          throw const WeatherException(
            'Clé API invalide. Vérifiez votre configuration.',
            statusCode: 401,
          );
        case 404:
          throw WeatherException(
            city == null
                ? 'Aucune donnée météo trouvée pour cette position.'
                : 'Ville « $city » introuvable. Vérifiez l’orthographe.',
            statusCode: 404,
          );
        case 429:
          throw const WeatherException(
            'Limite de requêtes atteinte. Réessayez plus tard.',
            statusCode: 429,
          );
        default:
          throw WeatherException(
            'Erreur serveur (${response.statusCode}).',
            statusCode: response.statusCode,
          );
      }
    } on SocketException {
      throw const WeatherException('Vérifiez votre connexion Internet.');
    } on http.ClientException {
      throw const WeatherException('Vérifiez votre connexion Internet.');
    } on TimeoutException {
      throw const WeatherException('Le serveur met trop de temps à répondre.');
    } on FormatException {
      throw const WeatherException('Réponse météo invalide.');
    }
  }

  void dispose() => _client.close();
}
