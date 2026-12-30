import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherException implements Exception {
  final String message;
  const WeatherException(this.message);
  @override
  String toString() => message;
}

class WeatherService {
  static const _key = '5007ef95aba2f7ba917394aa40969647';
  final http.Client client;
  WeatherService({http.Client? client}) : client = client ?? http.Client();

  Future<WeatherModel> fetchWeather(String city) async {
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather',
        {'q': city, 'appid': _key, 'units': 'metric', 'lang': 'fr'});
    try {
      final r = await client.get(uri).timeout(const Duration(seconds: 15));
      switch (r.statusCode) {
        case 200:
          return WeatherModel.fromJson(
              jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>);
        case 401:
          throw const WeatherException('Clé API invalide. Vérifiez votre configuration.');
        case 404:
          throw WeatherException('Ville "$city" introuvable. Vérifiez l\'orthographe.');
        case 429:
          throw const WeatherException('Limite de requêtes atteinte. Réessayez plus tard.');
        default:
          throw WeatherException('Erreur serveur (${r.statusCode}).');
      }
    } on WeatherException {
      rethrow;
    } on TimeoutException {
      throw const WeatherException('Délai dépassé. Vérifiez votre connexion.');
    } catch (_) {
      throw const WeatherException('Erreur réseau ou réponse illisible.');
    }
  }
}
