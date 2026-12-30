import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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

class _WeatherViewState extends State<WeatherView> with TickerProviderStateMixin {
  final _text = TextEditingController();
  late final AnimationController _fadeController = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800));
  late final Animation<double> _fade =
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

  @override
  void initState() {
    super.initState();
    _fadeController.value = 0;
  }

  @override
  void dispose() {
    _text.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    FocusScope.of(context).unfocus();
    final c = context.read<WeatherController>();
    await action();
    if (mounted && c.status == WeatherStatus.success) {
      _fadeController.forward(from: 0);
    }
  }

  void _search(String city) =>
      _run(() => context.read<WeatherController>().fetchWeather(city));

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherController>(
      builder: (context, c, _) => Scaffold(
        body: AnimatedContainer(
          duration: const Duration(seconds: 1),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: WeatherUtils.getGradientColors(c.weather?.iconCode ?? '01d'),
            ),
          ),
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.wb_sunny),
                const SizedBox(width: 8),
                const Text('Application Météo',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                if (c.hasData)
                  IconButton(
                      tooltip: 'Actualiser',
                      onPressed: () => _search(c.weather!.cityName),
                      icon: const Icon(Icons.refresh)),
              ]),
              const SizedBox(height: 16),
              WeatherSearchBar(
                  controller: _text, onSearch: _search, suggestions: c.searchHistory),
              const SizedBox(height: 16),
              switch (c.status) {
                WeatherStatus.initial => const WeatherInitialWidget()
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.1),
                WeatherStatus.loading => const WeatherLoadingWidget(),
                WeatherStatus.error => WeatherErrorWidget(
                    message: c.errorMessage, onRetry: () => _run(c.retry)),
                WeatherStatus.success => FadeTransition(
                    opacity: _fade,
                    child: _WeatherDataView(c.weather!, c.updatedAt!)),
              },
            ]),
          ),
        ),
      ),
    );
  }
}

class _WeatherDataView extends StatelessWidget {
  final WeatherModel w;
  final DateTime updatedAt;
  const _WeatherDataView(this.w, this.updatedAt);

  Widget _grid(List<Widget> cards) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 12),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.4,
        children: cards,
      );

  Widget _card(IconData icon, String label, String value, Color color) =>
      WeatherDetailCard(icon: icon, label: label, value: value, iconColor: color);

  @override
  Widget build(BuildContext context) {
    const f = WeatherUtils.formatTemp;
    return Column(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: glass(),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.location_on),
            Flexible(child: Text('${w.cityName}, ${w.country}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
          ]),
          Text('${WeatherUtils.formatDate(updatedAt)} · mis à jour à '
              '${WeatherUtils.formatTime(updatedAt)}',
              textAlign: TextAlign.center),
          FittedBox(
            child: Text('${WeatherUtils.getWeatherEmoji(w.iconCode)} ${f(w.temperature)}',
                style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w300)),
          ),
          Text('Ressenti ${f(w.feelsLike)}'),
          Text(WeatherUtils.capitalize(w.description),
              style: const TextStyle(fontSize: 18)),
          Text('Min ${f(w.tempMin)}   Max ${f(w.tempMax)}'),
        ]),
      ),
      _grid([
        _card(Icons.water_drop, 'Humidité', '${w.humidity}%', Colors.lightBlueAccent),
        _card(Icons.air, 'Vent',
            '${w.windSpeed.toStringAsFixed(1)} m/s ${WeatherUtils.windDirection(w.windDegree)}',
            Colors.greenAccent),
        _card(Icons.compress, 'Pression', '${w.pressure} hPa', Colors.purpleAccent),
        _card(Icons.visibility, 'Visibilité',
            '${(w.visibility / 1000).toStringAsFixed(1)} km', Colors.amber),
      ]),
      _grid([
        _card(Icons.wb_twilight, 'Lever (heure locale)',
            WeatherUtils.formatTime(w.sunrise), Colors.orangeAccent),
        _card(Icons.nights_stay, 'Coucher (heure locale)',
            WeatherUtils.formatTime(w.sunset), Colors.indigoAccent),
      ]),
    ]);
  }
}
