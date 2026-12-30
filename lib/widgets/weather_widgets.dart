import 'package:flutter/material.dart';

BoxDecoration glass() => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.15),
    borderRadius: BorderRadius.circular(16));

class WeatherDetailCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color iconColor;
  const WeatherDetailCard({super.key, required this.icon, required this.label,
      required this.value, required this.iconColor});

  @override
  Widget build(BuildContext context) => Container(
        decoration: glass(),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ]),
      );
}

class WeatherSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final List<String> suggestions;
  const WeatherSearchBar({super.key, required this.controller,
      required this.onSearch, required this.suggestions});

  @override
  State<WeatherSearchBar> createState() => _WeatherSearchBarState();
}

class _WeatherSearchBarState extends State<WeatherSearchBar> {
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: widget.controller,
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onSearch,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Entrez le nom d\'une ville...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: widget.controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(widget.controller.clear)),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      Wrap(spacing: 8, children: [
        for (final city in widget.suggestions)
          ActionChip(
              label: Text(city),
              onPressed: () {
                widget.controller.text = city;
                widget.onSearch(city);
              }),
      ]),
      const SizedBox(height: 8),
      FilledButton.icon(
        style: FilledButton.styleFrom(
            backgroundColor: Colors.white24,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(14)),
        onPressed: () => widget.onSearch(widget.controller.text),
        icon: const Icon(Icons.search),
        label: const Text('Obtenir la météo'),
      ),
    ]);
  }
}

class WeatherInitialWidget extends StatelessWidget {
  const WeatherInitialWidget({super.key});
  @override
  Widget build(BuildContext context) => const Column(children: [
        SizedBox(height: 80),
        Text('🌍', style: TextStyle(fontSize: 56)),
        SizedBox(height: 16),
        Text('Recherchez une ville', style: TextStyle(fontSize: 18)),
        Text('pour obtenir la météo en temps réel'),
      ]);
}

class WeatherLoadingWidget extends StatelessWidget {
  const WeatherLoadingWidget({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(60),
        child: Column(children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text('Chargement de la météo...'),
        ]),
      );
}

class WeatherErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const WeatherErrorWidget({super.key, required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(40),
        child: Column(children: [
          const Icon(Icons.error_outline, size: 56, color: Colors.amber),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
        ]),
      );
}
