import 'package:aether_weather/models/weather_model.dart';

final weatherJson = <String, dynamic>{
  'name': 'Cotonou',
  'sys': {'country': 'BJ', 'sunrise': 1798431000, 'sunset': 1798473600},
  'dt': 1798451700,
  'timezone': 3600,
  'visibility': 10000,
  'main': {
    'temp': 30.5,
    'feels_like': 34.2,
    'temp_min': 28.0,
    'temp_max': 32.0,
    'humidity': 75,
    'pressure': 1010,
  },
  'weather': [
    {'description': 'partiellement nuageux', 'main': 'Clouds', 'icon': '03d'},
  ],
  'wind': {'speed': 5.4, 'deg': 225},
};

final testWeather = WeatherModel.fromJson(weatherJson);
