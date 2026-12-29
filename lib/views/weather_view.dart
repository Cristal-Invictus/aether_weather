import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/weather_controller.dart';
import '../models/weather_model.dart';
import '../utils/weather_utils.dart';
import '../widgets/weather_widgets.dart';

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  final _cityController = TextEditingController();
  final _searchFormKey = GlobalKey<FormState>();
  bool _lastSearchUsedGps = false;

  Future<void> _loadWeather(
    WeatherController controller, {
    bool useCurrentLocation = false,
  }) async {
    if (controller.isLoading) return;

    if (useCurrentLocation) {
      FocusScope.of(context).unfocus();
      _lastSearchUsedGps = true;
      await controller.fetchCurrentLocation();
    } else {
      await controller.retry();
    }

    if (mounted && _lastSearchUsedGps && controller.hasData) {
      _searchFormKey.currentState?.clearError();
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Consumer<WeatherController>(
      builder: (context, controller, child) {
        final colors = WeatherUtils.getGradientColors(
          controller.weather?.iconCode ?? '',
        );
        return Scaffold(
          backgroundColor: colors.first,
          body: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 650),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: () => _loadWeather(controller),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.air,
                                  color: Color(0xFFB8E9FC),
                                  size: 26,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Aether Weather',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                IconButton.filledTonal(
                                  tooltip: 'Utiliser ma position',
                                  onPressed: controller.isLoading
                                      ? null
                                      : () => _loadWeather(
                                          controller,
                                          useCurrentLocation: true,
                                        ),
                                  icon: const Icon(Icons.my_location),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            WeatherSearchBar(
                              formKey: _searchFormKey,
                              controller: _cityController,
                              onSearch: (city) {
                                if (controller.isLoading) return;
                                _lastSearchUsedGps = false;
                                controller.fetchWeather(city);
                              },
                              suggestions: controller.searchHistory,
                              enabled: !controller.isLoading,
                            ),
                            const SizedBox(height: 20),
                            switch (controller.status) {
                              WeatherStatus.initial =>
                                const WeatherInitialWidget(),
                              WeatherStatus.loading =>
                                const WeatherLoadingWidget(),
                              WeatherStatus.error => WeatherErrorWidget(
                                message: controller.errorMessage!,
                                onRetry: () => _loadWeather(controller),
                              ),
                              WeatherStatus.success => _WeatherDataView(
                                weather: controller.weather!,
                              ),
                            },
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeatherDataView extends StatefulWidget {
  final WeatherModel weather;

  const _WeatherDataView({required this.weather});

  @override
  State<_WeatherDataView> createState() => _WeatherDataViewState();
}

class _WeatherDataViewState extends State<_WeatherDataView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fade = _fadeController.drive(CurveTween(curve: Curves.easeOut));
    _fadeController.forward(from: 0);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weather = widget.weather;
    final textTheme = Theme.of(context).textTheme;
    final decimal = NumberFormat('0.#', 'fr_FR');
    final updatedAt = weather.updatedAt.add(weather.timezoneOffset);
    final sunrise = weather.sunrise.add(weather.timezoneOffset);
    final sunset = weather.sunset.add(weather.timezoneOffset);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scaledFont = MediaQuery.textScalerOf(context).scale(14);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: const Color(0xFFFAFCFF),
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF26618E),
                      size: 21,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${weather.cityName}, ${weather.country}',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${WeatherUtils.capitalize(WeatherUtils.formatDate(updatedAt))} à ${WeatherUtils.formatTime(updatedAt)}',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        WeatherUtils.getWeatherEmoji(weather.iconCode),
                        style: const TextStyle(fontSize: 44),
                      ),
                    ),
                    Text(
                      WeatherUtils.formatTemp(weather.temperature),
                      style: textTheme.displayMedium?.copyWith(
                        color: const Color(0xFF143B59),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  WeatherUtils.capitalize(weather.description),
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    Text(
                      'Ressenti ${WeatherUtils.formatTemp(weather.feelsLike)}',
                    ),
                    Text('Min. ${WeatherUtils.formatTemp(weather.tempMin)}'),
                    Text('Max. ${WeatherUtils.formatTemp(weather.tempMax)}'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Conditions actuelles',
          style: textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          crossAxisCount: 2,
          crossAxisSpacing: 9,
          mainAxisSpacing: 9,
          mainAxisExtent: 78 + scaledFont * 2.5,
          children: [
            WeatherDetailCard(
              icon: Icons.water_drop_outlined,
              label: 'Humidité',
              value: '${weather.humidity} %',
              iconColor: const Color(0xFF235C96),
            ),
            WeatherDetailCard(
              icon: Icons.air,
              label: 'Vent',
              value:
                  '${decimal.format(weather.windSpeed)} m/s · ${WeatherUtils.formatWindDirection(weather.windDegree)}',
              iconColor: const Color(0xFF217067),
            ),
            WeatherDetailCard(
              icon: Icons.speed,
              label: 'Pression',
              value: '${weather.pressure} hPa',
              iconColor: const Color(0xFF67528F),
            ),
            WeatherDetailCard(
              icon: Icons.visibility_outlined,
              label: 'Visibilité',
              value: '${decimal.format(weather.visibility / 1000)} km',
              iconColor: const Color(0xFF866110),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Soleil',
          style: textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: WeatherDetailCard(
                  icon: Icons.wb_twilight,
                  label: 'Lever du soleil',
                  value: WeatherUtils.formatTime(sunrise),
                  iconColor: const Color(0xFF946117),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: WeatherDetailCard(
                  icon: Icons.nights_stay_outlined,
                  label: 'Coucher du soleil',
                  value: WeatherUtils.formatTime(sunset),
                  iconColor: const Color(0xFF484A89),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Données OpenWeather',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: Colors.white),
        ),
      ],
    );

    if (reduceMotion) return content;
    return FadeTransition(
      opacity: _fade,
      child: content.animate().slideY(
        begin: 0.035,
        end: 0,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
      ),
    );
  }
}
