import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  final WeatherService? weatherService;
  final LocationService? locationService;

  const HomeScreen({super.key, this.weatherService, this.locationService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WeatherService _weatherService =
      widget.weatherService ?? WeatherService();

  late final LocationService _locationService =
      widget.locationService ?? LocationService();

  WeatherModel? _weather;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  // Chargement des données météo
  Future<void> _loadWeather() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      debugPrint('[AETHER] Début du chargement météo.');

      final position = await _locationService.getCurrentPosition();

      if (!mounted) return;

      debugPrint('[AETHER] Position obtenue.');
      debugPrint('[AETHER] Appel OpenWeather...');

      final weather = await _weatherService.getWeatherByCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );

      debugPrint('[AETHER] Météo récupérée avec succès.');
      debugPrint('[AETHER] Ville : ${weather.cityName}');
      debugPrint('[AETHER] Température : ${weather.temperature}°C');

      if (!mounted) return;

      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      debugPrint('[AETHER] ERREUR : $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    // Ne fermer que le service créé par cet écran.
    // Un service injecté appartient à son appelant.
    if (widget.weatherService == null) {
      _weatherService.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF2FF), Color(0xFFF8FAFF)],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadWeather,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(22),
              children: [
                _buildHeader(),
                const SizedBox(height: 28),

                if (_isLoading)
                  _buildLoading()
                else if (_error != null)
                  _buildError()
                else if (_weather != null) ...[
                  _buildWeatherCard(_weather!),
                  const SizedBox(height: 25),
                  _buildDetails(_weather!),
                  const SizedBox(height: 25),
                  _buildFooter(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // En-tête de l'application
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AETHER WEATHER',
              style: TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Votre météo, en temps réel.',
              style: TextStyle(color: Colors.blueGrey.shade700, fontSize: 14),
            ),
          ],
        ),
        IconButton(
          onPressed: _isLoading ? null : _loadWeather,
          icon: const Icon(Icons.refresh_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }

  // Écran de chargement
  Widget _buildLoading() {
    return const SizedBox(
      height: 420,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF2563EB)),
            SizedBox(height: 20),
            Text(
              'Recherche des conditions météo...',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // Affichage des erreurs
  Widget _buildError() {
    return SizedBox(
      height: 420,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: Color(0xFF2563EB),
                size: 55,
              ),
              const SizedBox(height: 18),
              const Text(
                'Impossible de récupérer la météo',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.blueGrey),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadWeather,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Carte météo principale
  Widget _buildWeatherCard(WeatherModel weather) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF153E9F)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.25),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: Colors.white70,
            size: 20,
          ),
          const SizedBox(height: 5),
          Text(
            weather.cityName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Image.network(
            weather.iconUrl,
            width: 115,
            height: 100,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.cloud_rounded,
                color: Colors.white,
                size: 85,
              );
            },
          ),
          Text(
            '${weather.temperature.round()}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 76,
              fontWeight: FontWeight.w300,
            ),
          ),
          Text(
            weather.description,
            style: const TextStyle(color: Colors.white, fontSize: 19),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'Ressentie ${weather.feelsLike.round()}°'
              '  •  Min ${weather.tempMin.round()}°'
              '  •  Max ${weather.tempMax.round()}°',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // Détails des conditions météorologiques
  Widget _buildDetails(WeatherModel weather) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Conditions actuelles',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _detailCard(
                Icons.water_drop_rounded,
                'Humidité',
                '${weather.humidity}%',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _detailCard(
                Icons.air_rounded,
                'Vent',
                '${weather.windSpeed} m/s',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _detailCard(
                Icons.compress_rounded,
                'Pression',
                '${weather.pressure} hPa',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _detailCard(
                Icons.thermostat_rounded,
                'Ressentie',
                '${weather.feelsLike.round()}°C',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Petite carte de détail
  Widget _detailCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF2563EB), size: 27),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF172B4D),
            ),
          ),
        ],
      ),
    );
  }

  // Pied de page
  Widget _buildFooter() {
    return const Center(
      child: Text(
        'Powered by OpenWeather',
        style: TextStyle(
          color: Colors.blueGrey,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
