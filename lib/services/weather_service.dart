import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  final http.Client _client;
  final String? _apiKeyOverride;

  WeatherService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKeyOverride = apiKey;

  String get _apiKey {
    final key = _apiKeyOverride ?? dotenv.env['OPENWEATHER_API_KEY'];

    if (key == null || key.isEmpty) {
      throw Exception('Clé API OpenWeather introuvable.');
    }

    return key;
  }

  Future<WeatherModel> getWeatherByCity(String city) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'q': city,
        'appid': _apiKey,
        'units': 'metric',
        'lang': 'fr',
      },
    );

    return _fetchWeather(uri);
  }

  Future<WeatherModel> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'appid': _apiKey,
        'units': 'metric',
        'lang': 'fr',
      },
    );

    return _fetchWeather(uri);
  }

  Future<WeatherModel> _fetchWeather(Uri uri) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        return WeatherModel.fromJson(data);
      }

      switch (response.statusCode) {
        case 401:
          throw Exception('Clé API invalide ou non activée.');
        case 404:
          throw Exception('Ville introuvable.');
        case 429:
          throw Exception('Limite de requêtes atteinte.');
        case 500:
        case 502:
        case 503:
          throw Exception('Service météo temporairement indisponible.');
        default:
          throw Exception('Erreur du serveur : ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Vérifiez votre connexion Internet.');
    } on TimeoutException {
      throw Exception('Le serveur met trop de temps à répondre.');
    } on FormatException {
      throw Exception('Réponse météo invalide.');
    }
  }

  void dispose() {
    _client.close();
  }
}
