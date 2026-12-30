import 'package:activite_acces_api/models/weather_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson accepte des int et des double', () {
    final w = WeatherModel.fromJson({
      'name': 'Paris', 'timezone': 3600, 'visibility': 10000,
      'sys': {'country': 'FR', 'sunrise': 0, 'sunset': 3600},
      'main': {'temp': 17, 'feels_like': 16.5, 'temp_min': 15, 'temp_max': 18,
               'humidity': 50, 'pressure': 1023},
      'wind': {'speed': 2.1, 'deg': 45},
      'weather': [{'description': 'ciel dégagé', 'icon': '01d'}],
    });
    expect(w.temperature, 17.0);
    expect(w.sunrise.hour, 1);
  });
}
