import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherController extends ChangeNotifier {
  final WeatherService _service;
  WeatherController({WeatherService? service}) : _service = service ?? WeatherService();

  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String _errorMessage = '';
  String _lastCity = '';
  DateTime? _updatedAt;
  final List<String> _searchHistory = [];

  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String get errorMessage => _errorMessage;
  DateTime? get updatedAt => _updatedAt;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> fetchWeather(String city) async {
    final name = city.trim();
    if (name.isEmpty || isLoading) return;
    _lastCity = name;
    _status = WeatherStatus.loading;
    notifyListeners();
    try {
      _weather = await _service.fetchWeather(name);
      _updatedAt = DateTime.now();
      _searchHistory.removeWhere((c) => c.toLowerCase() == name.toLowerCase());
      _searchHistory.insert(0, name);
      if (_searchHistory.length > 5) _searchHistory.removeLast();
      _status = WeatherStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<void> retry() => fetchWeather(_lastCity);
}
