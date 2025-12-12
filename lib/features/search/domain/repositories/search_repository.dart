import 'package:dartz/dartz.dart';
import 'package:weather_app/features/home/data/models/home_models.dart';

abstract class SearchRepository {
  Future<Either<String, WeatherModel>> searchWeather(String query);
}

