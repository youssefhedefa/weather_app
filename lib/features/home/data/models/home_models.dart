import 'package:weather_app/generated/assets.dart';

class WeatherModel {
  final Location location;
  final Current current;
  final Forecast forecast;

  WeatherModel({
    required this.location,
    required this.current,
    required this.forecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      location: Location.fromJson(json['location'] ?? {}),
      current: Current.fromJson(json['current'] ?? {}),
      forecast: Forecast.fromJson(json['forecast'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': location.toJson(),
      'current': current.toJson(),
      'forecast': forecast.toJson(),
    };
  }
}

class Location {
  final String name;
  final String country;
  final double lat;
  final double lon;

  Location({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      name: json['name'] ?? '',
      country: json['country'] ?? '',
      lat: (json['lat'] ?? 0.0).toDouble(),
      lon: (json['lon'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'country': country, 'lat': lat, 'lon': lon};
  }
}

class Current {
  final double tempC;
  final Condition condition;
  final AirQuality airQuality;

  Current({
    required this.tempC,
    required this.condition,
    required this.airQuality,
  });

  factory Current.fromJson(Map<String, dynamic> json) {
    return Current(
      tempC: (json['temp_c'] ?? 0).toDouble(),
      condition: Condition.fromJson(json['condition'] ?? {}),
      airQuality: AirQuality.fromJson(json['air_quality'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temp_c': tempC,
      'condition': condition.toJson(),
      'air_quality': airQuality.toJson(),
    };
  }
}

class Condition {
  final String text;
  final String imagePath;

  Condition({required this.text, required this.imagePath});

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      text: json['text'] ?? '',
      imagePath: _getWeatherImage(json['code'] ?? 1000),
    );
  }

  static String _getWeatherImage(int code) {
    // Sunny
    if (code == 1000) {
      return Assets.weatherConditionsSunny;
    }

    // Cloudy
    if ([1003, 1006, 1009].contains(code)) {
      return Assets.weatherConditionsCloudy;
    }

    // Mist / Fog
    if ([1030, 1135, 1147].contains(code)) {
      return Assets.weatherConditionsMist;
    }

    // Thunderstorm (priority over rain/snow)
    if ([1087, 1273, 1276, 1279, 1282].contains(code)) {
      return Assets.weatherConditionsRain;
    }

    // Snow / Ice / Sleet
    if ([
      1066,
      1069,
      1072,
      1204,
      1207,
      1210,
      1213,
      1216,
      1219,
      1222,
      1225,
      1237,
      1249,
      1252,
      1255,
      1258,
      1261,
      1264,
      1114,
      1117,
    ].contains(code)) {
      return Assets.weatherConditionsSnow;
    }

    // Rain (default for all rain/drizzle/showers)
    if ([
      1063,
      1150,
      1153,
      1168,
      1171,
      1180,
      1183,
      1186,
      1189,
      1192,
      1195,
      1198,
      1201,
      1240,
      1243,
      1246,
    ].contains(code)) {
      return Assets.weatherConditionsThunderStorm;
    }

    // Default fallback
    return Assets.weatherConditionsCloudy;
  }

  Map<String, dynamic> toJson() {
    return {'text': text};
  }
}

class AirQuality {
  final double co;
  final double no2;
  final double o3;
  final double so2;
  final double pm25;
  final double pm10;
  final int usEpaIndex;
  final int gbDefraIndex;

  AirQuality({
    required this.co,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.pm25,
    required this.pm10,
    required this.usEpaIndex,
    required this.gbDefraIndex,
  });

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    return AirQuality(
      co: (json['co'] ?? 0).toDouble(),
      no2: (json['no2'] ?? 0).toDouble(),
      o3: (json['o3'] ?? 0).toDouble(),
      so2: (json['so2'] ?? 0).toDouble(),
      pm25: (json['pm2_5'] ?? 0).toDouble(),
      pm10: (json['pm10'] ?? 0).toDouble(),
      usEpaIndex: json['us-epa-index'] ?? 0,
      gbDefraIndex: json['gb-defra-index'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'co': co,
      'no2': no2,
      'o3': o3,
      'so2': so2,
      'pm2_5': pm25,
      'pm10': pm10,
      'us-epa-index': usEpaIndex,
      'gb-defra-index': gbDefraIndex,
    };
  }
}

class Forecast {
  final List<ForecastDay> forecastday;

  Forecast({required this.forecastday});

  factory Forecast.fromJson(Map<String, dynamic> json) {
    return Forecast(
      forecastday: (json['forecastday'] as List? ?? [])
          .map((day) => ForecastDay.fromJson(day ?? {}))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'forecastday': forecastday.map((day) => day.toJson()).toList()};
  }
}

class ForecastDay {
  final String date;
  final Day day;

  ForecastDay({required this.date, required this.day});

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      date: json['date'] ?? '',
      day: Day.fromJson(json['day'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {'date': date, 'day': day.toJson()};
  }
}

class Day {
  final double maxTempC;
  final double minTempC;
  final Condition condition;
  final AirQuality airQuality;

  Day({
    required this.maxTempC,
    required this.minTempC,
    required this.condition,
    required this.airQuality,
  });

  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      maxTempC: (json['maxtemp_c'] ?? 0).toDouble(),
      minTempC: (json['mintemp_c'] ?? 0).toDouble(),
      condition: Condition.fromJson(json['condition'] ?? {}),
      airQuality: AirQuality.fromJson(json['air_quality'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maxtemp_c': maxTempC,
      'mintemp_c': minTempC,
      'condition': condition.toJson(),
      'air_quality': airQuality.toJson(),
    };
  }
}
