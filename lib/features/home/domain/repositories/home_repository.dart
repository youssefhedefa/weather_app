import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';
import 'package:weather_app/features/home/data/models/prayer_times_model.dart';

abstract class HomeRepository {
  Future<Either<String, Position>> getCurrentLocation();
  Future<Either<String, WeatherModel>> getWeatherData(double lat, double lon);
  Future<Either<String, PrayerTimesModel>> getPrayerTimes(double lat, double lon);
}

