class WeatherModel {
  final String cityName, country, description, iconCode;
  final double temperature, feelsLike, tempMin, tempMax, windSpeed;
  final int humidity, pressure, windDegree, visibility;
  final DateTime sunrise, sunset;
  final int timezoneOffset; // décalage de la ville en secondes

  const WeatherModel({
    required this.cityName, required this.country, required this.description,
    required this.iconCode, required this.temperature, required this.feelsLike,
    required this.tempMin, required this.tempMax, required this.windSpeed,
    required this.humidity, required this.pressure, required this.windDegree,
    required this.visibility, required this.sunrise, required this.sunset,
    required this.timezoneOffset,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final sys = json['sys'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    double d(dynamic v) => (v as num? ?? 0).toDouble();
    int i(dynamic v) => (v as num? ?? 0).toInt();
    final offset = i(json['timezone']);
    // Heure locale de la ville recherchée
    DateTime local(dynamic v) => DateTime.fromMillisecondsSinceEpoch(
        (i(v) + offset) * 1000, isUtc: true);

    return WeatherModel(
      cityName: json['name'] as String? ?? '',
      country: sys['country'] as String? ?? '',
      description: weather['description'] as String? ?? '',
      iconCode: weather['icon'] as String? ?? '01d',
      temperature: d(main['temp']),
      feelsLike: d(main['feels_like']),
      tempMin: d(main['temp_min']),
      tempMax: d(main['temp_max']),
      windSpeed: d(wind['speed']),
      windDegree: i(wind['deg']),
      humidity: i(main['humidity']),
      pressure: i(main['pressure']),
      visibility: i(json['visibility']),
      sunrise: local(sys['sunrise']),
      sunset: local(sys['sunset']),
      timezoneOffset: offset,
    );
  }
}
