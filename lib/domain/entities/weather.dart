class Weather {
  final double temp;
  final String description;
  final String iconCode;
  final double feelsLike;
  final double windSpeed;
  final int humidity;
  final int pressure;
  final int visibility;
  final int cloudiness;
  final double? precipitation;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime fetchedAt;
  final int rawTimezoneOffsetSeconds;

  const Weather({
    required this.temp,
    required this.description,
    required this.iconCode,
    required this.feelsLike,
    required this.windSpeed,
    required this.humidity,
    required this.pressure,
    required this.visibility,
    required this.cloudiness,
    this.precipitation,
    required this.sunrise,
    required this.sunset,
    required this.fetchedAt,
    required this.rawTimezoneOffsetSeconds,
  });

  // ✅ Переопределяем == для правильного сравнения
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Weather) return false;

    return temp == other.temp &&
        description == other.description &&
        iconCode == other.iconCode &&
        feelsLike == other.feelsLike &&
        windSpeed == other.windSpeed &&
        humidity == other.humidity &&
        pressure == other.pressure &&
        visibility == other.visibility &&
        cloudiness == other.cloudiness &&
        precipitation == other.precipitation &&
        sunrise == other.sunrise &&
        sunset == other.sunset &&
        fetchedAt == other.fetchedAt && // ✅ Включаем fetchedAt!
        rawTimezoneOffsetSeconds == other.rawTimezoneOffsetSeconds;
  }

  // ✅ Переопределяем hashCode
  @override
  int get hashCode {
    return Object.hash(
      temp,
      description,
      iconCode,
      feelsLike,
      windSpeed,
      humidity,
      pressure,
      visibility,
      cloudiness,
      precipitation,
      sunrise,
      sunset,
      fetchedAt, // ✅ Включаем fetchedAt!
      rawTimezoneOffsetSeconds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temp': temp,
      'description': description,
      'iconCode': iconCode,
      'feelsLike': feelsLike,
      'windSpeed': windSpeed,
      'humidity': humidity,
      'pressure': pressure,
      'visibility': visibility,
      'cloudiness': cloudiness,
      'precipitation': precipitation,
      'sunrise': sunrise.millisecondsSinceEpoch ~/ 1000,
      'sunset': sunset.millisecondsSinceEpoch ~/ 1000,
      // Храним как миллисекунды для точности локального кеша
      'fetchedAt': fetchedAt.millisecondsSinceEpoch,
      'rawTimezoneOffsetSeconds': rawTimezoneOffsetSeconds,
    };
  }

  static Weather fromJson(Map<String, dynamic> json) {
    final sunriseValue = json['sunrise'] as int;
    final sunsetValue = json['sunset'] as int;

    // Определяем, в чем пришло время (сек или мс)
    final sunriseMs = sunriseValue > 10000000000 ? sunriseValue : sunriseValue * 1000;
    final sunsetMs = sunsetValue > 10000000000 ? sunsetValue : sunsetValue * 1000;

    // Логика для fetchedAt:
    // 1. Если данные из кеша, там будут миллисекунды (длинное число).
    // 2. Если данные напрямую из API (поле 'dt'), там будут секунды.
    final rawFetchedAt = _toInt(json['fetchedAt'] ?? json['dt']);
    final fetchedAtMs = rawFetchedAt > 10000000000 ? rawFetchedAt : rawFetchedAt * 1000;

    return Weather(
      temp: _toDouble(json['temp']),
      description: json['description'] as String,
      iconCode: json['iconCode'] as String,
      feelsLike: _toDouble(json['feelsLike']),
      windSpeed: _toDouble(json['windSpeed']),
      humidity: _toInt(json['humidity']),
      pressure: _toInt(json['pressure']),
      visibility: _toInt(json['visibility']),
      cloudiness: _toInt(json['cloudiness']),
      precipitation: json['precipitation'] != null ? _toDouble(json['precipitation']) : null,
      sunrise: DateTime.fromMillisecondsSinceEpoch(sunriseMs, isUtc: true),
      sunset: DateTime.fromMillisecondsSinceEpoch(sunsetMs, isUtc: true),
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(fetchedAtMs),
      rawTimezoneOffsetSeconds: _toInt(json['rawTimezoneOffsetSeconds']),
    );
  }

  static double _toDouble(dynamic value) => (value as num?)?.toDouble() ?? 0.0;
  static int _toInt(dynamic value) => (value as num?)?.toInt() ?? 0;
}